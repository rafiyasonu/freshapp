import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:freshapp/features/auth/login.dart';
import 'package:freshapp/features/home/qr_scanner_screen.dart';
import '../../core/localization/t.dart';
import '../../core/localization/translation_service.dart';
import '../../core/theme/colors.dart';
import '../initial_screens/select_language.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}
class _ScanScreenState extends State<ScanScreen> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backGroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: [

            /// 🔹 TOP BAR
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  /// Logo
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

            const SizedBox(height: 30),

            /// 🔹 TITLE
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                t("Trace your Product Instantly"),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// 🔹 QR SCAN CARD
            Container(
              margin:
              const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: AppColors.lightGreenBox,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
              ),
              child: Column(
                children: [

                  /// 🔹 Gradient Scan Box
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const QrScannerScreen(),
                        ),
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient:
                        AppColors.mainGreenGradient,
                        borderRadius:
                        BorderRadius.all(
                            Radius.circular(25)),
                      ),
                      child: Column(
                        children: [

                          const SizedBox(height: 25),

                          const Image(
                            image: AssetImage(
                                'assets/images/qr.png'),
                            height: 200,
                          ),

                          const SizedBox(height: 10),

                          Padding(
                            padding: const EdgeInsetsGeometry.fromSTEB(10, 0, 10, 0),
                            child: Center(
                              child: Text(
                                t("Tap to Scan Product QR"),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color:
                                  AppColors.textOnPrimary,
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),

                  /// 🔹 Features Section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        16, 18, 16, 10),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t(
                            "Know where your food comes from",
                            ),
                            style:
                            const TextStyle(
                              fontSize: 15,
                              color: AppColors
                                  .textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                        16, 0, 16, 20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            t(
                           "Verified farmers & Producers",
                            ),
                            style:
                            const TextStyle(
                              fontSize: 15,
                              color: AppColors
                                  .textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),

            /// 🔹 TEST CRASH BUTTON
            ElevatedButton(
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                AppColors.error,
                foregroundColor:
                AppColors.buttonText,
              ),
              onPressed: () {
                FirebaseCrashlytics
                    .instance
                    .crash();
              },
              child: Text(
                t(
                  "Test Crash",
                ),
              ),
            ),

            const Spacer(),

            /// 🔹 LOGIN BUTTON
            Padding(
              padding:
              const EdgeInsets.fromLTRB(
                  20, 0, 20, 20),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: DecoratedBox(
                  decoration:
                  const BoxDecoration(
                    gradient:
                    AppColors.mainGreenGradient,
                    borderRadius:
                    BorderRadius.all(
                        Radius.circular(40)),
                  ),
                  child: ElevatedButton(
                    style:
                    ElevatedButton
                        .styleFrom(
                      backgroundColor:
                      Colors
                          .transparent,
                      shadowColor:
                      Colors
                          .transparent,
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(
                            40),
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const LoginScreen(),
                        ),
                      );
                    },
                    child: Text(
                      t("Login or Register"),
                      style:
                      const TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.w600,
                        color:
                        AppColors
                            .buttonText,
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
}