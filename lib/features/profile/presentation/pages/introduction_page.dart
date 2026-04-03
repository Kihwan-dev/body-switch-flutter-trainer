import "dart:convert";
import "dart:io";

import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import "package:body_switch_flutter_trainer/core/utils/app_dialogs.dart";
import "package:body_switch_flutter_trainer/core/utils/app_toast.dart";
import "package:body_switch_flutter_trainer/features/profile/di/profile_providers.dart";
import "package:body_switch_flutter_trainer/features/profile/domain/entities/trainer_instructor_entity.dart";
import "package:body_switch_flutter_trainer/features/profile/domain/repositories/profile_repository.dart";
import "package:dio/dio.dart";
import "package:dotted_border/dotted_border.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";
import "package:image_picker/image_picker.dart";

import "../../../../core/theme/app_colors.dart";

class CurriculumItem {
  final TextEditingController titleController;
  final TextEditingController summaryController;

  String? imageString; // 서버 URL 유지용 (AOS: imageString)
  String? uploadImagePath; // 새 로컬 파일 (AOS: uploadImage)
  String? previewPathOrUrl; // 화면 미리보기(로컬이면 로컬, 아니면 URL)

  int titleLength;
  int summaryLength;

  CurriculumItem()
      : titleController = TextEditingController(),
        summaryController = TextEditingController(),
        titleLength = 0,
        summaryLength = 0;

  void dispose() {
    titleController.dispose();
    summaryController.dispose();
  }
}

class IntroductionPage extends ConsumerStatefulWidget {
  const IntroductionPage({super.key});

  @override
  ConsumerState<IntroductionPage> createState() => _IntroductionPageState();
}

class _IntroductionPageState extends ConsumerState<IntroductionPage> {
  final _greetingsController = TextEditingController();
  final _introductionController = TextEditingController();

  int _greetingsLength = 0;
  final int _maxGreetingsLength = 150;

  final List<String> _selectedKeywords = [];
  final int _maxKeywords = 5;

  List<String> _availableKeywords = [];

  final List<CurriculumItem> _curriculums = [];
  final int _maxCurriculums = 5;

  String? _profileImagePathOrUrl;

  // image1/image2 슬롯 고정 (AOS 1:1)
  final List<String?> _introImages = [null, null];

  final int _maxImages = 2;
  final ImagePicker _imagePicker = ImagePicker();

  String? _profileImageUploadPath;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _loadError;

  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  bool _hasIntroImage(int i) => (_introImages[i] ?? "").trim().isNotEmpty;

  bool _canAddIntroImage() {
    return !(_hasIntroImage(0) && _hasIntroImage(1));
  }

  int _firstEmptyIntroSlot() {
    if (!_hasIntroImage(0)) return 0;
    if (!_hasIntroImage(1)) return 1;
    return -1;
  }

  bool _isHttpUrl(String v) => v.startsWith("http://") || v.startsWith("https://");

  int _resolveIntroSlotByAosPolicy() {
    final v1 = (_introImages[0] ?? "").trim();
    final v2 = (_introImages[1] ?? "").trim();

    final has1 = v1.isNotEmpty;
    final has2 = v2.isNotEmpty;

    if (!has1 && !has2) return 0; // 둘 다 비어있으면 image1
    if (has1 && !has2) return 1; // image1만 있으면 image2
    if (!has1 && has2) return 0; // image2만 있으면 image1
    return 0; // 둘 다 있으면 image1 교체 (AOS 기본)
  }

  Future<void> _pickProfileImage() async {
    final x = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );

    if (x == null) return;

