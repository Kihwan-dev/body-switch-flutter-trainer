import "../../domain/entities/review_entity.dart";

class ReviewDto {
  final int reviewId;
  final double rating;
  final String review;
  final bool liked;
  final int likeCount;
  final int commentCount;
  final String postedDate;
  final String? image1;
  final String? image2;
  final String postedMemberName;
  final String? trainerName;
  final String? postedMemberImage;

  const ReviewDto({
    required this.reviewId,
    required this.rating,
    required this.review,
    required this.liked,
    required this.likeCount,
    required this.commentCount,
    required this.postedDate,
    required this.image1,
    required this.image2,
    required this.postedMemberName,
    required this.trainerName,
    required this.postedMemberImage,
  });

  factory ReviewDto.fromJson(Map<String, dynamic> json) {
    return ReviewDto(
      reviewId: (json["reviewId"] as num).toInt(),
      rating: (json["rating"] as num).toDouble(),
      review: (json["review"] ?? "").toString(),
      liked: (json["liked"] as bool?) ?? false,
      likeCount: (json["likeCount"] as num?)?.toInt() ?? 0,
      commentCount: (json["commentCount"] as num?)?.toInt() ?? 0,
      postedDate: (json["postedDate"] ?? "").toString(),
      image1: json["image1"]?.toString(),
      image2: json["image2"]?.toString(),
      postedMemberName: (json["postedMemberName"] ?? "").toString(),
      trainerName: json["trainerName"]?.toString(),
      postedMemberImage: json["postedMemberImage"]?.toString(),
    );
  }

  ReviewEntity toEntity() {
    return ReviewEntity(
      reviewId: reviewId,
      rating: rating,
      review: review,
      liked: liked,
      likeCount: likeCount,
      commentCount: commentCount,
      postedDate: postedDate,
      image1: image1,
      image2: image2,
      postedMemberName: postedMemberName,
      trainerName: trainerName,
      postedMemberImage: postedMemberImage,
    );
  }
}
