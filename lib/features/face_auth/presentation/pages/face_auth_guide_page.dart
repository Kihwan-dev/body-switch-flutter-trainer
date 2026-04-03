import 'dart:io';

import 'package:body_switch_flutter_trainer/core/utils/app_dialogs.dart';
import 'package:body_switch_flutter_trainer/core/utils/app_toast.dart';
import 'package:body_switch_flutter_trainer/core/utils/image_base64_util.dart';
import 'package:body_switch_flutter_trainer/features/face_auth/presentation/providers/face_auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/theme/app_colors.dart';

class FaceAuthGuidePage extends ConsumerStatefulWidget {
  const FaceAuthGuidePage({super.key});

  @override
  ConsumerState<FaceAuthGuidePage> createState() => _FaceAuthGuidePageState();
}

class _FaceAuthGuidePageState extends ConsumerState<FaceAuthGuidePage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  bool _didCheckOnEnter = false;
  bool _reRegConfirmed = false;

  final List<GuideStep> _steps = [
    GuideStep(
      title: '안면 등록 전 주의사항',
      titleColor: AppColors.red,
      bullets: [
        '밝은 곳에서 정면으로 촬영해 주세요.',
        '한 사람만 화면에 나오도록 해 주세요.',
        '가까이에서 촬영해 주세요.',
      ],
      iconAsset: 'assets/images/img_wrong.png',
      phoneImage: 'assets/images/face_step1.png',
      signImage: 'assets/images/wrong_sign.png',
    ),
    GuideStep(
      title: '안면 등록 전 주의사항',
      titleColor: AppColors.red,
      bullets: [
        '실제 얼굴만 등록해 주세요.',
        '사진·영상 촬영은 인식되지 않아요.',
        '촬영 중에는 움직이지 말아주세요.',
      ],
      iconAsset: 'assets/images/img_wrong.png',
      phoneImage: 'assets/images/face_step2.png',
      signImage: 'assets/images/wrong_sign.png',
    ),
    GuideStep(
      title: '올바른 안면등록 예시',
      titleColor: AppColors.green,
      bullets: [
        '정확한 방법으로 촬영해 주실수록,',
        '안면 등록이 빠르고 정확하게 완료됩니다.',
      ],
      iconAsset: 'assets/images/img_correct.png',
      phoneImage: 'assets/images/face_step3.png',
      signImage: 'assets/images/pass_sign.png',
    ),
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_didCheckOnEnter) return;
      _didCheckOnEnter = true;

      final notifier = ref.read(faceAuthProvider.notifier);
      await notifier.checkRegistration();

      if (!mounted) return;

      final trainer = ref.read(faceAuthProvider).trainer;
      if (trainer?.hasAuthImage == true) {
        final proceed = await showAppConfirmDialog(
          context,
          title: "안면등록 완료상태입니다\n재촬영 하시겠습니까?",
          cancelText: "취소",
          confirmText: "확인",
        );

        if (!mounted) return;

        if (!proceed) {
          context.pop(); // AOS: popBackStack()
          return;
        }

        _reRegConfirmed = true; // 확인 누르면 계속 진행
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faceAuthState = ref.watch(faceAuthProvider);
    final isLoading = faceAuthState.isChecking || faceAuthState.isSubmitting;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const BsTopBar(title: "안면 등록"),
      body: Stack(
        children: [
          Column(
            children: [
              // 가이드 이미지 영역 (ViewPager)
              Expanded(
                child: Container(
                  color: const Color(0xFF323030),
                  child: Stack(
                    children: [
                      // PageView
                      PageView.builder(
                        controller: _pageController,
                        itemCount: _steps.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentPage = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return _buildGuidePage(index);
                        },
                      ),

                      // 페이지 인디케이터
                      Positioned(
                        bottom: 28,
                        left: 0,
                        right: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _steps.length,
                            (index) => _buildIndicator(index),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 설명 영역
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // 제목
                    Text(
                      _steps[_currentPage].title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: _steps[_currentPage].titleColor,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 주의사항 박스
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.colorDe),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 아이콘
                          Image.asset(
                            _steps[_currentPage].iconAsset,
                            width: 40,
                            height: 66,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 40,
                                height: 66,
                                color: AppColors.colorF8,
                              );
                            },
                          ),

                          const SizedBox(width: 12),

                          // 불릿 포인트
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _steps[_currentPage].bullets.map((bullet) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    bullet,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.color73,
                                      height: 1.4,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 버튼 영역
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    // 취소 버튼 (마지막 페이지에만 표시)
                    if (_currentPage == _steps.length - 1)
                      Expanded(
                        child: SizedBox(
                          height: 52,
                          child: OutlinedButton(
                            onPressed: () => context.pop(),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.primary, width: 1),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: const Text(
                              '취소',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                      ),

                    if (_currentPage == _steps.length - 1) const SizedBox(width: 16),

                    // 다음/시작하기 버튼
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentPage < _steps.length - 1) {
                              // 다음 페이지로
                              _pageController.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            } else {
                              // 안면등록 시작 - 카메라 권한 요청
                              _onStartFaceAuth();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            elevation: 0,
                          ),
                          child: Center(
                            child: Text(
                              _currentPage == _steps.length - 1 ? "안면등록 시작하기" : "다음",
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (isLoading)
            AbsorbPointer(
              absorbing: true,
              child: Container(
                color: Colors.black.withOpacity(0.15),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildGuidePage(int index) {
    final step = _steps[index];

    return Stack(
      children: [
        // 폰 이미지 (왼쪽)
        Positioned(
          left: 30,
          top: 15,
          right: 130,
          bottom: 0,
          child: Image.asset(
            step.phoneImage,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: Colors.grey[800]);
            },
          ),
        ),

        // 사인 이미지 (오른쪽)
        Positioned(
          right: 50,
          top: 0,
          bottom: 0,
          child: Center(
            child: Image.asset(
              step.signImage,
              width: 80,
              height: 80,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                print('Error loading ${step.signImage}: $error');
                return Container(
                  width: 80,
                  height: 80,
                  child: Center(
                    child: Text(
                      'X',
                      style: TextStyle(color: Colors.red, fontSize: 40),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIndicator(int index) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? AppColors.primary : AppColors.color94,
        shape: BoxShape.circle,
      ),
    );
  }

  Future<bool> _ensureCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted) return true;

    final result = await Permission.camera.request();
    if (result.isGranted) return true;

    if (result.isPermanentlyDenied) {
      final goSetting = await showAppConfirmDialog(
        context,
        title: "안면 등록을 위해 카메라 권한이 필요합니다.\n설정에서 카메라 권한을 허용해주세요.",
        cancelText: "취소",
        confirmText: "설정으로 이동",
      );

      if (goSetting) {
        await openAppSettings();
      }
      return false;
    }

    showAppToast(context, "카메라 권한이 필요합니다.");
    return false;
  }

  Future<void> _onStartFaceAuth() async {
    final state = ref.read(faceAuthProvider);
    final notifier = ref.read(faceAuthProvider.notifier);

    if (state.isChecking || state.isSubmitting) return;

    final cachedTrainer = state.trainer;
    final trainer = cachedTrainer ?? await notifier.checkRegistration();
    if (!mounted) return;

    if (trainer == null) {
      await showAppMessageDialog(
        context,
        title: "트레이너 정보를 불러올 수 없습니다.\n다시 시도해주세요.",
      );
      return;
    }

    if (trainer.hasAuthImage && !_reRegConfirmed) {
      final proceed = await showAppConfirmDialog(
        context,
        title: "안면등록 완료상태입니다\n재촬영 하시겠습니까?",
        cancelText: "취소",
        confirmText: "확인",
      );
      if (!mounted) return;

      if (!proceed) {
        context.pop();
        return;
      }

      _reRegConfirmed = true;
    }

    final ok = await _ensureCameraPermission();
    if (!ok) return;

    final imagePath = await context.push<String>("/face-camera");
    if (!mounted) return;

    if (imagePath == null || imagePath.isEmpty) return;

    final base64 = await ImageBase64Util.toBase64ForServer(
      file: File(imagePath),
      maxSide: 340,
      squareStrategy: SquareStrategy.centerCrop,
    );

    final message = await notifier.submitAuthImage(authImageBase64: base64);

    try {
      await File(imagePath).delete();
    } catch (_) {}

    if (!mounted) return;

    if (message == null) {
      final err = ref.read(faceAuthProvider).errorMessage;

      await showAppMessageDialog(
        context,
        title: (err == null || err.trim().isEmpty) ? "안면등록에 실패했습니다." : err,
        confirmText: "승인",
      );
      return;
    }

    await showAppMessageDialog(
      context,
      title: message.isEmpty ? "안면 등록이 완료되었습니다." : message,
    );

    if (!mounted) return;
    context.pop();
  }
}

class GuideStep {
  final String title;
  final Color titleColor;
  final List<String> bullets;
  final String iconAsset;
  final String phoneImage;
  final String signImage;

  GuideStep({
    required this.title,
    required this.titleColor,
    required this.bullets,
    required this.iconAsset,
    required this.phoneImage,
    required this.signImage,
  });
}