    setState(() {
      _profileImagePathOrUrl = x.path;
      _profileImageUploadPath = x.path;
    });
  }

  Future<void> _pickIntroImage() async {
    if (!_canAddIntroImage()) {
      return;
    }

    final x = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (x == null) return;

    final slot = _firstEmptyIntroSlot();
    if (slot < 0) return;

    setState(() {
      _introImages[slot] = x.path;
    });
  }

  Widget _imageFromPathOrUrl(
    String? pathOrUrl, {
    required double width,
    required double height,
    BorderRadius? radius,
    BoxFit fit = BoxFit.cover,
  }) {
    final v = (pathOrUrl ?? "").trim();

    Widget child;
    if (v.isEmpty) {
      child = Image.asset(
        "assets/images/ic_profile_def.png",
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.person, size: 50, color: AppColors.color94);
        },
      );
    } else if (_isHttpUrl(v)) {
      child = Image.network(
        v,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.person, size: 50, color: AppColors.color94);
        },
      );
    } else {
      child = Image.file(
        File(v),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.person, size: 50, color: AppColors.color94);
        },
      );
    }

    if (radius != null) {
      return ClipRRect(borderRadius: radius, child: child);
    }
    return child;
  }

  String _prettyBody(dynamic data) {
    try {
      if (data is Map || data is List) {
        return const JsonEncoder.withIndent("  ").convert(data);
      }
      return data?.toString() ?? "";
    } catch (_) {
      return data?.toString() ?? "";
    }
  }

  String _formatDioError(DioException e) {
    final status = e.response?.statusCode;
    final method = e.requestOptions.method;
    final path = e.requestOptions.path;
    final body = _prettyBody(e.response?.data);

    final buf = StringBuffer();
    buf.writeln("HTTP $status");
    buf.writeln("$method $path");

    if (body.trim().isNotEmpty) {
      buf.writeln("");
      buf.writeln("[Response Body]");
      buf.writeln(body);
    } else {
      buf.writeln("");
      buf.writeln("[Response Body]");
      buf.writeln("(empty)");
    }

    if ((e.message ?? "").trim().isNotEmpty) {
      buf.writeln("");
      buf.writeln("[Dio Message]");
      buf.writeln(e.message);
    }

    return buf.toString();
  }

  Future<void> _saveIntroduction() async {
    if (_isSaving) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final curriculumsJson = _curriculums
          .map(
            (c) => {
              "title": c.titleController.text.trim(),
              "summary": c.summaryController.text.trim(),
              "imageString": (c.imageString ?? "").trim(), // URL 유지
            },
          )
          .toList();

      // AOS 1:1: curriculums[i].image 파일 파트는 "새로 선택한 로컬 파일"만 전송
      final curriculumImagePaths = _curriculums.map((c) {
        final v = (c.uploadImagePath ?? "").trim(); // 로컬 업로드만
        return v.isEmpty ? "" : v;
      }).toList();

      // await _repo.updateIntroduction(
      //   greetings: _greetingsController.text.trim(),
      //   introduction: _introductionController.text.trim(),
      //   keywords: List<String>.from(_selectedKeywords),
      //   curriculumsJson: curriculumsJson,
      //   profileImagePath: (_profileImageUploadPath ?? "").trim().isEmpty ? null : _profileImageUploadPath!.trim(),
      //   image1Path: (_introImages[0] ?? "").trim().isEmpty ? null : _introImages[0]!.trim(),
      //   image2Path: (_introImages[1] ?? "").trim().isEmpty ? null : _introImages[1]!.trim(),
      //   curriculumImagePaths: curriculumImagePaths,
      // );
      await _repo.updateIntroduction(
          greetings: _greetingsController.text.trim(),
          introduction: _introductionController.text.trim(),
          keywords: List<String>.from(_selectedKeywords),
          curriculumsJson: curriculumsJson,
          profileImagePath: (_profileImageUploadPath ?? "").trim().isEmpty ? null : _profileImageUploadPath!.trim(),
          image1Path: (_introImages[0] ?? "").trim().isEmpty ? null : _introImages[0]!.trim(),
          image2Path: (_introImages[1] ?? "").trim().isEmpty ? null : _introImages[1]!.trim(),
          curriculumImagePaths: _curriculums.map((c) => (c.uploadImagePath ?? "").trim().isEmpty ? "" : c.uploadImagePath!.trim()).toList());

      if (!mounted) return;
      showAppToast(context, "successful");
      context.pop(true);
    } catch (e) {
      if (!mounted) return;

      if (e is DioException) {
        final msg = _formatDioError(e);
        await showAppMessageDialog(context, title: msg);
        return;
      }

      await showAppMessageDialog(context, title: e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    _greetingsController.addListener(() {
      setState(() {
        _greetingsLength = _greetingsController.text.length;
      });
    });

    Future.microtask(_loadInitial);
  }

  Future<void> _loadInitial() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final intro = await _repo.fetchIntroductionInfo();
      final keywords = await _repo.fetchKeywords();

      _availableKeywords = keywords.map((e) => e.name).toList();
      _applyIntroPrefill(intro);

      setState(() {
        _isLoading = false;
        _loadError = null;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loadError = e.toString();
      });
    }
  }

  void _applyIntroPrefill(TrainerInstructorEntity intro) {
    _profileImagePathOrUrl = intro.profileImage;

    _greetingsController.text = intro.greetings ?? "";
    _introductionController.text = intro.introduction ?? "";
    _greetingsLength = _greetingsController.text.length;

    _selectedKeywords
      ..clear()
      ..addAll((intro.keywords ?? []).take(_maxKeywords));

    _introImages[0] = intro.image1;
    _introImages[1] = intro.image2;

    _curriculums.clear();
    final list = intro.curriculums ?? [];
    for (final c in list) {
      final item = CurriculumItem();
      item.titleController.text = c.title ?? "";
      item.summaryController.text = c.summary ?? "";
      item.titleLength = item.titleController.text.length;
      item.summaryLength = item.summaryController.text.length;

      final url = (c.image ?? "").trim();
      item.imageString = url.isEmpty ? "" : url;
      item.previewPathOrUrl = url.isEmpty ? null : url;
      item.uploadImagePath = null;

      _curriculums.add(item);
    }
  }

  @override
  void dispose() {
    _greetingsController.dispose();
    _introductionController.dispose();
    for (final curriculum in _curriculums) {
      curriculum.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_loadError != null && _loadError!.trim().isNotEmpty) {
      return Scaffold(
        backgroundColor: AppColors.white,
        appBar: const BsTopBar(title: "강사소개 관리"),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadInitial,
                child: const Text("다시 시도"),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const BsTopBar(title: "강사소개 관리"),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    margin: const EdgeInsets.only(top: 30),
                    child: Stack(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppColors.colorDe,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: _imageFromPathOrUrl(
                            _profileImagePathOrUrl,
                            width: 100,
                            height: 100,
                            radius: BorderRadius.circular(50),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: GestureDetector(
                            onTap: () {
                              _pickProfileImage();
                            },
                            child: Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: AppColors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Center(
                    child: Text(
                      "사진은 [회원정보 수정]에서 변경할 수 있어요.",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AppColors.color94),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: Text(
                    "강사 소개",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: const [
                    Text("인사말", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
                    Text("*", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.redLight)),
                  ],
                ),
                const SizedBox(height: 8),
                Stack(
                  children: [
                    TextField(
                      controller: _greetingsController,
                      maxLines: 4,
                      maxLength: _maxGreetingsLength,
                      decoration: InputDecoration(
                        hintText: "내용을 입력하여 주세요",
                        hintStyle: const TextStyle(fontSize: 14, color: AppColors.color94),
                        counterText: "",
                        filled: true,
                        fillColor: AppColors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: const BorderSide(color: AppColors.colorDe, width: 0.7),
                        ),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                      style: const TextStyle(fontSize: 14, color: AppColors.black),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 5,
                      child: Text(
                        "$_greetingsLength/$_maxGreetingsLength",
                        style: const TextStyle(fontSize: 12, color: AppColors.color94),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                Row(
                  children: [
                    Row(
                      children: const [
                        Text("이미지 업로드", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.black)),
                        Text("*", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.redLight)),
                      ],
                    ),
                    const Spacer(),
                    const Text("최대 2개", style: TextStyle(fontSize: 12, color: AppColors.color94)),
                  ],
                ),
                const SizedBox(height: 16),

                // AOS 1:1: image1/image2 슬롯 2개 고정 렌더링
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(_maxImages, (index) {
                      final v = _introImages[index];

                      return Container(
                        width: 70,
                        height: 70,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: v == null || v.trim().isEmpty ? AppColors.primary : AppColors.colorDe,
                            width: v == null || v.trim().isEmpty ? 2 : 0.5,
                          ),
                          color: AppColors.white,
                        ),
                        child: InkWell(
                          onTap: () {
                            if (v == null || v.trim().isEmpty) {
                              _pickIntroImage();
                            } else {
                              // AOS는 채워진 상태에서 "탭으로 교체"가 없음(삭제 후 추가만 가능)
                            }
                          },
                          child: Stack(
                            children: [
                              if (v != null && v.trim().isNotEmpty)
                                Positioned.fill(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: _imageFromPathOrUrl(
                                      v,
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                )
                              else
                                Center(
                                  child: SvgPicture.asset(
                                    "assets/icons/ic_green_plus.svg",
                                    width: 24,
                                    height: 24,
                                    colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                                  ),
                                ),
                              if (v != null && v.trim().isNotEmpty)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: InkWell(
                                    onTap: () {
                                      _removeIntroImage(index);
                                    },
                                    child: Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withAlpha(128),
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                      child: const Icon(Icons.close, color: AppColors.white, size: 12),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 30),
                Row(
                  children: const [
                    Text("강사 이력", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
                    Text("*", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.redLight)),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _introductionController,
                  maxLines: 8,
                  decoration: InputDecoration(
                    hintText: "강사 이력을 입력하여 주세요.",
                    hintStyle: const TextStyle(fontSize: 14, color: AppColors.color94),
                    filled: true,
                    fillColor: AppColors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                      borderSide: const BorderSide(color: AppColors.colorDe, width: 0.7),
                    ),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                  style: const TextStyle(fontSize: 14, color: AppColors.black),
                ),

                const SizedBox(height: 30),
                Row(
                  children: [
                    Row(
                      children: const [
                        Text("키워드", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black)),
                        Text("*", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.redLight)),
                      ],
                    ),
                    const SizedBox(width: 8),
                    const Text("최대 5개", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.colorDe)),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _availableKeywords.map((keyword) {
                    final isSelected = _selectedKeywords.contains(keyword);
                    return InkWell(
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedKeywords.remove(keyword);
                          } else {
                            if (_selectedKeywords.length < _maxKeywords) {
                              _selectedKeywords.add(keyword);
                            } else {
                              // TODO: 토스트 메세지
                            }
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : AppColors.colorDe,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.colorDe,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          keyword,
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected ? AppColors.white : AppColors.color4d,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),
                const Text(
                  "대표 커리큘럼",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.black,
                  ),
                ),
                const SizedBox(height: 16),
                ..._curriculums.asMap().entries.map((entry) {
                  return _buildCurriculumItem(entry.key, entry.value);
                }),

                InkWell(
                  onTap: () {
                    if (_curriculums.length < _maxCurriculums) {
                      setState(() {
                        _curriculums.add(CurriculumItem());
                      });
                    } else {
                      // TODO: 토스트 메시지
                    }
                  },
                  child: Row(
                    children: [
                      SvgPicture.asset(
                        "assets/icons/ic_circle_plus.svg",
                        width: 20,
                        height: 20,
                        colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "커리큘럼 추가",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.black),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "최대 5개",
                        style: TextStyle(fontSize: 12, color: AppColors.color94),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: AppColors.white),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: OutlinedButton(
                          onPressed: () => context.pop(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            "취소",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: _saveIntroduction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(
                            "저장",
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isSaving)
            Positioned.fill(
              child: AbsorbPointer(
                absorbing: true,
                child: Container(
                  color: Colors.black.withAlpha(60),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickCurriculumImage(int index) async {
    final x = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (x == null) return;

    setState(() {
      _curriculums[index].uploadImagePath = x.path;
      _curriculums[index].previewPathOrUrl = x.path; // 화면은 새 이미지로 교체
      // imageString은 그대로 유지(AOS처럼 URL 유지)
    });
  }

  void _removeIntroImage(int index) {
    final v2 = (_introImages[1] ?? "").trim();

    setState(() {
      if (index == 0) {
        // AOS 1:1: 첫 번째 삭제 시, 두 번째가 있으면 앞으로 당김
        if (v2.isNotEmpty) {
          _introImages[0] = v2;
          _introImages[1] = null;
        } else {
          _introImages[0] = null;
        }
      } else {
        // 두 번째 삭제는 그대로 비움
        _introImages[1] = null;
      }
    });
  }

  Widget _buildCurriculumItem(int index, CurriculumItem curriculum) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: DottedBorder(
        options: RoundedRectDottedBorderOptions(
          color: AppColors.primary,
          strokeWidth: 2,
          dashPattern: const [6, 4],
          radius: const Radius.circular(10),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.primary100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      "제목",
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        curriculum.dispose();
                        _curriculums.removeAt(index);
                      });
                    },
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Center(
                        child: SvgPicture.asset(
                          "assets/icons/ic_close.svg",
                          width: 10,
                          height: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Stack(
                children: [
                  TextField(
                    controller: curriculum.titleController,
                    maxLength: 15,
                    decoration: InputDecoration(
                      hintText: "내용을 입력하여 주세요.",
                      hintStyle: const TextStyle(fontSize: 14, color: AppColors.color94),
                      counterText: "",
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.colorDe, width: 0.7),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
                    ),
                    style: const TextStyle(fontSize: 14, color: AppColors.black),
                    onChanged: (value) {
                      setState(() {
                        curriculum.titleLength = value.length;
                      });
                    },
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Text(
                      "(${curriculum.titleLength}/15)",
                      style: const TextStyle(fontSize: 12, color: AppColors.color94),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Text(
                "개요",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black),
              ),
              const SizedBox(height: 8),
              Stack(
                children: [
                  TextField(
                    controller: curriculum.summaryController,
                    maxLength: 40,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: "내용을 입력하여 주세요.",
                      hintStyle: const TextStyle(fontSize: 14, color: AppColors.color94),
                      counterText: "",
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.colorDe, width: 0.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: AppColors.colorDe, width: 0.7),
                      ),
                      contentPadding: const EdgeInsets.all(14),
                    ),
                    style: const TextStyle(fontSize: 14, color: AppColors.black),
                    onChanged: (value) {
                      setState(() {
                        curriculum.summaryLength = value.length;
                      });
                    },
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Text(
                      "(${curriculum.summaryLength}/40)",
                      style: const TextStyle(fontSize: 12, color: AppColors.color94),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              const Text(
                "사진 업로드",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.black),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () {
                  _pickCurriculumImage(index);
                },
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.primary, width: 2),
                    color: AppColors.white,
                  ),
                  child: (curriculum.previewPathOrUrl != null && curriculum.previewPathOrUrl!.trim().isNotEmpty)
                      ? _imageFromPathOrUrl(
                          curriculum.previewPathOrUrl,
                          width: 70,
                          height: 70,
                          radius: BorderRadius.circular(4),
                        )
                      : Center(
                          child: SvgPicture.asset(
                            "assets/icons/ic_green_plus.svg",
                            width: 24,
                            height: 24,
                            colorFilter: const ColorFilter.mode(AppColors.primary, BlendMode.srcIn),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
