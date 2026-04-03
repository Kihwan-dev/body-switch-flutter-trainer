import "package:cached_network_image/cached_network_image.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:go_router/go_router.dart";
import "package:body_switch_flutter_trainer/core/presentation/widgets/bs_top_bar.dart";
import "../../../../core/presentation/main_screen.dart";
import "../../../../core/theme/app_colors.dart";
import "../../domain/entities/review_entity.dart";
import "../providers/written_review_provider.dart";

class ReviewManagementPage extends ConsumerWidget {
  const ReviewManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(writtenReviewProvider);
    final notifier = ref.read(writtenReviewProvider.notifier);

    final isLatestSelected = state.sortBy == null;
    final isRatingSelected = state.sortBy == "RATING";

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: const BsTopBar(title: "내 리뷰 관리"),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 6, 16),
            child: Row(
              children: [
                const Text(
                  "작성한 리뷰",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
                ),
                const SizedBox(width: 4),
                Text(
                  "${state.reviews.length}",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: notifier.setLatest,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      "최신순",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isLatestSelected ? AppColors.primary : AppColors.color94,
                      ),
                    ),
                  ),
                ),
                const Text("|", style: TextStyle(color: AppColors.color94)),
                GestureDetector(
                  onTap: notifier.setRating,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      "평점순",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isRatingSelected ? AppColors.primary : AppColors.color94,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _WrittenReviewsBody(
              isLoading: state.isLoading,
              error: state.error,
              reviews: state.reviews,
              onRetry: notifier.refresh,
            ),
          ),
        ],
      ),
    );
  }
}

class _WrittenReviewsBody extends StatelessWidget {
  const _WrittenReviewsBody({
    required this.isLoading,
    required this.error,
    required this.reviews,
    required this.onRetry,
  });

  final bool isLoading;
  final String? error;
  final List<ReviewEntity> reviews;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error!,
              style: const TextStyle(fontSize: 14, color: AppColors.color94),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(onPressed: onRetry, child: const Text("다시 시도")),
          ],
        ),
      );
    }

    if (reviews.isEmpty) {
      return const Center(
        child: Text("빈 리뷰 목록", style: TextStyle(fontSize: 16, color: AppColors.color94)),
      );
    }

    return ListView.builder(
      itemCount: reviews.length,
      itemBuilder: (context, index) => _ReviewListItem(review: reviews[index]),
    );
  }
}

class _ReviewListItem extends StatelessWidget {
  const _ReviewListItem({required this.review});

  final ReviewEntity review;

  @override
  Widget build(BuildContext context) {
    final displayName = (review.trainerName != null && review.trainerName!.trim().isNotEmpty) ? review.trainerName! : review.postedMemberName;

    final showImage = (review.image1 != null && review.image1!.trim().isNotEmpty) || (review.image2 != null && review.image2!.trim().isNotEmpty);

    final imageUrl = (review.image1 != null && review.image1!.trim().isNotEmpty) ? review.image1! : (review.image2 ?? "");

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 50,
                  height: 50,
                  child: ClipOval(
                    child: Container(
                      color: AppColors.color94,
                      child: (review.postedMemberImage == null || review.postedMemberImage!.trim().isEmpty)
                          ? Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover)
                          : CachedNetworkImage(
                              imageUrl: review.postedMemberImage!,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => const Center(
                                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator()),
                              ),
                              errorWidget: (_, __, ___) => Image.asset("assets/images/ic_profile_def.png", fit: BoxFit.cover),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.black),
                        ),
                        const Spacer(),
                        Text(
                          review.postedDate,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.color94),
                        ),
                      ],
                    ),
                  ),
                ),
                SvgPicture.asset("assets/icons/ic_review_dot_three.svg", width: 24, height: 24),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _Stars(rating: review.rating),
                const SizedBox(width: 4),
                Text(
                  review.rating.toString(),
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.black),
                ),
              ],
            ),
          ),
          if (showImage) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: (imageUrl.trim().isEmpty)
                      ? Container(color: AppColors.colorDE)
                      : CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                          errorWidget: (_, __, ___) => Container(color: AppColors.colorDE),
                        ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                review.review,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w300, color: AppColors.black),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: SvgPicture.asset(
                    "assets/icons/ic_review_like.svg",
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      review.liked ? AppColors.primary : AppColors.black,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
                Text(
                  "${review.likeCount}",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.black),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {},
                  icon: SvgPicture.asset("assets/icons/ic_review_comment.svg", width: 24, height: 24),
                ),
                Text(
                  "${review.commentCount}",
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w300, color: AppColors.black),
                ),
              ],
            ),
          ),
          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: AppColors.colorF1),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final int full = rating.floor().clamp(0, 5);
    final int empty = (5 - full).clamp(0, 5);

    return Row(
      children: [
        for (int i = 0; i < full; i++) const Icon(Icons.star, size: 16, color: AppColors.yellow),
        for (int i = 0; i < empty; i++) const Icon(Icons.star_border, size: 16, color: AppColors.colorDE),
      ],
    );
  }
}
