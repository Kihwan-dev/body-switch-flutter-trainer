import "dart:async";
import "dart:io";

import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import "package:camera/camera.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:go_router/go_router.dart";
import "package:google_mlkit_face_detection/google_mlkit_face_detection.dart";
import "package:image/image.dart" as img;

import "../../../../core/theme/app_colors.dart";

class FaceCameraPage extends ConsumerStatefulWidget {
  const FaceCameraPage({super.key});

  @override
  ConsumerState<FaceCameraPage> createState() => _FaceCameraPageState();
}

class _FaceCameraPageState extends ConsumerState<FaceCameraPage> {
  CameraController? _controller;

  late final FaceDetector _faceDetector;

  bool _isCameraInitialized = false;
  bool _isDetecting = false;
  bool _isCapturing = false;

  XFile? _capturedFile;
  bool _returned = false;

  String _statusMessage = "카메라 준비 중...";
  bool _isValidFace = false;

  static const double _minFaceSize = 0.60;
  static const double _maxFaceSize = 0.65;

  static const int _analysisIntervalMs = 140;
  int _lastAnalyzedAtMs = 0;

  @override
  void initState() {
    super.initState();

    _faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.fast,
        enableLandmarks: true,
        enableClassification: false,
        enableContours: false,
        minFaceSize: 0.15,
      ),
    );

    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        frontCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
      );

      await controller.initialize();
      if (!mounted) return;

      setState(() {
        _controller = controller;
        _isCameraInitialized = true;
        _statusMessage = "얼굴을 프레임 안에 맞춰주세요";
      });

      await _startStreamIfNeeded();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusMessage = "카메라 시작 실패";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("카메라를 시작할 수 없습니다.")),
      );
      context.pop();
    }
  }

  Future<void> _startStreamIfNeeded() async {
    final controller = _controller;
    if (controller == null) return;
    if (!controller.value.isInitialized) return;
    if (controller.value.isStreamingImages) return;

    await controller.startImageStream(_onCameraImage);
  }

  Future<void> _stopStreamIfNeeded() async {
    final controller = _controller;
    if (controller == null) return;
    if (!controller.value.isInitialized) return;
    if (!controller.value.isStreamingImages) return;

    await controller.stopImageStream();
  }

  Future<void> _onCameraImage(CameraImage image) async {
    if (_capturedFile != null) return;
    if (_isCapturing) return;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    if (nowMs - _lastAnalyzedAtMs < _analysisIntervalMs) return;
    _lastAnalyzedAtMs = nowMs;

    if (_isDetecting) return;
    final controller = _controller;
    if (controller == null) return;

    _isDetecting = true;

    try {
      final inputImage = _toInputImage(image: image, controller: controller);
      if (inputImage == null) {
        _applyAosResult(
          feedbackMessage: "얼굴을 카메라에 비춰주세요",
          isValidFace: false,
        );
        return;
      }

      final faces = await _faceDetector.processImage(inputImage);
      if (!mounted) return;

      if (faces.isEmpty) {
        _applyAosResult(
          feedbackMessage: "얼굴을 카메라에 비춰주세요",
          isValidFace: false,
        );
        return;
      }

      if (faces.length > 1) {
        _applyAosResult(
          feedbackMessage: "한 명만 촬영해주세요.",
          isValidFace: false,
        );
        return;
      }

      final face = faces.first;
      final size = inputImage.metadata?.size;
      if (size == null) {
        _applyAosResult(
          feedbackMessage: "얼굴을 카메라에 비춰주세요",
          isValidFace: false,
        );
        return;
      }

      final ratio = _faceSizeRatio(face.boundingBox, size);

      final isCorrectDistance = ratio >= _minFaceSize && ratio <= _maxFaceSize;
      final feedbackMessage = isCorrectDistance ? "적절한 거리" : "거리 조정 필요";

      final landmarks = _analyzeFaceLandmarks(face);
      final isValidFace = isCorrectDistance && landmarks.isComplete;

      _applyAosResult(
        feedbackMessage: feedbackMessage,
        isValidFace: isValidFace,
      );
    } catch (_) {
      if (!mounted) return;
      _applyAosResult(
        feedbackMessage: "얼굴을 카메라에 비춰주세요",
        isValidFace: false,
      );
    } finally {
      _isDetecting = false;
    }
  }

  void _applyAosResult({
    required String feedbackMessage,
    required bool isValidFace,
  }) {
    if (!mounted) return;
    setState(() {
      _statusMessage = feedbackMessage;
      _isValidFace = isValidFace;
    });
  }

  _FaceLandmarks _analyzeFaceLandmarks(Face face) {
    final hasLeftEye = face.landmarks[FaceLandmarkType.leftEye] != null;
    final hasRightEye = face.landmarks[FaceLandmarkType.rightEye] != null;
    final hasNose = face.landmarks[FaceLandmarkType.noseBase] != null;

    final hasMouth = face.landmarks[FaceLandmarkType.bottomMouth] != null ||
        face.landmarks[FaceLandmarkType.leftMouth] != null ||
        face.landmarks[FaceLandmarkType.rightMouth] != null;

    return _FaceLandmarks(
      hasLeftEye: hasLeftEye,
      hasRightEye: hasRightEye,
      hasNose: hasNose,
      hasMouth: hasMouth,
    );
  }

  double _faceSizeRatio(Rect box, Size imageSize) {
    final faceWidth = box.width / imageSize.width;
    final faceHeight = box.height / imageSize.height;
    return faceWidth > faceHeight ? faceWidth : faceHeight;
  }

  int _deviceOrientationToDegrees(DeviceOrientation orientation) {
    switch (orientation) {
      case DeviceOrientation.portraitUp:
        return 0;
      case DeviceOrientation.landscapeLeft:
        return 90;
      case DeviceOrientation.portraitDown:
        return 180;
      case DeviceOrientation.landscapeRight:
        return 270;
    }
  }

  int _imageRotationDegrees(CameraController controller) {
    final sensorOrientation = controller.description.sensorOrientation;
    final deviceDegrees = _deviceOrientationToDegrees(controller.value.deviceOrientation);

    if (controller.description.lensDirection == CameraLensDirection.front) {
      return (sensorOrientation + deviceDegrees) % 360;
    }
    return (sensorOrientation - deviceDegrees + 360) % 360;
  }

  InputImage? _toInputImage({
    required CameraImage image,
    required CameraController controller,
  }) {
    final rotationDegrees = _imageRotationDegrees(controller);
    final rotation = InputImageRotationValue.fromRawValue(rotationDegrees) ?? InputImageRotation.rotation0deg;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    // Android nv21: 보통 plane 1개
    // iOS bgra8888: plane 1개
    if (image.planes.isEmpty) return null;

    final bytes = image.planes.first.bytes;

    final size = Size(image.width.toDouble(), image.height.toDouble());

    final metadata = InputImageMetadata(
      size: size,
      rotation: rotation,
      format: format,
      bytesPerRow: image.planes.first.bytesPerRow,
    );

    return InputImage.fromBytes(bytes: bytes, metadata: metadata);
  }

  Future<void> _capturePhoto() async {
    if (_isCapturing) return;

    if (!_isValidFace) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("얼굴을 가이드라인에 맞춰주세요")),
      );
      return;
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    _isCapturing = true;

    try {
      await _stopStreamIfNeeded();
      final image = await controller.takePicture();

      // 프리뷰와 결과 일치: 전면 카메라면 파일을 좌우 반전 보정
      if (controller.description.lensDirection == CameraLensDirection.front) {
        await _flipHorizontalInPlace(File(image.path));
      }

      // 중앙 줌 크롭 적용 (0.6 = 중앙 60%만 남김 → 얼굴이 더 크게 보임)
      await _centerCropInPlace(File(image.path), cropRatio: 0.6);

      if (!mounted) return;
      setState(() {
        _capturedFile = image;
        _statusMessage = "촬영 완료";
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("촬영에 실패했습니다.")),
      );
      await _startStreamIfNeeded();
    } finally {
      _isCapturing = false;
    }
  }

  Future<void> _centerCropInPlace(File file, {required double cropRatio}) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    final r = cropRatio.clamp(0.1, 1.0);
    final cropW = (decoded.width * r).round();
    final cropH = (decoded.height * r).round();

    final x = ((decoded.width - cropW) / 2).round();
    final y = ((decoded.height - cropH) / 2).round();

    final cropped = img.copyCrop(
      decoded,
      x: x < 0 ? 0 : x,
      y: y < 0 ? 0 : y,
      width: cropW <= 0 ? decoded.width : cropW,
      height: cropH <= 0 ? decoded.height : cropH,
    );

    final out = img.encodeJpg(cropped, quality: 100);
    await file.writeAsBytes(out, flush: true);
  }

  Future<void> _flipHorizontalInPlace(File file) async {
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return;

    final flipped = img.flipHorizontal(decoded);

    // 카메라 캡처는 보통 jpg라 jpg로 다시 저장
    final out = img.encodeJpg(flipped, quality: 100);
    await file.writeAsBytes(out, flush: true);
  }

  Future<void> _retry() async {
    final path = _capturedFile?.path;
    if (path != null) {
      try {
        await File(path).delete();
      } catch (_) {}
    }

    if (!mounted) return;

    setState(() {
      _capturedFile = null;
      _statusMessage = "얼굴을 프레임 안에 맞춰주세요";
      _isValidFace = false;
    });

    await _startStreamIfNeeded();
  }

  void _select() {
    final path = _capturedFile?.path;
    if (path == null) return;

    _returned = true;
    context.pop(path);
  }

  @override
  void dispose() {
    unawaited(_stopStreamIfNeeded());
    unawaited(_controller?.dispose() ?? Future.value());
    unawaited(_faceDetector.close());

    if (!_returned) {
      final path = _capturedFile?.path;
      if (path != null) {
        try {
          File(path).deleteSync();
        } catch (_) {}
      }
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final guideAsset = _isValidFace ? "assets/images/face_guide_pass_x3.png" : "assets/images/face_guide_wrong_x3.png";

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: BsTopBar(
        title: "안면 인식",
        onBack: () => context.pop(),
        onHome: () => BsTopBar.goHome(context, ref),
      ),
      body: SafeArea(
        child: _capturedFile != null
            ? Column(
                children: [
                  const SizedBox(height: 16),
                  // Expanded(
                  //   child: Center(
                  //     child: Image.file(
                  //       File(_capturedFile!.path),
                  //       width: double.infinity,
                  //       fit: BoxFit.contain,
                  //     ),
                  //   ),
                  // ),
                  Expanded(
                    child: Center(
                      child: ClipRect(
                        child: FittedBox(
                          fit: BoxFit.cover,
                          child: Image.file(File(_capturedFile!.path)),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),
                  // 결과 화면 버튼 Row 부분만 교체
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: _retry,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                            minimumSize: const Size(0, 48),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const Text("다시"),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _select,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(48),
                              elevation: 0,
                            ),
                            child: const Text("선택완료"),
                          ),
                        ),
                      ],
                    ),
                  )
                ],
              )
            : !_isCameraInitialized || controller == null
                ? const Center(child: CircularProgressIndicator())
                : Stack(
                    children: [
                      // 기존 Positioned.fill 블록을 아래로 교체
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final controller = _controller!;
                            final screenAspect = constraints.maxWidth / constraints.maxHeight;
                            final previewAspect = controller.value.aspectRatio;

                            double scale = previewAspect / screenAspect;
                            if (scale < 1) scale = 1 / scale;

                            return ClipRect(
                              child: Transform.scale(
                                scale: scale,
                                child: Center(
                                  child: CameraPreview(controller),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      Positioned.fill(
                        child: Column(
                          children: [
                            const SizedBox(height: 40),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(128, 0, 0, 0),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _statusMessage,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                            Expanded(
                              child: Center(
                                child: Image.asset(
                                  guideAsset,
                                  width: 280,
                                  height: 350,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 50),
                              child: GestureDetector(
                                onTap: _capturePhoto,
                                child: Opacity(
                                  opacity: _isValidFace ? 1.0 : 0.4,
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.white, width: 4),
                                    ),
                                    child: const Center(
                                      child: SizedBox(
                                        width: 64,
                                        height: 64,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _FaceLandmarks {
  final bool hasLeftEye;
  final bool hasRightEye;
  final bool hasNose;
  final bool hasMouth;

  const _FaceLandmarks({
    this.hasLeftEye = false,
    this.hasRightEye = false,
    this.hasNose = false,
    this.hasMouth = false,
  });

  bool get isComplete => hasLeftEye && hasRightEye && hasNose && hasMouth;
}

class _FaceGuidePainter extends CustomPainter {
  final Color color;

  const _FaceGuidePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = color;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(18));

    canvas.drawRRect(rrect, paint);

    final ovalRect = Rect.fromLTWH(
      size.width * 0.15,
      size.height * 0.12,
      size.width * 0.70,
      size.height * 0.76,
    );
    canvas.drawOval(ovalRect, paint);
  }

  @override
  bool shouldRepaint(covariant _FaceGuidePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
