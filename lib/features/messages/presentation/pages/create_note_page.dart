import 'dart:io';
import 'package:body_switch_flutter_trainer/features/messages/presentation/providers/lecture_notes_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';

class CreateNotePage extends StatefulWidget {
  final String? memberId;
  final String? memberName;
  final LectureNoteItem? note;

  const CreateNotePage({
    super.key,
    this.memberId,
    this.memberName,
    this.note,
  });

  @override
  State<CreateNotePage> createState() => _CreateNotePageState();
}

class _CreateNotePageState extends State<CreateNotePage> {
  final TextEditingController _noteController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();

  File? _image1;
  File? _image2;
  String? _image1Url;
  String? _image2Url;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    // 수정 모드인 경우 기존 데이터 로드
    if (widget.note != null) {
      _noteController.text = widget.note?.note ?? "";

      final images = widget.note?.images ?? const [];
      if (images != null && images.isNotEmpty) {
        _image1Url = images[0];
        if (images.length > 1) {
          _image2Url = images[1];
        }
      }
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    if (_image1 != null && _image2 != null) {
      return; // 이미 2장 선택됨
    }

    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          if (_image1 == null) {
            _image1 = File(pickedFile.path);
          } else if (_image2 == null) {
            _image2 = File(pickedFile.path);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('이미지 선택 실패: $e')),
        );
      }
    }
  }

  void _removeImage1() {
    setState(() {
      _image1 = null;
      _image1Url = null;
    });
  }

  void _removeImage2() {
    setState(() {
      _image2 = null;
      _image2Url = null;
    });
  }

  Future<void> _saveNote() async {
    if (_noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('내용을 입력 해주세요')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    // TODO: 실제 API 호출로 대체
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.note != null ? '수정되었습니다' : '성공적으로 등록되었습니다',
        ),
      ),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditMode = widget.note != null;
    final bool hasImage1 = _image1 != null || _image1Url != null;
    final bool hasImage2 = _image2 != null || _image2Url != null;
    final bool canAddImage = !hasImage1 || !hasImage2;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: const Border(
          bottom: BorderSide(
            color: AppColors.colorF1,
            width: 1,
          ),
        ),
        leading: IconButton(
          icon: SvgPicture.asset(
            'assets/icons/ic_back.svg',
            width: 16,
            height: 16,
          ),
          onPressed: () => context.pop(),
        ),
        title: Text(
          '강의노트 작성',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.black,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.home_outlined, color: AppColors.black),
            onPressed: () {
              context.go('/main');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 14),
                  const Text(
                    '피드',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(minHeight: 180),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.colorDe,
                        width: 0.5,
                      ),
                    ),
                    child: TextField(
                      controller: _noteController,
                      maxLines: null,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.black,
                      ),
                      decoration: const InputDecoration(
                        hintText: '내용을 입력하여 주세요.',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.color94,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          '사진업로드',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.black,
                          ),
                        ),
                      ),
                      const Text(
                        '최대 2장',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.color94,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      // 이미지 1
                      if (hasImage1)
                        _buildImageContainer(
                          image: _image1,
                          imageUrl: _image1Url,
                          onRemove: _removeImage1,
                        ),

                      // 이미지 2
                      if (hasImage2) ...[
                        const SizedBox(width: 12),
                        _buildImageContainer(
                          image: _image2,
                          imageUrl: _image2Url,
                          onRemove: _removeImage2,
                        ),
                      ],

                      // 추가 버튼
                      if (canAddImage) ...[
                        if (hasImage1 || hasImage2) const SizedBox(width: 12),
                        _buildAddImageButton(),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 저장 버튼
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveNote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: AppColors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          '저장',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageContainer({
    required File? image,
    required String? imageUrl,
    required VoidCallback onRemove,
  }) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.colorDe,
          width: 0.5,
        ),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: image != null
                ? Image.file(
                    image,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                  )
                : imageUrl != null
                    ? Image.network(
                        imageUrl,
                        width: 70,
                        height: 70,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            width: 70,
                            height: 70,
                            color: AppColors.colorF1,
                            child: const Icon(
                              Icons.image,
                              size: 30,
                              color: AppColors.color94,
                            ),
                          );
                        },
                      )
                    : Container(
                        width: 70,
                        height: 70,
                        color: AppColors.colorF1,
                      ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  size: 12,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddImageButton() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        child: Center(
          child: SvgPicture.asset(
            'assets/icons/ic_green_plus.svg',
            width: 24,
            height: 24,
          ),
        ),
      ),
    );
  }
}
