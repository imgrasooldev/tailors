import 'package:flutter/services.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/shop/shop_context.dart';

/// Amount input in the shop's currency. Reports minor units (0 when empty).
class MoneyField extends StatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.helperText,
    this.autofocus = false,
    this.textInputAction,
    this.hintText,
    this.suffixText,
    this.large = false,
    this.onSubmitted,
    this.focusNode,
    super.key,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final String? errorText;
  final String? helperText;
  final bool autofocus;
  final TextInputAction? textInputAction;

  /// Shown while empty; defaults to "0".
  final String? hintText;

  /// e.g. "/ piece".
  final String? suffixText;

  /// A big, bold amount for the main number of a form (advance, payment).
  final bool large;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  State<MoneyField> createState() => _MoneyFieldState();
}

class _MoneyFieldState extends State<MoneyField> {
  TextEditingController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= TextEditingController(
      text: context.shopNow.moneyFormat.toInput(widget.value),
    );
  }

  @override
  void didUpdateWidget(MoneyField old) {
    super.didUpdateWidget(old);
    // Value changed from outside (e.g. "pay full balance"): show it.
    final format = context.shopNow.moneyFormat;
    if ((format.parse(_controller!.text) ?? 0) != widget.value) {
      _controller!.text = format.toInput(widget.value);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final format = context.shop.moneyFormat;
    final base = widget.large
        ? context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)
        : context.text.titleMedium?.copyWith(fontWeight: FontWeight.w600);
    final amountStyle = base?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      onSubmitted: widget.onSubmitted,
      style: amountStyle,
      keyboardType: TextInputType.numberWithOptions(
        decimal: format.decimals > 0,
      ),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
      onChanged: (text) => widget.onChanged(format.parse(text) ?? 0),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText ?? '0',
        hintStyle: amountStyle?.copyWith(
          color: context.colors.onSurfaceVariant.withValues(alpha: 0.45),
        ),
        // Always visible (prefixText only shows once the field has focus).
        prefixIcon: Padding(
          padding: const EdgeInsetsDirectional.only(start: 16, end: 10),
          child: Text(
            format.symbol,
            style:
                (widget.large
                        ? context.text.titleMedium
                        : context.text.bodyLarge)
                    ?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
          ),
        ),
        prefixIconConstraints: const BoxConstraints(),
        suffixText: widget.suffixText,
        errorText: widget.errorText,
        helperText: widget.helperText,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
    );
  }
}
