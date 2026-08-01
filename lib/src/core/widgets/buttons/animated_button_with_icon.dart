import 'package:car_note/src/core/utils/app_colors.dart';
import 'package:car_note/src/core/utils/app_dimens.dart';
import 'package:flutter/material.dart';

// ignore: must_be_immutable
class AnimatedButtonWithIcon extends StatefulWidget {
  final IconData icon;
  final String? text;
  bool btnEnabled;
  final void Function()? onPressed;

  AnimatedButtonWithIcon({
    super.key,
    required this.icon,
    this.text,
    this.btnEnabled = true,
    required this.onPressed,
  });

  @override
  State<AnimatedButtonWithIcon> createState() => _AnimatedButtonWithIconState();
}

class _AnimatedButtonWithIconState extends State<AnimatedButtonWithIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 150));
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 0.9).animate(_animationController),
      child: ElevatedButton(
        onPressed: widget.btnEnabled
            ? () {
                _animationController.forward();
                Future.delayed(const Duration(milliseconds: 200),
                    () => _animationController.reverse());
                widget.onPressed!();
              }
            : null,
        style: !widget.btnEnabled
            ? ButtonStyle(
                padding: WidgetStateProperty.all(EdgeInsets.zero),
                elevation: WidgetStateProperty.all(0),
                foregroundColor: WidgetStateProperty.all(
                    AppColors.getBtnDisabledForeground(context)),
                backgroundColor: WidgetStateProperty.all(
                    AppColors.getBtnDisabledBackground(context)),
                fixedSize: WidgetStateProperty.all(const Size(60, 60)),
              )
            : ButtonStyle(
                padding: WidgetStateProperty.all(EdgeInsets.zero),
                fixedSize: WidgetStateProperty.all(const Size(60, 60)),
              ),
        child: widget.text != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(widget.text!),
                  const SizedBox(width: AppDimens.sizedBox8),
                  Icon(widget.icon),
                ],
              )
            : Icon(widget.icon),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
