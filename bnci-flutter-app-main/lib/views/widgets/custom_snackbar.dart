import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:bnci/utils/constants/color_constants.dart';
import 'package:bnci/utils/constants/text_styles.dart';
import 'package:bnci/utils/extensions/string_extensions.dart';

class CustomToast {
  static show(
    BuildContext context, {
    required String title,
    bool isError = false,
  }) {
    FToast fToast = FToast();
    fToast.init(context);

    Widget toast = Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35.0),
        color: isError ? Colors.grey.shade300 : AppColors.primary,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isError)
            Icon(
              Icons.check,
              color: AppColors.lightText,
              size: 18,
            ),
          SizedBox(width: 12.0),
          Flexible(
            child: Text(
              title.capitalize(),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: isError ? AppColors.darkText : AppColors.lightText,
              ),
            ),
          ),
        ],
      ),
    );

    fToast.showToast(
      child: toast,
      gravity: ToastGravity.BOTTOM,
      toastDuration: Duration(seconds: 2),
    );
  }

  /// Top-right toast with slide + fade enter/exit animation.
  static void showTopRight(
    BuildContext context, {
    required String title,
    bool isError = true,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (overlayContext) => _TopRightToast(
        title: title,
        isError: isError,
        duration: duration,
        onDismissed: () {
          if (entry.mounted) {
            entry.remove();
          }
        },
      ),
    );

    overlay.insert(entry);
  }
}

class _TopRightToast extends StatefulWidget {
  const _TopRightToast({
    required this.title,
    required this.isError,
    required this.duration,
    required this.onDismissed,
  });

  final String title;
  final bool isError;
  final Duration duration;
  final VoidCallback onDismissed;

  @override
  State<_TopRightToast> createState() => _TopRightToastState();
}

class _TopRightToastState extends State<_TopRightToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
      reverseDuration: const Duration(milliseconds: 260),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0.35, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _controller.forward();
    Future<void>.delayed(widget.duration, () async {
      if (!mounted) return;
      await _controller.reverse();
      widget.onDismissed();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Positioned(
      top: topPadding + 12,
      right: 12,
      left: 56,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _fade,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: widget.isError
                    ? const Color(0xFFFFF1F0)
                    : AppColors.primary,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: widget.isError
                      ? const Color(0xFFFFCCC7)
                      : AppColors.primary.withValues(alpha: 0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    widget.isError ? Icons.block_rounded : Icons.check_circle,
                    size: 20,
                    color: widget.isError
                        ? const Color(0xFFCF1322)
                        : AppColors.lightText,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: widget.isError
                            ? const Color(0xFF820014)
                            : AppColors.lightText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomLoadingIndicator extends StatelessWidget {
  const CustomLoadingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }
}

class CustomErrorTextWidget extends StatelessWidget {
  const CustomErrorTextWidget({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BodyTextColors(
        title: title,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: Colors.red,
      ),
    );
  }
}

class NoDataText extends StatelessWidget {
  const NoDataText({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HeaderTextBlack(
        title: title,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
