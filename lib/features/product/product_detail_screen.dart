import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/product/rating_screen.dart';
import '../../core/api_config.dart';
import '../../core/localization/t.dart';
import '../../core/session/session.dart';
import '../../utils/auth_user.dart';
import '../../utils/avatar_helper.dart';
import '../auth/login.dart';

class ProductDetailScreen extends StatefulWidget {
  final String token;

  const ProductDetailScreen({super.key, required this.token});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final AuthUser _authUser = AuthUser();
  bool showAllReviews = false;

  Map<String, dynamic>? lotData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchLotDetails();
  }

  Future<void> fetchLotDetails() async {
    try {
      final uri = Uri.parse(
        "${ApiConfig.baseUrl}details",
      ).replace(queryParameters: {"token": widget.token});

      debugPrint("🌍 FULL API URL: $uri");
      debugPrint("📦 TOKEN: ${widget.token}");

      final response = await _authUser.callApi(
        method: "GET",
        api: "details",
        requireAuth: userSession.authToken != null,
        data: {"token": widget.token},
      );

      debugPrint("📥 RESPONSE: $response");

      if (!mounted) return;

      if (response != null && response["status"] == 1) {
        setState(() {
          lotData = response["data"];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      _showInvalidLotDialog();
    }
  }

  void _showInvalidLotDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          t("Invalid Lot Number"),
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        content: Text(
          t("The entered lot number is invalid or does not exist."),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // close dialog
              Navigator.pop(context); // go back to scanner
            },
            child: Text(t("OK")),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: SafeArea(
        top: true,
        bottom: false,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : lotData == null
            ? const SizedBox()
            : buildContent(),
      ),
    );
  }

  Widget buildContent() {
    final int lotId = lotData!["id"];
    final product = lotData!["product"];
    final user = product["user"];
    final images = product["images"] ?? [];
    final country = lotData!["country"];
    final bool canGiveReview = lotData!["can_give_review"] ?? false;
    final bool isLoggedIn = userSession.isLoggedIn.value;
    final bool enableButton = !isLoggedIn || canGiveReview;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ================= VERIFIED BAR =================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  gradient: AppColors.mainGreenGradient,
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.white, size: 18),
                      SizedBox(width: 8),
                      Text(
                        t("Product is verified & safe to Use"),
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              /// ================= HERO IMAGE =================
              SizedBox(
                height: 230,
                width: double.infinity,
                child: Stack(
                  children: [
                    /// 🔥 Image Slider
                    PageView.builder(
                      itemCount: images.isNotEmpty ? images.length : 1,
                      itemBuilder: (context, index) {
                        final imageUrl = images.isNotEmpty
                            ? images[index]["url"]
                            : "";

                        return Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;

                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (_, __, ___) => Image.asset(
                            "assets/images/tomato.jpg",
                            fit: BoxFit.cover,
                          ),
                        );
                      },
                    ),

                    /// ⭐ Rating Badge
                    Positioned(
                      top: 20,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "${product["average_review"] ?? 0}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    /// 🔗 Share Button
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: Container(
                        height: 42,
                        width: 42,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.share,
                          size: 20,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              /// ================= PRODUCT TITLE =================
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: Column(
                  // Remove Expanded, use Column directly
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product["name"] ?? "",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2), // Add spacing between rows
                    Text(
                      user["business_name"] ?? "",
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        height: 1,
                      ),
                      maxLines: 1, // Optional: add ellipsis if needed
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              /// ================= GREEN BATCH CARD =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppColors.mainGreenGradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _batchRow(
                        t("Quantity"),
                        "${lotData!["quantity"]} ${lotData!["unit"]}",
                        t("Batch Number"),
                        lotData!["number"],
                      ),
                      const SizedBox(height: 2),
                      Divider(color: Colors.white12),
                      const SizedBox(height: 0),
                      _batchRow(
                        t("Production"),
                        lotData!["production_date"] ?? t("N/A"),
                        t("Method"),
                        lotData!["method"] ?? t("Conventional"),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// ================= FARMER CARD =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Color(0xFFFFF9F0),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AvatarHelper.getBackgroundColor(user["business_name"]),
                        child: ClipOval(
                          child: (user["logo"] != null &&
                              user["logo"].toString().isNotEmpty)
                              ? Image.network(
                            user["logo"],
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) {
                              return Text(
                                AvatarHelper.getInitials(user["business_name"]),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                  color: AvatarHelper.getTextColor(user["business_name"]),
                                ),
                              );
                            },
                          )
                              : Text(
                            AvatarHelper.getInitials(user["business_name"]),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                              color: AvatarHelper.getTextColor(user["business_name"]),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user["business_name"] ?? "",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Text(
                                  "SIRET No: ",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  user["siret_number"] ?? "",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 4),
                                const Icon(
                                  Icons.verified,
                                  size: 20,
                                  color: Colors.green,
                                ),
                              ],
                            ),

                            const SizedBox(height: 2),
                            if (user["location"] != null)
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 16,
                                    color: Colors.black54,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    user["location"] ?? "",
                                    style: const TextStyle(
                                      color: Colors.black45,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              /// ================= DESCRIPTION =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9F0),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.borderColor),
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(
                      dividerColor:
                          Colors.transparent, // removes default divider
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 0,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(
                        16,
                        12,
                        16,
                        16,
                      ),

                      iconColor: Colors.black87,
                      collapsedIconColor: Colors.black87,

                      title: Row(
                        children: [
                          Icon(
                            Icons.description_outlined,
                            size: 18,
                            color: Colors.black87,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t("Product Description"),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),

                      children: [
                        const Divider(
                          height: 1,
                          thickness: 1,
                          color: Color(0xFFE0E0E0),
                        ),

                        const SizedBox(height: 12),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            product["description"] ??
                                t("No description available"),
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsetsGeometry.fromSTEB(16, 0, 16, 0),
                child: _recentReviewCard(
                  reviews: lotData!["reviews"] ?? [],
                  avgRating: (product["average_review"] ?? 0).toDouble(),
                  totalReviews: product["total_reviews"] ?? 0,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),

        /// ================= BOTTOM BUTTONS =================
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF9F0),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(0),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 15,
                ),
              ],
            ),
            child: Row(
              children: [
                /// 🔹 REPORT BUTTON (Smaller)
                Expanded(
                  flex: 4, // 👈 smaller width
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      side: BorderSide(
                        color: AppColors.borderColor, // 👈 border color
                      ),
                    ),
                    onPressed: () {},
                    icon: const Icon(
                      Icons.report_outlined,
                      color: AppColors.primary, // 👈 icon color
                    ),
                    label: Text(
                      t("Report"),
                      style: TextStyle(
                        color: AppColors.primary, // 👈 text color
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                /// 🔹 RATE BUTTON (Wider)
                Expanded(
                  flex: 7, // 👈 bigger width
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFA726), Color(0xFFFF8F00)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: enableButton
                          ? () async {
                              final int productId = lotId;

                              if (!isLoggedIn) {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LoginScreen(
                                      redirectToRating: true,
                                      // productId: productId,
                                      lotToken: widget.token,
                                    ),
                                  ),
                                );

                                if (result == true) {
                                  await fetchLotDetails();
                                }
                                return;
                              }

                              if (!canGiveReview) return;

                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RatingScreen(
                                    lotId: lotId,
                                    productName: product["name"] ?? "",
                                    batchNumber: lotData!["number"] ?? "",
                                    quantity:
                                        "${lotData!["quantity"]} ${lotData!["unit"]}",
                                    method:
                                        lotData!["method"] ?? "Conventional",
                                    imageUrl: images.isNotEmpty
                                        ? images.first["url"] ?? ""
                                        : "",
                                  ),
                                ),
                              );

                              if (result == true) {
                                fetchLotDetails();
                              }
                            }
                          : null,
                      icon: const Icon(
                        Icons.star,
                        color: Colors.white, // 👈 icon white
                      ),

                      label: Text(
                        !isLoggedIn
                            ? t("Login to Rate")
                            : canGiveReview
                            ? t("Rate the Product")
                            : t("Already Reviewed"),
                        style: const TextStyle(
                          color: Colors.white, // 👈 text white
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _batchRow(
    String leftTitle,
    String leftValue,
    String rightTitle,
    String rightValue,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                leftTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),

              Text(
                leftValue,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rightTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                rightValue,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recentReviewCard({
    required List reviews,
    required double avgRating,
    required int totalReviews,
  }) {
    final List visibleReviews = showAllReviews
        ? reviews
        : reviews.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// 🔹 Top Rating Section
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                avgRating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5A2D0C),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(
                      5,
                      (index) => Icon(
                        index < avgRating.round()
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${t("Based on")} $totalReviews ${t("reviews")}",
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(color: Colors.grey.shade300),
          const SizedBox(height: 12),

          /// 🔹 If no reviews
          if (reviews.isEmpty)
            Text(
              t("No reviews yet."),
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),

          /// 🔹 Review List
          ...visibleReviews.map((review) {
            final int rating = review["rating"] ?? 0;
            final String userName = review["user"] ?? "Anonymous";
            final String comment = review["review"] ?? "";

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 6),

                Row(
                  children: List.generate(
                    5,
                    (index) => Icon(
                      index < rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 18,
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  comment,
                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                ),

                const SizedBox(height: 16),
              ],
            );
          }),

          /// 🔹 Load More / Show Less
          if (reviews.length > 2)
            Center(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    showAllReviews = !showAllReviews;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        showAllReviews
                            ? t("Show less reviews")
                            : t("Load more reviews"),
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        showAllReviews
                            ? Icons.keyboard_arrow_up
                            : Icons.chevron_right,
                        size: 18,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

}
