import 'package:flutter/material.dart';
import 'package:freshapp/features/consumer/consumer_dashboard.dart';
import 'package:freshapp/features/home/qr_scanner_screen.dart';
import 'package:freshapp/features/home/review_screen.dart';
import 'package:freshapp/features/home/scan_history_screen.dart';
import '../../core/localization/t.dart';
import '../../core/localization/translation_service.dart';
import '../../core/session/session.dart';
import '../../core/theme/colors.dart';
import '../../utils/auth_user.dart';
import '../../utils/avatar_helper.dart';
import '../initial_screens/select_language.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthUser _authUser = AuthUser();

  bool _isLoading = true;

  int totalScanned = 0;
  int totalReviewed = 0;

  List recentScanned = [];
  List recentReviews = [];

  @override
  void initState() {
    super.initState();
    _fetchHomeData();
  }

  Future<void> _fetchHomeData() async {
    setState(() => _isLoading = true);

    final response = await _authUser.callApi(
      method: "GET",
      api: "dashboard", // 👈 change if your endpoint name is different
    );

    if (response != null && response["status"] == 1) {
      final data = response["data"];

      setState(() {
        totalScanned = data["total_scanned"] ?? 0;
        totalReviewed = data["total_reviewed"] ?? 0;
        recentScanned = data["recent_scanned"] ?? [];
        recentReviews = data["recent_reviwes"] ?? [];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      bottomNavigationBar: const CustomBottomNav(),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// 🔹 TOP BAR
              Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    /// Logo + Name
                    Image.asset(
                      'assets/images/horizontal_logo.png',
                      height: 36,
                    ),

                    /// Language Selector
                    GestureDetector(
                      onTap: () async {
                        final changed = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SelectLanguage(),
                          ),
                        );

                        if (changed == true) {
                          setState(() {});
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          border:
                          Border.all(color: AppColors.borderColor),
                        ),
                        child: Row(
                          children: [
                            Text(
                              TranslationService.languageFlag,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              TranslationService.languageName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              /// ================= STAT CARDS =================
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      icon: Icons.inventory_2_outlined,
                      value: totalScanned.toString(),
                      label: t("Total Scanned"),
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _statCard(
                      icon: Icons.campaign_outlined,
                      value: totalReviewed.toString(),
                      label: t("Total reviewed"),
                      color: AppColors.secondary,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// ================= RECENT SCANNED =================
              _recentScanCard(),

              const SizedBox(height: 20),

              /// ================= RECENT REVIEWS =================

              _recentReviewCard(),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // 🔹 STAT CARD
  // ==========================================================

  Widget _statCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsGeometry.fromSTEB(10, 10, 0, 0),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: color,
              child: Icon(icon, color: Colors.white, size: 16),
            ),
          ),
          const SizedBox(width: 10),
          Expanded( // Add this to constrain the width
            child: Padding(
              padding: const EdgeInsetsGeometry.fromSTEB(0, 5, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.2, // Increased from 1 to avoid clipping
                    ),
                  ),
                  const SizedBox(height: 0),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                      height: 1.2, // Increased from 1 to avoid clipping
                    ),
                    softWrap: true, // This is true by default, but explicit is clear
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // 🔹 SECTION TITLE
  // ==========================================================

  Widget _sectionTitle(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600, color: Colors.black87),
        ),
        const Icon(Icons.arrow_forward_ios_rounded,
            size: 14, color: AppColors.primary)
      ],
    );
  }

  // ==========================================================
  // 🔹 RECENT SCANNED CARD
  // ==========================================================

  Widget _recentScanCard() {
    if (recentScanned.isEmpty) {
      return _emptyCard(t("No recent scans"));
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          _sectionTitle(t("Recent Scans")),
          SizedBox(height: 5,),
          ...recentScanned.map((item) {
            return Column(
              children: [
                const Divider(color: AppColors.borderColor),
                _scanItem(item),

              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _scanItem(Map item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              item["product_image"] ?? "",
              height: 60,
              width: 60,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
              const Icon(Icons.image_not_supported),
            ),
          ),
          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["product_name"] ?? "",
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                ),
                const SizedBox(height: 2),

                Text(
                  "${item["lot_number"]} • ${item["quantity"]}${item["unit"]}",
                  style: const TextStyle(
                      color: AppColors.textSecondary),
                ),
                const SizedBox(height: 4),

                Row(
                  children: [
                    const Icon(Icons.calendar_month, size: 16),
                    const SizedBox(width: 4),
                    Text(item["scanned_date"] ?? ""),
                    const SizedBox(width: 15),
                    const Icon(Icons.access_time, size: 16),
                    const SizedBox(width: 4),
                    Text(item["scanned_time"] ?? ""),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }


  // ==========================================================
  // 🔹 RECENT REVIEW CARD
  // ==========================================================

  Widget _recentReviewCard() {
    if (recentReviews.isEmpty) {
      return _emptyCard(t("No recent reviews"));
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        children: [
          _sectionTitle(t("Recent Reviews")),
           SizedBox(height: 5,),
          ...recentReviews.map((item) {
            return Column(
              children: [
                const Divider(color: AppColors.borderColor),
                _reviewItem(item),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _reviewItem(Map item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item["product_name"] ?? "",
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 15),
          ),
          const SizedBox(height: 6),

          Row(
            children: List.generate(
              item["rating"] ?? 0,
                  (index) => const Icon(Icons.star,
                  color: Colors.orange, size: 18),
            ),
          ),
          const SizedBox(height: 6),

          Text(
            item["review"] ?? "No review provided",
            style: const TextStyle(
                color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),

          Row(
            children: [
              const Icon(Icons.calendar_month, size: 16),
              const SizedBox(width: 6),
              Text(item["review_date"] ?? ""),
              const SizedBox(width: 15),
              const Icon(Icons.access_time, size: 16),
              const SizedBox(width: 6),
              Text(item["review_time"] ?? ""),
            ],
          )
        ],
      ),
    );
  }
  Widget _emptyCard(String message) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black12),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

}

class CustomBottomNav extends StatelessWidget {
  const CustomBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90, // little extra height for floating effect
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [

          /// 🔹 Bottom Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xFFFFF9F0),
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(25)),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _NavItem(
                  Icons.home_outlined,
                  t("Home"),
                  true,
                  onTap: () {
                    // Already on Home
                  },
                ),
                _NavItem(
                  Icons.history,
                  t("History"),
                  false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanHistoryScreen(),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 56),
                _NavItem(
                  Icons.star_border,
                  t("Reviews"),
                  false,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReviewScreen(),
                      ),
                    );
                  },
                ),
                _ProfileNavItem(false),
              ],
            ),

      ),
          ),

          /// 🔹 Floating QR Button
          Positioned(
            top: -6.5, // 🔥 adjust this to control how much it floats
            child: _QrButton(),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _NavItem(
      this.icon,
      this.label,
      this.active, {
        this.onTap,
      });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 22,
            color: active
                ? AppColors.secondary
                : Colors.black54,
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active
                  ? AppColors.secondary
                  : Colors.black54,
            ),
          )
        ],
      ),
    );
  }
}

