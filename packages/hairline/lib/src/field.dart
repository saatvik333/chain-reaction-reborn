import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'text.dart';
import 'tokens.dart';
import 'type.dart';

/// Single-line text field in the Hairline language: Rubik, hairline underline,
/// no card, no shadow. The second line is reserved so an error does not
/// change the field's height.
///
/// [inline] drops the label and the reserved second line, for a field that
/// replaces a value inside an existing row.
class HairlineField extends StatelessWidget {
  const HairlineField({
    this.label,
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.onTapOutside,
    this.hint,
    this.message,
    this.state = HairlineUiState.idle,
    this.maxLength,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.inline = false,
    super.key,
  }) : assert(inline || label != null, 'A labeled field needs a label');

  final String? label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onEditingComplete;
  final TapRegionCallback? onTapOutside;
  final String? hint;
  final String? message;
  final HairlineUiState state;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.stableLayout);
    assert(HairlineRules.explicitStates);
    assert(HairlineRules.minimalLanguage);
    assert(HairlineRules.fullyFree);
    final paint = HairlineStatePaint.of(state);
    final p = context.hairline;
    // Empty means the field has no text yet; the user can still type.
    final enabled =
        state != HairlineUiState.loading && state != HairlineUiState.disabled;
    final second =
        message ??
        switch (state) {
          HairlineUiState.loading => 'Loading',
          HairlineUiState.empty => 'Empty',
          HairlineUiState.error => 'Check this field',
          _ => '',
        };
    final stroke = state == HairlineUiState.error
        ? p.accentText
        : state == HairlineUiState.selected || state == HairlineUiState.active
        ? p.accentStroke
        : enabled
        ? p.dim
        : p.line;
    final style = (inline ? HairlineType.label : HairlineType.control).copyWith(
      fontSize: context.hairlineSp(
        inline ? HairlineTokens.label : HairlineTokens.control,
      ),
      color: enabled ? p.fg : p.dim,
    );
    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      enabled: enabled,
      onChanged: enabled ? onChanged : null,
      onSubmitted: enabled ? onSubmitted : null,
      onEditingComplete: onEditingComplete,
      onTapOutside: onTapOutside,
      maxLength: maxLength,
      maxLines: 1,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      cursorColor: p.accentStroke,
      style: style,
      decoration: InputDecoration(
        isDense: true,
        isCollapsed: inline,
        hintText: hint,
        hintStyle: style.copyWith(color: p.dim),
        counterText: '',
        border: UnderlineInputBorder(
          borderSide: BorderSide(
            color: stroke,
            width: HairlineTokens.hairline,
          ),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: stroke,
            width: HairlineTokens.hairline,
          ),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: p.accentStroke,
            width: HairlineTokens.focusW,
          ),
        ),
        disabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: p.line,
            width: HairlineTokens.hairline,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(
          vertical: inline ? HairlineTokens.subGap : HairlineTokens.gap,
        ),
      ),
    );

    if (inline) {
      return HairlineState(
        state: enabled ? HairlineUiState.idle : HairlineUiState.disabled,
        child: Material(type: MaterialType.transparency, child: field),
      );
    }

    return HairlineState(
      state:
          state == HairlineUiState.loading || state == HairlineUiState.disabled
          ? HairlineUiState.disabled
          : HairlineUiState.idle,
      child: Material(
        type: MaterialType.transparency,
        child: HairlineSlot(
          state: state,
          minHeight:
              HairlineTokens.touch +
              HairlineTokens.sub * HairlineTokens.subLineHeight +
              HairlineTokens.subGap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: HairlineTokens.gap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HairlineRowText(label: label!),
                const SizedBox(height: HairlineTokens.gap),
                HairlineSlot(
                  minHeight: context.hairlineControlH < HairlineTokens.touch
                      ? HairlineTokens.touch
                      : context.hairlineControlH,
                  child: field,
                ),
                const SizedBox(height: HairlineTokens.subGap),
                HairlineSlot(
                  minHeight: HairlineTokens.sub * HairlineTokens.subLineHeight,
                  child: second.isEmpty
                      ? const SizedBox.shrink()
                      : Text(
                          second,
                          style: HairlineType.sub.copyWith(
                            fontSize: context.hairlineSp(HairlineTokens.sub),
                            color: paint.secondLineIsAlert
                                ? p.accentText
                                : p.dim,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
