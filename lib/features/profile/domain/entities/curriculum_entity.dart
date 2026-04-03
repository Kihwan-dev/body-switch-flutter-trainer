class CurriculumEntity {
  final int? curriculumId;
  final String? title;
  final String? summary;

  // AOS 1:1: 기존 이미지 URL 유지용(서버 필드)
  final String? imageString;

  // 표시용 URL(서버 필드)
  final String? image;

  const CurriculumEntity({
    this.curriculumId,
    this.title,
    this.summary,
    this.imageString,
    this.image,
  });
}
