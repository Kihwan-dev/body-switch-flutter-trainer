import '../../domain/entities/branch_entity.dart';

// Branch DTO - 지점 정보 API 응답 데이터 모델
class BranchDto {
  final int? branchId; // 지점 ID
  final String branchName; // 지점 이름

  const BranchDto({
    this.branchId,
    required this.branchName,
  });

  factory BranchDto.fromJson(Map<String, dynamic> json) {
    return BranchDto(
      branchId: json['branchId'] as int?,
      branchName: json['branchName'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (branchId != null) 'branchId': branchId,
      'branchName': branchName,
    };
  }

  // DTO를 Entity로 변환
  BranchEntity toEntity() {
    return BranchEntity(
      branchId: branchId,
      branchName: branchName,
    );
  }
}
