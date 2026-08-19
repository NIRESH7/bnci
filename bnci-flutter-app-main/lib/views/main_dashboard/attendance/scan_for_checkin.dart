import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:bnci/controller/auth_controller.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/enums.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/handlers/api_exception.dart';
import 'package:bnci/views/widgets/action_bar.dart';
import 'package:bnci/views/widgets/custom_buttons.dart';
import 'package:bnci/views/widgets/custom_safearea.dart';
import 'package:bnci/views/widgets/custom_snackbar.dart';

class ScanForCheckIn extends StatefulWidget {
  const ScanForCheckIn({super.key});

  @override
  State<ScanForCheckIn> createState() => _ScanForCheckInState();
}

class _ScanForCheckInState extends State<ScanForCheckIn>
    with SingleTickerProviderStateMixin {
  late AuthController authController;
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
    formats: [BarcodeFormat.qrCode],
  );

  late AnimationController _animationController;
  late Animation<double> _animation;

  final ValueNotifier<bool> showScanningLine = ValueNotifier(false);

  bool isScanned = false;

  @override
  void initState() {
    super.initState();
    authController = context.read<AuthController>();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(
        reverse: true,
      );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );

    requestPermissions();
  }

  @override
  void dispose() {
    controller.dispose();
    _animationController.dispose();
    showScanningLine.dispose();
    super.dispose();
  }

  Future<void> requestPermissions() async {
    final status = await Permission.camera.request();

    if (status.isGranted) {
      showScanningLine.value = true;
    } else {
      showScanningLine.value = false;
    }
  }

  Future<void> checkIn({required String captureData}) async {
    final response = await authController.checkIn(
      encKey: captureData,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      if (!mounted) return;
      CustomToast.show(context, title: response.data ?? "CheckIn Successfully");
      Navigator.of(context).pop();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final scanBoxSize = screenWidth * 0.6;
    authController = context.watch<AuthController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: ActionBar(title: 'Scan for Checkin'),
        body: ValueListenableBuilder<bool>(
          valueListenable: showScanningLine,
          builder: (context, isShowScanningLine, _) {
            if (!isShowScanningLine) {
              return Center(
                child: BodyTextHint(
                  title: 'Camera permission is required to scan...',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  textAlign: TextAlign.center,
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.all(15),
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.lightGery,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: MobileScanner(
                      controller: controller,
                      fit: BoxFit.cover,
                      onDetect: (barcodeCapture) async {
                        if (isScanned) return;

                        final List<Barcode> barcodes = barcodeCapture.barcodes;

                        for (final barcode in barcodes) {
                          final String? value = barcode.rawValue;

                          if (value != null && value.isNotEmpty) {
                            isScanned = true;

                            debugPrint(" QR RESULT: $value");

                            await Future.delayed(const Duration(seconds: 1));

                            controller.stop();
                            _animationController.stop();

                            checkIn(captureData: value);

                            break;
                          }
                        }
                      },
                    ),
                  ),
                  Center(
                    child: SizedBox(
                      width: scanBoxSize,
                      height: scanBoxSize,
                      child: Stack(
                        children: [
                          // Scan box corners
                          Positioned(
                            top: 0,
                            left: 0,
                            child: CornerWidget(),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: CornerWidget(
                              isLeft: false,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            child: CornerWidget(
                              isTop: false,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CornerWidget(
                              isTop: false,
                              isLeft: false,
                            ),
                          ),

                          // Scanning line animation
                          AnimatedBuilder(
                            animation: _animation,
                            builder: (context, child) {
                              return Positioned(
                                top: _animation.value * (scanBoxSize - 2),
                                left: 0,
                                right: 0,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      height: 2,
                                      decoration: BoxDecoration(
                                        color: AppColors.scaffoldBackground,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    Container(
                                      height: 93,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            AppColors.primary,
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (authController.response.status == Status.LOADING)
              ButtonProgressBar()
            else
              CustomFullButton(
                title: 'Check In',
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }
}

class CornerWidget extends StatelessWidget {
  final bool isTop;
  final bool isLeft;
  final double cornerLength;
  final double thickness;
  final Color color;
  final double radius;

  const CornerWidget({
    super.key,
    this.isTop = true,
    this.isLeft = true,
    this.cornerLength = 40,
    this.thickness = 4,
    this.color = Colors.white,
    this.radius = 30,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: cornerLength,
      height: cornerLength,
      child: Stack(
        children: [
          // Horizontal bar (top or bottom)
          Positioned(
            top: isTop ? 0 : null,
            bottom: isTop ? null : 0,
            left: 0,
            right: 0,
            child: Container(
              height: thickness,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.horizontal(
                  left: isLeft ? Radius.circular(radius) : Radius.zero,
                  right: !isLeft ? Radius.circular(radius) : Radius.zero,
                ),
              ),
            ),
          ),
          // Vertical bar (left or right)
          Positioned(
            left: isLeft ? 0 : null,
            right: isLeft ? null : 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: thickness,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.vertical(
                  top: isTop ? Radius.circular(radius) : Radius.zero,
                  bottom: !isTop ? Radius.circular(radius) : Radius.zero,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
