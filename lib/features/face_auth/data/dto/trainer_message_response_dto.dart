class TrainerMessageResponseDto {
  final String message;

  const TrainerMessageResponseDto({required this.message});

  factory TrainerMessageResponseDto.fromJson(Map<String, dynamic> json) {
    return TrainerMessageResponseDto(
      message: (json["message"] as String?) ?? "",
    );
  }
}
