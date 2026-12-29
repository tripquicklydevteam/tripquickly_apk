import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripquickly/core/utils/validators.dart';

/// Four OTP boxes.
///
/// One invisible text field sits on top of them, so SMS autofill, paste and
/// backspace all behave as in a normal field.
class OtpInput extends StatefulWidget {
  const OtpInput({
    super.key,
    required this.controller,
    required this.hasError,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final bool hasError;
  final VoidCallback onSubmitted;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  static const _boxSize = Size(58, 62);
  static const _gap = 14.0;

  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const count = Validators.otpLength;
    return Center(
      child: SizedBox(
        width: _boxSize.width * count + _gap * (count - 1),
        height: _boxSize.height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.controller, _focus]),
                builder: (context, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [for (var i = 0; i < count; i++) _box(context, i)],
                ),
              ),
            ),
            Semantics(
              label: '$count-digit OTP',
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => widget.onSubmitted(),
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(count),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
                expands: true,
                maxLines: null,
                style: const TextStyle(color: Colors.transparent, fontSize: 1),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(BuildContext context, int index) {
    final colors = Theme.of(context).colorScheme;
    final text = widget.controller.text;
    final isNext =
        _focus.hasFocus &&
        index == text.length.clamp(0, Validators.otpLength - 1);
    final color = widget.hasError
        ? colors.error
        : isNext
        ? colors.primary
        : colors.outline;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: _boxSize.width,
      height: _boxSize.height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color, width: isNext ? 2 : 1),
        boxShadow: [
          if (isNext)
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.2),
              spreadRadius: 3,
            ),
        ],
      ),
      child: Text(
        index < text.length ? text[index] : '',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontSize: 26,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
