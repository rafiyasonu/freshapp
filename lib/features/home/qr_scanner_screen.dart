import 'package:flutter/material.dart';
import 'package:freshapp/core/theme/colors.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/localization/t.dart';
import '../../utils/auth_user.dart';
import '../product/product_detail_screen.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen>
    with WidgetsBindingObserver {
  late final MobileScannerController _scannerController;

  bool _isFlashOn = false;
  bool _isProcessing = false; // prevent multiple navigations
  bool _hasPermission = false;
  bool _isPermissionSheetOpen = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _scannerController = MobileScannerController(
      facing: CameraFacing.back,
      torchEnabled: false,
      detectionSpeed: DetectionSpeed.noDuplicates,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkCameraPermission();
    });
  }

  Future<void> _checkCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      setState(() {
        _hasPermission = true;
      });
      return;
    }

    final result = await Permission.camera.request();

    if (result.isGranted) {
      setState(() {
        _hasPermission = true;
      });
    } else {
      _hasPermission = false;
      _showPermissionSheet();
    }
  }

  void _showPermissionSheet() {
    _isPermissionSheetOpen = true;
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const Icon(
                Icons.camera_alt_outlined,
                color: Colors.red,
                size: 48,
              ),

              const SizedBox(height: 16),

              Text(
                t("Permission is required to scan QR"),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 50,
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
                    onPressed: () async {
                      await openAppSettings();
                    },
                    child: Text(
                      t("Open Settings"),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.buttonText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).whenComplete(() {
      _isPermissionSheetOpen = false;
    });
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scannerController.dispose();
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _handleAppResumed();
    }
  }
  Future<void> _handleAppResumed() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      if (!_hasPermission) {
        setState(() {
          _hasPermission = true;
        });
      }

      if (_isPermissionSheetOpen) {
        Navigator.of(context).pop();
      }

      if (!_scannerController.value.isRunning) {
        await _scannerController.start();
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // 🔝 Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),

                  Text(
                    t("Scan QR"),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),

                  IconButton(
                    icon: Icon(
                      _isFlashOn ? Icons.flash_on : Icons.flash_off,
                      color: _isFlashOn ? AppColors.primary : Colors.white,
                    ),
                    onPressed: () async {
                      await _scannerController.toggleTorch();
                      setState(() {
                        _isFlashOn = !_isFlashOn;
                      });
                    },
                  ),


                ],
              ),
            ),

            const Spacer(),

            // 📷 Scanner Frame
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 260,
                  height: 260,
                  child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
      child: _buildScanner(),
    ),

    ),

                // 🟦 Border overlay
                Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Text(
              t("Align the QR code within the frame"),
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: 220,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Colors.white.withOpacity(0.08), // subtle glass effect
                ),
                onPressed: () => _showManualCodeSheet(context),
                child: Text(
                  t("Enter code manually"),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const Spacer(),
          ],
        ),
      ),
    );
  }

  void _showManualCodeSheet(BuildContext context) {
    final controller = TextEditingController();
    String? errorText;
    bool isChecking = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return FractionallySizedBox(
              heightFactor: 1,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    /// Drag Indicator
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 24),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    Text(
                      t("Enter Product Code"),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 24),

                    TextField(
                      controller: controller,
                      cursorColor: AppColors.primary,
                      onChanged: (_) {
                        if (errorText != null) {
                          setSheetState(() {
                            errorText = null;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        hintText: t("e.g. LOT-2024-001"),
                        errorText: errorText,
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const Spacer(),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        onPressed: isChecking
                            ? null
                            : () async {
                          final code = controller.text.trim();

                          if (code.isEmpty) {
                            setSheetState(() {
                              errorText = t("Please enter lot number");
                            });
                            return;
                          }

                          setSheetState(() {
                            isChecking = true;
                            errorText = null;
                          });

                          final response =
                          await AuthUser().callApi(
                            method: "GET",
                            api: "details",
                            requireAuth: false,
                            data: {"token": code},
                          );

                          if (response != null &&
                              response["status"] == 1) {
                            Navigator.pop(context); // close sheet

                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ProductDetailScreen(
                                      token: code,
                                    ),
                              ),
                            );
                            if (mounted && _hasPermission) {
                              if (!_scannerController.value.isRunning) {
                                await _scannerController.start();
                              }
                            }
                          } else {
                            setSheetState(() {
                              errorText =
                              t("Invalid lot number. Please try again.");
                              isChecking = false;
                            });
                          }
                        },
                        child: isChecking
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : Text(
                          t("Submit"),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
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


  Widget _buildScanner() {
    if (!_hasPermission) {
      return const SizedBox(); // Don't build scanner
    }
    return MobileScanner(
      controller: _scannerController,
      onDetect: (capture) async {
        if (_isProcessing) return;

        if (capture.barcodes.isEmpty) return;

        final barcode = capture.barcodes.first;
        final rawValue = barcode.rawValue;

        if (rawValue == null || rawValue.isEmpty) return;

        try {
          _isProcessing = true;
          await Future.delayed(const Duration(milliseconds: 800));
          final uri = Uri.parse(rawValue);
          final token =
          uri.pathSegments.isNotEmpty ? uri.pathSegments.last : rawValue;

          await _scannerController.stop();

          if (!mounted) return;

          // 🔍 Validate QR with API
          final response = await AuthUser().callApi(
            method: "GET",
            api: "details",
            requireAuth: false,
            data: {"token": token},
          );

          if (response != null && response["status"] == 1) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(token: token),
              ),
            );

// Restart scanner safely after coming back
            if (mounted && _hasPermission) {
              await _scannerController.start();
            }
          } else {
            _showInvalidQrSheet();
          }

        } catch (e) {
          debugPrint("QR Error: $e");
          _showInvalidQrSheet();
        } finally {
          _isProcessing = false;
        }
      },

    );
  }


  void _showInvalidQrSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),

              const SizedBox(height: 16),

              Text(
                t("Unknown QR"),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                t("This QR code is not recognized."),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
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
                  onPressed: () async {
                    Navigator.pop(context);

                    // 🔥 Restart scanner safely
                    if (mounted && _hasPermission) {
                      if (!_scannerController.value.isRunning) {
                        await _scannerController.start();
                      }
                    }
                  },
                  child: Text(
                    t("Try Again"),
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
              )
            ],
          ),
        );
      },
    );
  }

}
