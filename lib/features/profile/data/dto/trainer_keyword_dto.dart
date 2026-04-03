// Trainer Keyword DTO - 강사 키워드 정보
import 'package:body_switch_flutter_trainer/features/profile/domain/entities/trainer_instructor_entity.dart';
import 'package:body_switch_flutter_trainer/features/profile/domain/entities/trainer_keyword_entity.dart';

class TrainerKeywordDto {
  final int id; // 키워드 ID
  final String name; // 키워드 이름

  const TrainerKeywordDto({
    required this.id,
    required this.name,
  });

  factory TrainerKeywordDto.fromJson(Map<String, dynamic> json) {
    return TrainerKeywordDto(
      id: json['id'] as int,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  // DTO를 Entity로 변환
  TrainerKeywordEntity toEntity() {
    return TrainerKeywordEntity(
      id: id,
      name: name,
    );
  }
}
