class ReviewEntity {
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

  const ReviewEntity({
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
}
