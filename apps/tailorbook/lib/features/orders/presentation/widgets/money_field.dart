import 'package:flutter/services.dart';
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
    super.key,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final String? errorText;
  final String? helperText;
  final bool autofocus;
  final TextInputAction? textInputAction;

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
    return TextField(
      controller: _controller,
      autofocus: widget.autofocus,
      textInputAction: widget.textInputAction,
      keyboardType: TextInputType.numberWithOptions(
        decimal: format.decimals > 0,
      ),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,]'))],
      onChanged: (text) => widget.onChanged(format.parse(text) ?? 0),
      decoration: InputDecoration(
        labelText: widget.label,
        prefixText: '${format.symbol} ',
        errorText: widget.errorText,
        helperText: widget.helperText,
      ),
    );
  }
}