class _QrButton extends StatefulWidget {
  const _QrButton();

  @override
  State<_QrButton> createState() => _QrButtonState();
}
class _QrButtonState extends State<_QrButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true); // 🔥 continuous pop in/out

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const QrScannerScreen(),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              height: 56,
              width: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.mainGreenGradient,
                border: Border.all(color: Colors.white, width: 4),
              ),
              child: const Icon(
                Icons.qr_code_scanner,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t("Scan"),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }


}

class _ProfileNavItem extends StatelessWidget {
  final bool active;

  const _ProfileNavItem(this.active);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: userSession.isLoggedIn,
      builder: (context, _, __) {
        print("isLoggedIn: ${userSession.isLoggedIn.value}");
        print("firstName: ${userSession.firstName}");
        print("avatar: ${userSession.avatar}");
        final avatar = userSession.avatar;
        final fullName = userSession.firstName;

        final name = (fullName != null && fullName.trim().isNotEmpty)
            ? fullName.trim().split(" ").first
            : null;

        final initials = AvatarHelper.getInitials(name);
        final avatarColor = AvatarHelper.getTextColor(name);
        final avatarBgColor = AvatarHelper.getBackgroundColor(name);

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ConsumerDashboardScreen(),
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: avatarBgColor,
                backgroundImage:
                (avatar != null && avatar.isNotEmpty)
                    ? NetworkImage(avatar)
                    : null,
                child: (avatar == null || avatar.isEmpty)
                    ? Text(
                  initials,
                  style: TextStyle(
                    color: avatarColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                )
                    : null,
              ),
              const SizedBox(height: 5),
              Text(
                (name != null && name.isNotEmpty)
                    ? name
                    : t("Profile"),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active
                      ? AppColors.secondary
                      : Colors.black54,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}
