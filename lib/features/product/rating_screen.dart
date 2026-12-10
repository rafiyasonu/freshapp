import 'dart:async';
import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/home/review_screen.dart';

import '../../core/localization/t.dart';
import '../../utils/auth_user.dart';
import '../consumer/consumer_dashboard.dart';

class RatingScreen extends StatefulWidget {
  final int lotId;
  final String productName;
  final String batchNumber;
  final String quantity;
  final String method;
  final String imageUrl;

  const RatingScreen({
    super.key,
    required this.lotId,
    required this.productName,
    required this.batchNumber,
    required this.quantity,
    required this.method,
    required this.imageUrl,
  });

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final AuthUser _authUser = AuthUser();
  final TextEditingController reviewController = TextEditingController();

  int selectedRating = 0;
  bool isLoading = false;
  bool isSubmitted = false;

  static const int maxCharacters = 500;

  @override
  void dispose() {
    reviewController.dispose();
    super.dispose();
  }

  Future<void> submitRating() async {
    if (selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t("Please select a star rating"))),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await _authUser.callApi(
        method: "POST",
        api: "products/${widget.lotId}/review",
        data: {
          "rating": selectedRating.toString(),
          "review": reviewController.text.trim(),
        },
      );

      setState(() {
        isLoading = false;
      });

      if (response != null && response["status"] == 1) {
        setState(() {
          isSubmitted = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"])),
        );

        // Auto return after 2 seconds
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const ReviewScreen(),
              ),
            );
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response?["message"] ?? t("Failed to submit review"),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t("Something went wrong"))),
      );
    }
  }

  Widget buildStar(int index) {
    return IconButton(
      onPressed: () {
        setState(() {
          selectedRating = index;
        });
      },
      icon: Icon(
        index <= selectedRating ? Icons.star : Icons.star_border,
        color: Colors.amber,
        size: 32,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: SafeArea(
        child: Column(
          children: [

            /// ================= HEADER =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: AppColors.secondary, size: 22,),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t("Rate the Product"),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        t("Share your opinion this product"),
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 30),

                    /// ================= PRODUCT CARD (STATIC) =================
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF9F0),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.borderColor),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: widget.imageUrl.isNotEmpty
                                ? Image.network(
                              widget.imageUrl,
                              height: 70,
                              width: 70,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Image.asset(
                                "assets/images/tomato.jpg",
                                height: 70,
                                width: 70,
                                fit: BoxFit.cover,
                              ),
                            )
                                : Image.asset(
                              "assets/images/tomato.jpg",
                              height: 70,
                              width: 70,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.productName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      "${widget.batchNumber}",
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      "•",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "${widget.quantity}",
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      t("Method: "),
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600),
                                    ),
                                    Text(
                                      widget.method,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    /// ================= RATE TITLE =================
                    Text(
                      t("Rate the Product"),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// ================= STAR SECTION =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _ratingItem(1, t("Terrible")),
                        _ratingItem(2, t("Bad")),
                        _ratingItem(3, t("Okay")),
                        _ratingItem(4, t("Good")),
                        _ratingItem(5, t("Great")),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// ================= REVIEW BOX =================
                    Text(
                      t("Tell Your Opinion"),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.borderColor)
                      ),
                      child: TextField(
                        controller: reviewController,
                        maxLength: maxCharacters,
                        maxLines: 4,
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          hintText: t("Write your review (optional)"),
                          hintStyle: TextStyle(color: AppColors.secondary),
                          border: InputBorder.none,
                          counterText: "",
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),

            /// ================= SUBMIT BUTTON =================
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: AppColors.mainGreenGradient,
                    borderRadius: BorderRadius.all(Radius.circular(40)),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                    onPressed: isLoading ? null : submitRating,
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                      t("Submit your review"),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ratingItem(int index, String label) {
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              selectedRating = index;
            });
          },
          child: Icon(
            selectedRating >= index
                ? Icons.star
                : Icons.star_border,
            color: Colors.orange,
            size: 32,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black54),
        ),
      ],
    );
  }

}
