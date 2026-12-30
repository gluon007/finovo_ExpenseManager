import 'package:material_ui/material_ui.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Standard labeled input field matching the 42px `Input Field` Figma component.
class FinovoInputField extends StatelessWidget {
  const FinovoInputField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
    this.onSubmitted,
    this.errorText,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final hasError = errorText != null && errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: FinovoTypography.labelM.copyWith(
              color: colors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: FinovoSpacing.xxs + 2),
        ],
        SizedBox(
          height: FinovoSizes.inputHeight,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            onTap: onTap,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: FinovoTypography.bodyS.copyWith(color: colors.textPrimary),
            cursorColor: colors.primaryGreen,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: FinovoTypography.bodyS.copyWith(color: colors.muted),
              filled: true,
              fillColor: colors.elevated,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: FinovoSpacing.md,
                vertical: 11,
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, size: 18, color: colors.textSecondary)
                  : null,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, size: 18, color: colors.textSecondary)
                  : null,
              enabledBorder: OutlineInputBorder(
                borderRadius: FinovoRadii.mdAll,
                borderSide: BorderSide(
                  color: hasError ? colors.red : colors.border,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: FinovoRadii.mdAll,
                borderSide: BorderSide(
                  color: hasError ? colors.red : colors.primaryGreen,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: FinovoSpacing.xxs),
          Text(
            errorText!,
            style: FinovoTypography.labelS.copyWith(color: colors.red),
          ),
        ],
      ],
    );
  }
}

/// Floating pill quick-add bar (`e.g., 150 groceries` + circular send button)
/// shown above the bottom navigation bar on the Finovo Dashboard.
class FinovoQuickAddBar extends StatefulWidget {
  const FinovoQuickAddBar({
    super.key,
    required this.onSubmit,
    this.hint = 'e.g., 150 groceries',
  });

  final ValueChanged<String> onSubmit;
  final String hint;

  @override
  State<FinovoQuickAddBar> createState() => _FinovoQuickAddBarState();
}

class _FinovoQuickAddBarState extends State<FinovoQuickAddBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleSubmit() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSubmit(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.finovoColors;
    final sendBg = colors.textPrimary;
    final sendFg = colors.isDark ? FinovoColors.dark.background : Colors.white;

    return Container(
      height: FinovoSizes.quickAddHeight,
      padding: const EdgeInsets.only(left: FinovoSpacing.lg, right: FinovoSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: FinovoRadii.pillAll,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _handleSubmit(),
              style: FinovoTypography.bodyS.copyWith(color: colors.textPrimary),
              cursorColor: colors.primaryGreen,
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: FinovoTypography.bodyS.copyWith(color: colors.muted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: FinovoSpacing.xs),
          Material(
            color: sendBg,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _handleSubmit,
              customBorder: const CircleBorder(),
              child: SizedBox.square(
                dimension: 44,
                child: Icon(Icons.send_rounded, size: 19, color: sendFg),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
