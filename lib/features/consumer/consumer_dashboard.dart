import 'dart:io';

import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:freshapp/features/consumer/change_password.dart';
import 'package:freshapp/features/home/scan_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/localization/t.dart';
import '../../core/localization/translation_service.dart';
import '../../core/session/session.dart';
import '../../core/widgets/app_text_field.dart';
import '../../main.dart';
import '../../utils/auth_user.dart';
import '../../utils/avatar_helper.dart';
import '../../utils/language_helper.dart';
import '../auth/register.dart';
import '../initial_screens/select_language.dart';

class ConsumerDashboardScreen extends StatefulWidget {
  const ConsumerDashboardScreen({super.key});

  @override
  State<ConsumerDashboardScreen> createState() =>
      _ConsumerDashboardScreenState();
}

class _ConsumerDashboardScreenState extends State<ConsumerDashboardScreen> {
  List<Country> countries = [];
  bool isLoadingCountries = false;
  Country? selectedCountry;

  final AuthUser _authUser = AuthUser();

  Map<String, dynamic>? profileData;
  bool isLoadingProfile = true;

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("auth_token");
    await prefs.remove("user_data"); // optional but recommended

    userSession.authToken = null;
    userSession.isLoggedIn.value = false;

    print("AFTER LOGOUT TOKEN: ${userSession.authToken}");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const ScanScreen()),
      (route) => false,
    );
  }

  Future<void> fetchCountries() async {
    setState(() {
      isLoadingCountries = true;
    });

    try {
      final response = await _authUser.callApi(
        method: "GET",
        api: "country",
        requireAuth: false,
      );

      if (response["status"] == 1 || response["status"] == true) {
        List data = response["data"];

        setState(() {
          countries = data.map((e) => Country.fromJson(e)).toList();
        });
      }
    } catch (e) {
      print("Country fetch error: $e");
    }

    setState(() {
      isLoadingCountries = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchProfile();
    fetchCountries(); // 👈 ADD THIS
  }

  Future<void> fetchProfile() async {
    final response = await _authUser.callApi(
      method: "GET",
      api: "profile",
      requireAuth: true,
    );

    if (response != null && response["status"] == 1) {
      setState(() {
        profileData = response["data"];
        isLoadingProfile = false;
      });
    } else {
      setState(() {
        isLoadingProfile = false;
      });
    }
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.secondary,
                            size: 22,
                          ),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Text(
                        t("Profile"),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),

                  /// Language Dropdown (Static for now)
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const SelectLanguage(),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: AppColors.borderColor),
                      ),
                      child: Row(
                        children: [
                          Text("🇬🇧", style: const TextStyle(fontSize: 14)), // UK flag
                          // OR use "🇺🇸" for US flag
                          const SizedBox(width: 6),
                          Text(
                            t("English"), // or t.english if using the t object
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      )
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    /// ================= PROFILE CARD =================
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0xFFFFF9F0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderColor),
                      ),
                      child: Column(
                        children: [
                          /// Top Info
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsetsGeometry.fromSTEB(
                                  12,
                                  12,
                                  0,
                                  0,
                                ),
                                child: CircleAvatar(
                                  radius: 36,
                                  backgroundColor: const Color(0xFFFFF9F0),
                                  backgroundImage: (profileData?["avatar"] != null &&
                                      profileData!["avatar"].toString().isNotEmpty)
                                      ? NetworkImage(profileData?["avatar"])
                                      : null,
                                  child: (profileData?["avatar"] == null ||
                                      profileData!["avatar"].toString().isEmpty)
                                      ? Builder(
                                    builder: (context) {
                                      final firstName = profileData?["first_name"] ?? "";

                                      final initials = AvatarHelper.getInitials(firstName);
                                      final textColor = AvatarHelper.getTextColor(firstName);
                                      final bgColor = AvatarHelper.getBackgroundColor(firstName);

                                      return CircleAvatar(
                                        radius: 36,
                                        backgroundColor: bgColor,
                                        child: Text(
                                          initials,
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 20,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 14),

                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsetsGeometry.fromSTEB(
                                    0,
                                    18,
                                    0,
                                    0,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        "${profileData?["first_name"] ?? ""} "
                                        "${profileData?["last_name"] ?? ""}",
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        profileData?["email"] ?? "",
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              /// Edit Button
                              Container(
                                width: 45,
                                height: 45,
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.only(
                                    topRight: Radius.circular(14),
                                    bottomLeft: Radius.circular(14),
                                  ),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  onPressed: () {
                                    _showEditProfileSheet(context);
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          /// Divider Box Section
                          Padding(
                            padding: const EdgeInsetsGeometry.fromSTEB(
                              12,
                              0,
                              12,
                              0,
                            ),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderColor,
                                ),
                              ),
                              child: Column(
                                children: [
                                  _profileRow(
                                    t("Nationality"),
                                    profileData?["country"] ?? "French",
                                  ),

                                  const Divider(color: AppColors.borderColor),

                                  _profileRow(
                                    t("Address"),
                                    profileData?["address"] ??
                                        "France, Rhone, Lyon",
                                  ),

                                  const Divider(color: AppColors.borderColor),

                                  _profileRow(
                                    t("Language"),
                                    LanguageHelper.getLanguageName(
                                      profileData?["lang"],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          /// Change Password Button
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChangePassword(
                                    email: profileData?["email"],
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsetsGeometry.fromSTEB(
                                12,
                                0,
                                12,
                                0,
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: AppColors.borderColor,
                                  ),
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  t("Change Password"),
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// ================= POLICY SECTION =================
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Color(0xFFFFF9F0),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderColor),
                      ),
                      child: Column(
                        children: [
                          _PolicyItem(icon: Icons.flag_outlined, title: t("Help")),
                          Divider(color: AppColors.borderColor),
                          _PolicyItem(
                            icon: Icons.privacy_tip_outlined,
                            title: t("Privacy Policy"),
                          ),
                          Divider(color: AppColors.borderColor),
                          _PolicyItem(
                            icon: Icons.description_outlined,
                            title: t("Terms & Details"),
                          ),
                        ],
                      ),
                    ),

                    Spacer(),

                    /// ================= LOGOUT BUTTON =================
                    GestureDetector(
                      onTap: _logout,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade100,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.logout, color: Colors.red, size: 20),
                            SizedBox(width: 8),
                            Text(
                              t("Log Out"),
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ================= Reusable Card =================
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildScanItem({required String product, required String date}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsGeometry.fromSTEB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  t("View"),
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildRatingItem({
    required String product,
    required int rating,
    required String review,
    required String date,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsetsGeometry.fromSTEB(14, 8, 14, 10),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  t("View"),
                  style: TextStyle(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: List.generate(
              rating,
              (index) => const Icon(Icons.star, size: 18, color: Colors.amber),
            ),
          ),
          Text(review),
          const SizedBox(height: 6),
          Text(date, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context) {
    final firstNameController = TextEditingController(
      text: profileData?["first_name"] ?? "",
    );

    final lastNameController = TextEditingController(
      text: profileData?["last_name"] ?? "",
    );

    final addressController = TextEditingController(
      text: profileData?["address"] ?? "",
    );

    String selectedLanguage = LanguageHelper.getLanguageName(
      profileData?["lang"],
    );

    File? selectedImage;

    final List<String> languages = [
      "English",
      "Français",
      "Español",
      "Deutsch",
      "العربية",
    ];

    /// Preselect country properly
    selectedCountry = null;
    if (countries.isNotEmpty && profileData?["country"] != null) {
      try {
        selectedCountry = countries.firstWhere(
          (c) => c.name == profileData?["country"],
        );
      } catch (_) {
        selectedCountry = null;
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, bottomSetState) {
            return FractionallySizedBox(
              heightFactor: 1,
              child: Container(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 30,
                  bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                decoration: const BoxDecoration(
                  color: AppColors
                      .backGroundColor, // Match register form background
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Drag Indicator
                    Center(
                      child: Container(
                        height: 4,
                        width: 40,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t("Edit Profile"),
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              t("Edit your profile details"),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),

                            const SizedBox(height: 25),

                            /// ================= PROFILE IMAGE =================
                            Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(
                                    4,
                                  ), // border thickness
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.secondary,
                                      width: 2.8,
                                    ),
                                  ),
                                  child: CircleAvatar(
                                    radius: 36,
                                    backgroundColor: const Color(0xFFFFF9F0),
                                    backgroundImage: selectedImage != null
                                        ? FileImage(selectedImage!)
                                        : (profileData?["avatar"] != null &&
                                              profileData!["avatar"]
                                                  .toString()
                                                  .isNotEmpty)
                                        ? NetworkImage(
                                            profileData?["avatar"] ?? "",
                                          )
                                        : null,
                                    child:
                                    selectedImage == null &&
                                        (profileData?["avatar"] == null ||
                                            profileData!["avatar"].toString().isEmpty)
                                        ? Builder(
                                      builder: (context) {
                                        final firstName = firstNameController.text.trim();

                                        final initials = AvatarHelper.getInitials(firstName);
                                        final textColor = AvatarHelper.getTextColor(firstName);
                                        final bgColor = AvatarHelper.getBackgroundColor(firstName);

                                        return CircleAvatar(
                                          radius: 36,
                                          backgroundColor: bgColor,
                                          child: Text(
                                            initials,
                                            style: TextStyle(
                                              color: textColor,
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                        : null,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: GestureDetector(
                                    onTap: () async {
                                      final picked = await ImagePicker()
                                          .pickImage(
                                            source: ImageSource.gallery,
                                          );

                                      if (picked != null) {
                                        bottomSetState(() {
                                          selectedImage = File(picked.path);
                                        });
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: AppColors.secondary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            /// First Name - Modern Field
                            Text(
                              t("First Name"),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 5),
                            _buildModernEditField(
                              controller: firstNameController,
                              hint: t("First Name"),
                              icon: Icons.person_outline,
                            ),

                            const SizedBox(height: 15),

                            /// Last Name - Modern Field
                            Text(
                              t("Last Name"),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _buildModernEditField(
                              controller: lastNameController,
                              hint: t("Last Name"),
                              icon: Icons.person_outline,
                            ),

                            const SizedBox(height: 15),

                            /// Address - Modern Field
                            Text(
                              t("Address"),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 5),
                            _buildModernEditField(
                              controller: addressController,
                              hint: t("Address"),
                              icon: Icons.location_on_outlined,
                            ),

                            const SizedBox(height: 15),

                            /// ================= NATIONALITY =================
                            Text(
                              t("Nationality"),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 5),

                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF9F0),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              child: PopupMenuButton<Country>(
                                onSelected: (Country country) {
                                  bottomSetState(() {
                                    selectedCountry = country;
                                  });
                                },
                                offset: const Offset(0, 60),
                                elevation: 8,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                color: const Color(0xFFFFF9F0),
                                constraints: BoxConstraints(
                                  maxHeight: 210,
                                  minWidth:
                                      MediaQuery.of(context).size.width - 40,
                                  maxWidth:
                                      MediaQuery.of(context).size.width - 40,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 14,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.flag_outlined,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          selectedCountry?.name ??
                                              (isLoadingCountries
                                                  ? t("Loading countries...")
                                                  : t("Select Nationality")),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: selectedCountry == null
                                                ? AppColors.primary
                                                : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: AppColors.primary,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                                itemBuilder: (context) {
                                  return countries.map((Country country) {
                                    return PopupMenuItem<Country>(
                                      value: country,
                                      child: Text(
                                        country.name,
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                    );
                                  }).toList();
                                },
                              ),
                            ),

                            const SizedBox(height: 15),

                            /// ================= LANGUAGE =================
                            Text(
                              t("Language"),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),

                            Wrap(
                              spacing: 10,
                              runSpacing: 0,
                              children: languages.map((lang) {
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Radio<String>(
                                      value: lang,
                                      groupValue: selectedLanguage,
                                      activeColor: AppColors.secondary,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      visualDensity: VisualDensity.compact,
                                      onChanged: (value) {
                                        bottomSetState(() {
                                          selectedLanguage = value!;
                                        });
                                      },
                                    ),
                                    Text(
                                      lang,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),

                            const SizedBox(height: 40),

                            /// ================= SAVE BUTTON =================
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: AppColors.primary,
                                        width: 1,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 13,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(40),
                                      ),
                                      backgroundColor: Colors.transparent,
                                    ),
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      t("Cancel"),
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: SizedBox(
                                    height: 48, // slightly taller looks better
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        padding:
                                            EdgeInsets.zero, // VERY IMPORTANT
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            40,
                                          ),
                                        ),
                                        elevation: 0,
                                        backgroundColor: Colors.transparent,
                                        shadowColor: Colors.transparent,
                                      ),
                                      onPressed: () async {
                                        FocusScope.of(context).unfocus();

                                        String? tempAvatarName;

                                        /// STEP 1: Upload image first
                                        if (selectedImage != null) {
                                          final uploadResponse = await _authUser
                                              .callApi(
                                                method: "CUSTOM_POST",
                                                api: "upload/temp",
                                                data: {"file": selectedImage},
                                                requireAuth: true,
                                              );

                                          if (uploadResponse != null &&
                                              uploadResponse["status"] == 1) {
                                            tempAvatarName =
                                                uploadResponse["data"]["temp_name"];
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  t("Image upload failed"),
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                        }

                                        /// STEP 2: Update profile
                                        Map<String, dynamic> body = {
                                          "first_name": firstNameController.text
                                              .trim(),
                                          "last_name": lastNameController.text
                                              .trim(),
                                          "address": addressController.text
                                              .trim(),
                                          "lang":
                                              LanguageHelper.getLanguageCode(
                                                selectedLanguage,
                                              ),
                                          "nationality": selectedCountry?.code,
                                        };

                                        if (tempAvatarName != null) {
                                          body["avatar"] =
                                              tempAvatarName; // ✅ string
                                        }

                                        final response = await _authUser
                                            .callApi(
                                              method: "POST", // normal post
                                              api: "profile",
                                              data: body,
                                              requireAuth: true,
                                            );

                                        if (!mounted) return;

                                        if (response != null && response["status"] == 1) {
                                          final langCode = LanguageHelper.getLanguageCode(selectedLanguage);

                                          // 🔥 IMPORTANT: update language system
                                          await TranslationService.setLanguage(langCode);
                                          MyApp.setLocale(context, Locale(langCode));

                                          Navigator.pop(context);
                                          fetchProfile();

                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(t("Profile updated successfully")),
                                            ),
                                          );
                                        } else {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                response?["message"] ??
                                                    t("Update failed"),
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      },
                                      child: Ink(
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              AppColors.primary,
                                              AppColors.secondary,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(40),
                                          ),
                                        ),
                                        child: Container(
                                          height: double
                                              .infinity, // FORCE FULL HEIGHT
                                          alignment: Alignment.center,
                                          child: Text(
                                            t("Save"),
                                            style: TextStyle(
                                              fontSize: 16, // slightly bigger
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );


  }

  /// Helper method for modern styled text fields in edit profile
  Widget _buildModernEditField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        cursorColor: AppColors.primary,
        cursorHeight: 20,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.primary, fontSize: 14),
          prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

Widget _profileRow(String title, String value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.right,
          style: const TextStyle(color: Colors.black54),
        ),
      ),
    ],
  );
}

class _PolicyItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const _PolicyItem({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsGeometry.fromSTEB(0, 0, 0, 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.black87),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
