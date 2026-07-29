import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  final String text;

  final VoidCallback? onPressed;

  final bool isLoading;

  final bool outlined;

  final IconData? icon;

  final Color? backgroundColor;

  final Color? foregroundColor;

  final double height;

  final double borderRadius;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.outlined = false,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.height = 52,
    this.borderRadius = 999,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        backgroundColor ?? (outlined ? Colors.transparent : Colors.white);

    final fg = foregroundColor ?? (outlined ? Colors.white : Colors.black);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: outlined
          ? OutlinedButton(
              onPressed: isLoading ? null : onPressed,
              style: OutlinedButton.styleFrom(
                foregroundColor: fg,
                side: const BorderSide(color: Color(0xff536471), width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
              child: _ButtonChild(
                text: text,
                icon: icon,
                isLoading: isLoading,
                color: fg,
              ),
            )
          : FilledButton(
              onPressed: isLoading ? null : onPressed,
              style: FilledButton.styleFrom(
                backgroundColor: bg,
                foregroundColor: fg,
                disabledBackgroundColor: Colors.white.withOpacity(.65),
                disabledForegroundColor: Colors.black54,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
              ),
              child: _ButtonChild(
                text: text,
                icon: icon,
                isLoading: isLoading,
                color: fg,
              ),
            ),
    );
  }
}

class _ButtonChild extends StatelessWidget {
  final String text;

  final bool isLoading;

  final IconData? icon;

  final Color color;

  const _ButtonChild({
    required this.text,
    required this.isLoading,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: .96, end: 1).animate(animation),
            child: child,
          ),
        );
      },
      child: isLoading
          ? SizedBox(
              key: const ValueKey("loading"),
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: color),
            )
          : Row(
              key: const ValueKey("text"),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .2,
                  ),
                ),
              ],
            ),
    );
  }
}
