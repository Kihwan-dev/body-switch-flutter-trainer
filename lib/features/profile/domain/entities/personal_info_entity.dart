// Personal Info Entity - 강사 인사 정보
class PersonalInfoEntity {
  final int trainerId;
  final String? profileImage;
  final String? branchName;
  final List<String>? responsibilities;
  final String classification;
  final String hiredDate;
  final String? leftDate;

  const PersonalInfoEntity({
    required this.trainerId,
    this.profileImage,
    this.branchName,
    this.responsibilities,
    required this.classification,
    required this.hiredDate,
    this.leftDate,
  });
}
