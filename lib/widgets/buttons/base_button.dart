import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:vehicle_inspection_final/widgets/buttons/button_loader.dart';
import 'package:vehicle_inspection_final/widgets/labels/label_body.dart';

enum ButtonTypes { button, iconButton, textButton, other }

class WDButton extends StatefulWidget {
  const WDButton({
    super.key,
    required this.onTap,
    required this.buttonType,
    this.icon,
    this.label,
    this.other,
    this.padding,
    this.color,
  });

  final Future<void> Function() onTap;
  final ButtonTypes buttonType;
  final Widget? icon;
  final String? label;
  final Widget? other;
  final EdgeInsets? padding;
  final Color? color;

  @override
  State<WDButton> createState() => _WDButtonState();
}

class _WDButtonState extends State<WDButton> {
  bool isLoading = false;

  Future<void> onClick() async {
    if (isLoading) return;

    isLoading = true;
    if (mounted) setState(() {});

    await widget.onTap();

    isLoading = false;
    if (mounted) setState(() {});
  }

  Widget getButton() {
    switch (widget.buttonType) {
      case ButtonTypes.button:
        return ElevatedButton(
          onPressed: isLoading ? null : onClick,
          style: ElevatedButton.styleFrom(
            backgroundColor: isLoading
                ? Theme.of(context).colorScheme.primary.withOpacity(0.6)
                : widget.color ?? Theme.of(context).colorScheme.primary,
            foregroundColor: Colors.white,
            elevation: isLoading ? 1 : 3,
            shadowColor: (widget.color ?? Theme.of(context).colorScheme.primary)
                .withOpacity(0.3),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null && !isLoading) ...[
                widget.icon!,
                const Gap(12),
              ],
              if (isLoading) ...[
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const Gap(12),
              ],
              Flexible(
                child: WDLabelBody(
                  label: widget.label ?? '',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        );

      case ButtonTypes.iconButton:
        if (isLoading) return const WDButtonLoader();
        return IconButton(
          onPressed: onClick,
          icon: widget.icon ?? const SizedBox(),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        );
      case ButtonTypes.textButton:
        if (isLoading) return const WDButtonLoader();
        return TextButton(
          onPressed: onClick,
          style: TextButton.styleFrom(
            foregroundColor:
                widget.color ?? Theme.of(context).colorScheme.primary,
          ),
          child: WDLabelBody(
            label: widget.label ?? '',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: widget.color ?? Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        );
      case ButtonTypes.other:
        return widget.other ?? const SizedBox();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return InkWell(
        onTap: onClick,
        child: Padding(
          padding: widget.padding ?? const EdgeInsets.all(8),
          child: getButton(),
        ),
      );
    }
    return Padding(
      padding: widget.padding ?? const EdgeInsets.all(8),
      child: getButton(),
    );
  }
}
