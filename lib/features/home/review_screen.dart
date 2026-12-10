import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/home/home_screen.dart';
import '../../core/localization/t.dart';
import '../../utils/auth_user.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final AuthUser _authUser = AuthUser();

  List<dynamic> reviewList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchReviews();
  }

  Future<void> fetchReviews() async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "reviews",
    );

    if (response != null && response["status"] == 1) {
      setState(() {
        reviewList = response["data"];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
              (route) => false,
        );
        return false; // 🔥 prevent default pop
      },
      child: Scaffold(
        backgroundColor: AppColors.backGroundColor,
        body: SafeArea(
          child: Column(
            children: [
              /// ================= HEADER =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.secondary,
                          size: 22,
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HomeScreen(),
                            ),
                                (route) => false,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t("My Reviews"),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          t("Your recent product reviews"),
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
      
              /// ================= BODY =================
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : reviewList.isEmpty
                    ? Center(
                  child: Text(t("No reviews found")),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  itemCount: reviewList.length,
                  itemBuilder: (context, index) {
                    final review = reviewList[index];
                    return _buildReviewCard(review);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewCard(dynamic review) {
    int rating = review["rating"] ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// Product Name
          Text(
            review["product_name"] ?? "",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          /// Stars
          Row(
            children: List.generate(
              5,
                  (index) => Icon(
                index < rating ? Icons.star : Icons.star_border,
                color: Colors.deepOrange,
                size: 18,
              ),
            ),
          ),

          const SizedBox(height: 4),

          /// Experience / Review
          Text(
            review["review"] ??
                t("No review provided"),
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 4),

          /// Date + Time
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                review["date"] ?? "",
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 15),
              const Icon(
                Icons.access_time,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                review["time"] ?? "",
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}