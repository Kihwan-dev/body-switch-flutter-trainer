import "dart:io";
import "dart:typed_data";

import "package:dio/dio.dart";
import "package:http_parser/http_parser.dart";
import "package:image/image.dart" as img;

import "../../domain/entities/personal_info_entity.dart";
import "../../domain/entities/review_entity.dart";
import "../../domain/entities/trainer_instructor_entity.dart";
import "../../domain/entities/trainer_keyword_entity.dart";
import "../../domain/repositories/profile_repository.dart";
import "../datasources/profile_remote_data_source.dart";
import "../dto/personal_info_dto.dart";
import "../dto/review_dto.dart";
import "../dto/trainer_instructor_dto.dart";
import "../dto/trainer_keyword_dto.dart";

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl(this._remote);

  final ProfileRemoteDataSource _remote;

  bool _isHttpUrl(String v) => v.startsWith("http://") || v.startsWith("https://");

  Future<MultipartFile> _multipartFromPathOrUrl(
    String pathOrUrl, {
    required String fallbackFileName, // image1.jpg / image2.jpg
  }) async {
    final v = pathOrUrl.trim();
    if (v.isEmpty) {
      throw Exception("Empty pathOrUrl");
    }

    if (_isHttpUrl(v)) {
      final uri = Uri.parse(v);
      final req = await HttpClient().getUrl(uri);
      final res = await req.close();

      if (res.statusCode < 200 || res.statusCode >= 300) {
        throw Exception("Failed to download image: ${res.statusCode}");
      }

      final bytes = <int>[];
      await for (final chunk in res) {
        bytes.addAll(chunk);
      }

      final decoded = img.decodeImage(Uint8List.fromList(bytes));
      if (decoded == null) {
        throw Exception("Failed to decode downloaded image bytes.");
      }

      // URL(기존 이미지) -> JPEG(100)
      final jpegBytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 100));

      // filename 고정(image1.jpg/image2.jpg)
      final fixedName = fallbackFileName.trim().isEmpty ? "image.jpg" : fallbackFileName.trim();
      final out = File("${Directory.systemTemp.path}/$fixedName");
      await out.writeAsBytes(jpegBytes, flush: true);

      return MultipartFile.fromFile(
        out.path,
        filename: fixedName,
        contentType: MediaType("multipart", "form-data"),
      );
    }

    // JPEG(95)+timestamp 규칙을 타도록 위임
    return _multipartFromLocalFileOnly(v, fallbackFileName: fallbackFileName);
  }

  Future<MultipartFile> _multipartFromLocalFileOnly(
    String filePath, {
    required String fallbackFileName,
  }) async {
    if (filePath.trim().isEmpty) {
      throw Exception("Empty filePath");
    }
    if (_isHttpUrl(filePath)) {
      throw Exception("Local file required.");
    }

    final raw = await File(filePath).readAsBytes();
    final decoded = img.decodeImage(Uint8List.fromList(raw));
    if (decoded == null) {
      throw Exception("Failed to decode image bytes.");
    }
    final jpegBytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 95));

    final dot = filePath.lastIndexOf(".");
    final ext = (dot >= 0 && dot < filePath.length - 1) ? filePath.substring(dot + 1).toLowerCase() : "jpeg";
    final safeExt = ext.isEmpty ? "jpeg" : ext;
    final fileName = "${DateTime.now().millisecondsSinceEpoch}.$safeExt";

    final out = File("${Directory.systemTemp.path}/$fileName");
    await out.writeAsBytes(jpegBytes, flush: true);

    return MultipartFile.fromFile(
      out.path,
      filename: fileName,
      contentType: MediaType("multipart", "form-data"),
    );
  }

  @override
  Future<PersonalInfoEntity> fetchPersonalInfo() async {
    final PersonalInfoDto dto = await _remote.fetchPersonalInfo();
    return dto.toEntity();
  }

  @override
  Future<List<TrainerKeywordEntity>> fetchKeywords() async {
    final List<TrainerKeywordDto> dtos = await _remote.fetchKeywords();
    return dtos.map((e) => e.toEntity()).toList();
  }

  @override
  Future<TrainerInstructorEntity> fetchIntroductionInfo() async {
    final TrainerInstructorDto dto = await _remote.fetchIntroductionInfo();
    return dto.toEntity();
  }

  @override
  Future<void> updateIntroduction({
    required String greetings,
    required String introduction,
    required List<String> keywords,
    required List<Map<String, dynamic>> curriculumsJson,
    String? profileImagePath,
    String? image1Path,
    String? image2Path,
    required List<String> curriculumImagePaths,
  }) async {
    final formData = FormData();

    formData.fields.add(MapEntry("greetings", greetings));
    formData.fields.add(MapEntry("introduction", introduction));

    for (int i = 0; i < keywords.length; i++) {
      formData.fields.add(MapEntry("keywords[$i]", keywords[i]));
    }

    for (int i = 0; i < curriculumsJson.length; i++) {
      final c = curriculumsJson[i];

      formData.fields.add(MapEntry("curriculums[$i].title", (c["title"] ?? "").toString()));
      formData.fields.add(MapEntry("curriculums[$i].summary", (c["summary"] ?? "").toString()));
      formData.fields.add(MapEntry("curriculums[$i].imageString", (c["imageString"] ?? "").toString()));

      if (i < curriculumImagePaths.length) {
        final path = curriculumImagePaths[i].trim();
        if (path.isNotEmpty) {
          formData.files.add(
            MapEntry(
              "curriculums[$i].image",
              await _multipartFromLocalFileOnly(path, fallbackFileName: "curriculum_$i.jpg"),
            ),
          );
        }
      }
    }

    if (profileImagePath != null && profileImagePath.trim().isNotEmpty) {
      formData.files.add(
        MapEntry(
          "profileImage",
          await _multipartFromLocalFileOnly(
            profileImagePath.trim(),
            fallbackFileName: "profileImage.jpg",
          ),
        ),
      );
    }

    if (image1Path != null && image1Path.trim().isNotEmpty) {
      formData.files.add(
        MapEntry(
          "image1",
          await _multipartFromPathOrUrl(image1Path.trim(), fallbackFileName: "image1.jpg"),
        ),
      );
    }

    if (image2Path != null && image2Path.trim().isNotEmpty) {
      formData.files.add(
        MapEntry(
          "image2",
          await _multipartFromPathOrUrl(image2Path.trim(), fallbackFileName: "image2.jpg"),
        ),
      );
    }

    await _remote.updateIntroductionFormData(formData: formData);
  }

  @override
  Future<List<ReviewEntity>> fetchWrittenReviews({String? sortBy}) async {
    final List<ReviewDto> dtos = await _remote.fetchWrittenReviews(sortBy: sortBy);
    return dtos.map((e) => e.toEntity()).toList();
  }
}
