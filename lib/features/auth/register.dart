import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:freshapp/features/auth/otp_register.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/localization/t.dart';
import '../../core/theme/colors.dart';
import '../../utils/auth_user.dart';

class Country {
  final int id;
  final String code;
  final String name;

  Country({
    required this.id,
    required this.code,
    required this.name,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      id: json["id"],
      code: json["code"],
      name: json["name"],
    );
  }
}

class RegisterScreen extends StatefulWidget {
  final bool redirectToRating;
  final String? lotToken;   // 👈 ADD THIS

  const RegisterScreen({
    super.key,
    this.redirectToRating = false,
    this.lotToken,          // 👈 ADD THIS
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  List<Country> countries = [];
  bool isLoadingCountries = false;
  bool isRegistering = false;
  Country? selectedCountry;
  File? _selectedImage;
  String? _uploadedImageName;
  final ImagePicker _picker = ImagePicker();
  bool isUploading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool acceptedTerms = false;

  // Validation error messages
  String? firstNameError;
  String? lastNameError;
  bool emailRequiredError = false;     // only border/icon red
  String? emailFormatError;            // shows text below field
  String? passwordError;
  String? confirmPasswordError;
  String? nationalityError;
  String? addressError; // ✅ NEW
  bool agreeError = false;

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
  TextEditingController();
  final TextEditingController nationalityController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  final FocusNode _nationalityFocusNode = FocusNode();

  // Add FocusNodes for each field to clear errors when user starts typing
  final FocusNode _firstNameFocusNode = FocusNode();
  final FocusNode _lastNameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();

  Future<void> _openLegalPage(String apiEndpoint) async {
    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: apiEndpoint,
        requireAuth: false,
      );

      final String? url = response["url"];

      if (url != null && url.isNotEmpty) {
        final Uri uri = Uri.parse(url);

        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        _showErrorSnackBar("Invalid link from server");
      }
    } catch (e) {
      print("OPEN ERROR: $e");
      _showErrorSnackBar("Failed to load page");
    }
  }

  Future<void> fetchCountries() async {
    setState(() {
      isLoadingCountries = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: "GET",
        api: "country",
        requireAuth: false,
      );

      print("Country API response: $response");

      if (response["status"] == 1 || response["status"] == true) {
        List data = response["data"];

        setState(() {
          countries = data.map((e) => Country.fromJson(e)).toList();
        });

        print("Countries loaded: ${countries.length}");
      } else {
        print("API returned failure");
      }
    } catch (e) {
      print("Country fetch error: $e");
    }

    setState(() {
      isLoadingCountries = false;
    });
  }

