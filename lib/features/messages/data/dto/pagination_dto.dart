class PaginationDto<T> {
  final int totalElements;
  final int size;
  final int number;
  final T? content;

  const PaginationDto({
    required this.totalElements,
    required this.size,
    required this.number,
    required this.content,
  });

  static PaginationDto<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(dynamic content) parseContent,
  ) {
    return PaginationDto<T>(
      totalElements: (json["totalElements"] as num?)?.toInt() ?? 0,
      size: (json["size"] as num?)?.toInt() ?? 0,
      number: (json["number"] as num?)?.toInt() ?? 0,
      content: json["content"] == null ? null : parseContent(json["content"]),
    );
  }
}
