import 'package:flutter/material.dart';

import 'rules.dart';
import 'scope.dart';
import 'state_widgets.dart';
import 'text.dart';
import 'tokens.dart';
import 'type.dart';

/// Single-line text field in the Hairline language: Rubik, hairline underline,
/// no card, no shadow. The second line is reserved so an error does not
/// change the field's height.
class HairlineField extends StatelessWidget {
  const HairlineField({
    required this.label,
    this.controller,
    this.onChanged,
    this.hint,
    this.message,
    this.state = HairlineUiState.idle,
    this.maxLength,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final String? hint;
  final String? message;
  final HairlineUiState state;
  final int? maxLength;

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
    final second = message ??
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
    return HairlineState(
      state: state == HairlineUiState.loading ||
              state == HairlineUiState.disabled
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
          padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad / 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HairlineRowText(label: label),
              const SizedBox(height: HairlineTokens.labelControlGap / 2),
              HairlineSlot(
                minHeight: context.hairlineControlH < HairlineTokens.touch
                    ? HairlineTokens.touch
                    : context.hairlineControlH,
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  onChanged: enabled ? onChanged : null,
                  maxLength: maxLength,
                  maxLines: 1,
                  cursorColor: p.accentStroke,
                  style: HairlineType.control.copyWith(
                    fontSize: context.hairlineSp(HairlineTokens.control),
                    color: enabled ? p.fg : p.dim,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: hint,
                    hintStyle: HairlineType.control.copyWith(
                      fontSize: context.hairlineSp(HairlineTokens.control),
                      color: p.dim,
                    ),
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
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: HairlineTokens.pad / 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: HairlineTokens.subGap),
              HairlineSlot(
                minHeight:
                    HairlineTokens.sub * HairlineTokens.subLineHeight,
                child: second.isEmpty
                    ? const SizedBox.shrink()
                    : Text(
                        second,
                        style: HairlineType.sub.copyWith(
                          fontSize: context.hairlineSp(HairlineTokens.sub),
                          color: paint.secondLineIsAlert ? p.accentText : p.dim,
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