  Future<void> _showImagePickerOptions() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(t("Take Photo")),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(t("Choose from Gallery")),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });

      await _uploadProfileImage();
    }
  }

  Future<void> _uploadProfileImage() async {
    if (_selectedImage == null) return;

    setState(() {
      isUploading = true;
    });

    try {
      final response = await AuthUser().callApi(
        method: "CUSTOM_POST",
        api: "upload/temp",
        data: {
          "file": _selectedImage!,
        },
        requireAuth: false,
      );

      print("Upload response: $response");

      if (response["status"] == true || response["status"] == 1) {
        if (response["data"] != null) {
          if (response["data"]["temp_name"] != null) {
            _uploadedImageName = response["data"]["temp_name"];
          } else if (response["data"]["filename"] != null) {
            _uploadedImageName = response["data"]["filename"];
          }

          print("Uploaded image name: $_uploadedImageName");
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(t("Profile uploaded successfully"))),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"] ?? t("Upload failed"))),
        );
      }
    } catch (e) {
      print("Upload error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${t("Upload error")}: $e")),
      );
    }

    setState(() {
      isUploading = false;
    });
  }

  // Clear validation errors when user focuses on a field
  void _clearFieldError(String field) {
    setState(() {
      switch (field) {
        case 'firstName':
          firstNameError = null;
          break;
        case 'lastName':
          lastNameError = null;
          break;
        case 'email':
          emailRequiredError = false;
          emailFormatError = null;
          break;
        case 'password':
          passwordError = null;
          break;
        case 'confirmPassword':
          confirmPasswordError = null;
          break;
        case 'nationality':
          nationalityError = null;
          break;
        case 'address':
          addressError = null;
          break;

      }
    });
  }

  // Validate all fields
  bool _validateFields() {
    setState(() {
      // Clear all previous errors
      firstNameError = null;
      lastNameError = null;
      emailRequiredError = false;   // ✅ instead of emailError
      emailFormatError = null;
      passwordError = null;
      confirmPasswordError = null;
      nationalityError = null;
      addressError = null;


      // Validate first name
      final nameRegex = RegExp(r'^[A-Za-z]+$');

      if (firstNameController.text.isEmpty) {
        firstNameError = "";
      } else if (!nameRegex.hasMatch(firstNameController.text.trim())) {
        firstNameError = t("Invalid first name");
      }

      // Validate last name
      if (lastNameController.text.isEmpty) {
        lastNameError = "";
      } else if (!nameRegex.hasMatch(lastNameController.text.trim())) {
        lastNameError = t("Invalid last name");
      }

      // Validate email
      if (emailController.text.isEmpty) {
        emailRequiredError = true;   // only red border
      } else if (!_isValidEmail(emailController.text)) {
        emailFormatError = t("Invalid email"); // show text
      }


      // Validate password
      if (passwordController.text.isEmpty) {
        passwordError = t("Password is required");
      } else if (passwordController.text.length < 6) {
        passwordError = t("Password must be at least 6 characters");
      }

      // Validate confirm password
      if (confirmPasswordController.text.isEmpty) {
        confirmPasswordError = t("Please confirm your password");
      } else if (passwordController.text != confirmPasswordController.text) {
        confirmPasswordError = t("Passwords do not match");
      }

      // Validate nationality
      if (selectedCountry == null) {
        nationalityError = ""; // just trigger red UI, no message
      }
// Validate address
//       if (addressController.text.isEmpty) {
//         addressError = "";
//       }

      // Validate Terms checkbox
      if (!acceptedTerms) {
        agreeError = true;
      } else {
        agreeError = false;
      }

    });

    // Return true if no errors
    return firstNameError == null &&
        lastNameError == null &&
        !emailRequiredError &&
        emailFormatError == null &&
        passwordError == null &&
        confirmPasswordError == null &&
        nationalityError == null &&
        !agreeError;
  }

  Future<void> _sendOtpAndNavigate() async {
    if (!_validateFields()) return;

    setState(() {
      isRegistering = true;
    });

    try {
      // ✅ Build SAFE request map (no nulls, all String)
      final Map<String, String> requestData = {
        "first_name": firstNameController.text.trim(),
        "last_name": lastNameController.text.trim(),
        "email": emailController.text.trim().toLowerCase(),
        "password": passwordController.text,
        "password_confirmation": confirmPasswordController.text,
        "nationality": selectedCountry!.code,
        "step": "1", // always send as String
        "agree": "1",
      };

      // ✅ Only add avatar if it exists
      if (_uploadedImageName != null && _uploadedImageName!.isNotEmpty) {
        requestData["avatar"] = _uploadedImageName!;
      }

      final response = await AuthUser().callApi(
        method: "POST",
        api: "register",
        data: requestData,
        requireAuth: false,
      );

      setState(() {
        isRegistering = false;
      });

      if (response["status"] == 1 || response["status"] == true) {
        _showSuccessSnackBar(
            response["message"] ?? t("OTP sent successfully"));

        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VerifyOtpregister(
              redirectToRating: widget.redirectToRating,
              lotToken: widget.lotToken,
              email: emailController.text.trim().toLowerCase(),
              firstName: firstNameController.text.trim(),
              lastName: lastNameController.text.trim(),
              password: passwordController.text,
              confirmPassword: confirmPasswordController.text,
              nationality: selectedCountry!.code,
              avatar: _uploadedImageName,
            ),
          ),
        );

        if (result == true) {
          Navigator.pop(context, true); // 👈 CLOSE REGISTER
        }
      } else {

        // 🔥 LOG COMPLETE RESPONSE
        print("❌ REGISTER FAILED RESPONSE: $response");

        // 🔥 LOG VALIDATION ERRORS IF EXISTS
        if (response["errors"] != null) {
          print("⚠️ VALIDATION ERRORS:");
          response["errors"].forEach((key, value) {
            print("$key : $value");
          });
        }

        _showErrorSnackBar(
            response["message"] ?? "Registration failed");
      }
    } catch (e) {
      setState(() {
        isRegistering = false;
      });
      _showErrorSnackBar(t("Something went wrong"));
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    fetchCountries();

    // Add listeners to clear errors when user types
    firstNameController.addListener(() => _clearFieldError('firstName'));
    lastNameController.addListener(() => _clearFieldError('lastName'));
    emailController.addListener(() => _clearFieldError('email'));
    passwordController.addListener(() => _clearFieldError('password'));
    confirmPasswordController.addListener(() => _clearFieldError('confirmPassword'));
  }

  @override
  void dispose() {
    _nationalityFocusNode.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    nationalityController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 12),

              /// Title
              Text(
                t("Register Now"),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                ),
              ),

              Text(
                t("Create an account & trace verified product"),
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 20),

              /// Avatar
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4), // border thickness
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.secondary, // 👈 primary border
                        width: 2.8,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 36,
                      backgroundColor: const Color(0xFFFFF9F0),
                      backgroundImage:
                      _selectedImage != null ? FileImage(_selectedImage!) : null,
                      child: _selectedImage == null
                          ? const Icon(
                        Icons.person,
                        size: 50,
                        color: Colors.grey,
                      )
                          : null,
                    ),
                  ),

                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showImagePickerOptions,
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

              /// ================= INPUT FIELDS =================

              /// First Name & Last Name Row

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModernField(
                    controller: firstNameController,
                    hint: t("First Name"),
                    icon: Icons.person_outline,
                    hasError: firstNameError != null,
                    onChanged: (v) => _clearFieldError('firstName'),
                  ),
                  if (firstNameError != null && firstNameError!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        firstNameError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModernField(
                    controller: lastNameController,
                    hint: t("Last Name"),
                    icon: Icons.person_outline,
                    hasError: lastNameError != null,
                    onChanged: (v) => _clearFieldError('lastName'),
                  ),
                  if (lastNameError != null && lastNameError!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        lastNameError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModernField(
                    controller: emailController,
                    hint: t("Email"),
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    hasError: emailRequiredError || emailFormatError != null,
                    onChanged: (v) => _clearFieldError('email'),
                  ),

                  // 👇 Show text ONLY for format/backend error
                  if (emailFormatError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        emailFormatError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 15),

              _buildModernField(
                controller: passwordController,
                hint: t("Password"),
                icon: Icons.lock_outline,
                obscure: obscurePassword,
                hasError: passwordError != null,
                suffix: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                ),
              ),
              if (passwordError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    passwordError!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 15),

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildModernField(
                    controller: confirmPasswordController,
                    hint: t("Confirm Password"),
                    icon: Icons.lock_outline,
                    obscure: obscureConfirmPassword,
                    hasError: confirmPasswordError != null,
                    onChanged: (v) => _clearFieldError('confirmPassword'),
                    suffix: IconButton(
                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                        color: AppColors.primary,
                        size: 20,
                      ),
                      onPressed: () {
                        setState(() {
                          obscureConfirmPassword = !obscureConfirmPassword;
                        });
                      },
                    ),
                  ),

                  if (confirmPasswordError != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Text(
                        confirmPasswordError!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 15),

              /// Nationality
              _buildNationalityField(),

              const SizedBox(height: 10),

              /// Address
              // _buildModernField(
              //   controller: addressController,
              //   hint: t("Address"),
              //   icon: Icons.location_on_outlined,
              //   hasError: addressError != null,
              //   onChanged: (v) => _clearFieldError('address'),
              // ),

              const SizedBox(height: 0),

              /// Terms
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Transform.scale(
                    scale: 0.9,
                    child: Checkbox(
                      value: acceptedTerms,
                      activeColor: AppColors.primary,
                      checkColor: Colors.white,
                      side: BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (v) {
                        setState(() {
                          acceptedTerms = v ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.primary,
                        ),
                        children: [
                           TextSpan(text: t("I agree to the ")),
                          TextSpan(
                            text: t("Terms"),
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.w600,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                _openLegalPage("terms");
                              },
                          ),
                           TextSpan(text: t(" & ")),
                          TextSpan(
                            text: t("Privacy Policy"),
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.w600,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                _openLegalPage("privacy");
                              },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (agreeError)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(
                    t("You must accept Terms & Privacy Policy"),
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 20),

              /// Proceed Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: isRegistering ? null : _sendOtpAndNavigate,
                  child: Ink(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary,
                          AppColors.secondary
                        ],
                      ),
                      borderRadius:
                      BorderRadius.all(Radius.circular(40)),
                    ),
                    child: Center(
                      child: isRegistering
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : Text(
                        t("Verify OTP"),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              /// Login
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Text.rich(
                    TextSpan(
                      text: "${t("already_have_an_account")}? ",
                      style: TextStyle(color: Colors.black54),
                      children: [
                        TextSpan(
                          text: t("login"),
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
        /// ================= TOP CURVED BACKGROUND =================

      ),

    );
  }

  Widget _buildModernField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffix,
    bool hasError = false,
    TextInputType? keyboardType,
    Function(String)? onChanged,
  }) {
    final Color borderColor =
    hasError ? Colors.red : Colors.grey.shade300;

    final Color iconColor =
    hasError ? Colors.red : AppColors.primary;

    final Color hintColor =
    hasError ? Colors.red : AppColors.primary;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9F0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: hasError ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        cursorColor: AppColors.primary,
        cursorHeight: 20,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: hintColor,
            fontSize: 14,
          ),
          prefixIcon: Icon(
            icon,
            color: iconColor,
            size: 20,
          ),
          suffixIcon: suffix != null
              ? IconTheme(
            data: IconThemeData(
              color: iconColor,
              size: 20,
            ),
            child: suffix,
          )
              : null,
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildNationalityField() {
    final bool hasError = nationalityError != null;

    final Color borderColor =
    hasError ? Colors.red : Colors.grey.shade300;

    final Color iconColor =
    hasError ? Colors.red : AppColors.primary;

    final Color hintColor =
    hasError ? Colors.red : AppColors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFF9F0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor,
              width: hasError ? 1.5 : 1,
            ),
          ),
          child: Focus(
            canRequestFocus: false,
            child: PopupMenuButton<Country>(
              color: const Color(0xFFFFF9F0),
              onOpened: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              onSelected: (Country country) {
                setState(() {
                  selectedCountry = country;
                  nationalityError = null;
                });
              },
              enabled: !isLoadingCountries && countries.isNotEmpty,
              offset: const Offset(2, 52),
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              constraints: BoxConstraints(
                maxHeight: 140,
                minWidth: MediaQuery.of(context).size.width - 39,
                maxWidth: MediaQuery.of(context).size.width - 39,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 14),
                child: Row(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      color: iconColor, // 👈 dynamic color
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        selectedCountry?.name ??
                            (isLoadingCountries
                                ? t("Loading countries...")
                                : t("Nationality")),
                        style: TextStyle(
                          fontSize: 14,
                          color: selectedCountry == null
                              ? hintColor // 👈 red if error
                              : Colors.black87,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.primary, // ALWAYS primary
                      size: 22,
                    ),
                  ],
                ),
              ),
              itemBuilder: (BuildContext context) {
                if (countries.isEmpty) {
                  return [
                    PopupMenuItem(
                      enabled: false,
                      child: Text(t("No countries available")),
                    )
                  ];
                }
            
                return countries.map((Country country) {
                  return PopupMenuItem<Country>(
                    value: country,
                    child: Text(country.name),
                  );
                }).toList();
              },
            ),
          ),
        ),

      ],
    );
  }

}