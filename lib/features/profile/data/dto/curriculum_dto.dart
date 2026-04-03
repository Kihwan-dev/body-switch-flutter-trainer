import 'package:body_switch_flutter_trainer/features/profile/domain/entities/curriculum_entity.dart';

class CurriculumDto {
  final int? curriculumId;
  final String? title;
  final String? summary;

  // AOS 1:1
  final String? imageString;

  final String? image;

  const CurriculumDto({
    this.curriculumId,
    this.title,
    this.summary,
    this.imageString,
    this.image,
  });

  factory CurriculumDto.fromJson(Map<String, dynamic> json) {
    return CurriculumDto(
      curriculumId: json["curriculumId"] as int?,
      title: json["title"] as String?,
      summary: json["summary"] as String?,
      imageString: json["imageString"] as String?, // AOS 1:1
      image: json["image"] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (curriculumId != null) "curriculumId": curriculumId,
      if (title != null) "title": title,
      if (summary != null) "summary": summary,
      if (imageString != null) "imageString": imageString, // AOS 1:1
      if (image != null) "image": image,
    };
  }

  CurriculumEntity toEntity() {
    return CurriculumEntity(
      curriculumId: curriculumId,
      title: title,
      summary: summary,
      imageString: imageString, // AOS 1:1
      image: image,
    );
  }
}
