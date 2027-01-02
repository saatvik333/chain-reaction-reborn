import 'dart:async';
import 'dart:developer';

import 'package:chain_reaction/core/constants/constants.dart';
import 'package:chain_reaction/core/utils/app_version.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';
import 'package:url_launcher/url_launcher.dart';

const String _versionPlaceholder = '…';

/// Height of a two-line Info row, including Hairline pad. Fitted URLs keep
/// this box so the rules around Version match the other sections.
double _infoLinkRowHeight(BuildContext context) {
  final label =
      context.hairlineSp(HairlineTokens.label) * HairlineTokens.labelLineHeight;
  final sub =
      context.hairlineSp(HairlineTokens.sub) * HairlineTokens.subLineHeight;
  return HairlineTokens.pad * 2 + label + HairlineTokens.subGap + sub;
}

/// How to play, version, links, and one quiet Buy Me a Coffee link.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final versionAsync = ref.watch(appVersionProvider);
    final versionState = versionAsync.when(
      data: (_) => HairlineUiState.idle,
      loading: () => HairlineUiState.loading,
      error: (_, _) => HairlineUiState.error,
    );
    final version = versionAsync.when(
      data: (version) => version,
      loading: () => _versionPlaceholder,
      error: (_, _) => l10n.versionUnknown,
    );

    return HairlinePage(
      title: l10n.infoTitle,
      onBack: () {
        if (context.canPop()) context.pop();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          top: HairlineTokens.pad,
          bottom: HairlineTokens.settingsListEnd,
        ),
        child: HairlineColumn(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HairlineList(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HairlineTokens.pad,
                      vertical: HairlineTokens.pad,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HairlineRowText(label: l10n.howToPlayHeader),
                        const SizedBox(height: HairlineTokens.pad),
                        _Rule(index: 1, text: l10n.htpBullet1),
                        const SizedBox(height: HairlineTokens.pad),
                        _Rule(index: 2, text: l10n.htpBullet2),
                        const SizedBox(height: HairlineTokens.pad),
                        _Rule(index: 3, text: l10n.htpBullet3),
                      ],
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: _infoLinkRowHeight(context),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HairlineTokens.pad,
                        vertical: HairlineTokens.pad,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: HairlineRowText(
                              label: l10n.versionLabel,
                              sub: version,
                              subAccent: versionState == HairlineUiState.error,
                            ),
                          ),
                          const SizedBox(
                            width: HairlineTokens.pad + _OutboundArrow.glyph,
                          ),
                        ],
                      ),
                    ),
                  ),
                  _LinkRow(
                    label: l10n.developerLabel,
                    value: AppConstants.developerUrl,
                    uri: Uri.parse(AppConstants.developerUrl),
                    copyText: AppConstants.developerUrl,
                  ),
                  _LinkRow(
                    label: l10n.privacyPolicy,
                    value: AppConstants.privacyPolicyUrl,
                    uri: Uri.parse(AppConstants.privacyPolicyUrl),
                    copyText: AppConstants.privacyPolicyUrl,
                  ),
                  _LinkRow(
                    label: l10n.contactLabel,
                    value: AppConstants.contactUrl,
                    uri: Uri.parse(AppConstants.contactUrl),
                    copyText: AppConstants.contactUrl,
                  ),
                  _CoffeeRow(l10n: l10n),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One how-to-play rule: a numbered mark and the reading text.
class _Rule extends StatelessWidget {
  const _Rule({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.hairline;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: HairlineTokens.controlH,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: p.line),
            ),
            child: Center(
              child: Text(
                '$index',
                style: HairlineType.control.copyWith(
                  fontSize: context.hairlineSp(HairlineTokens.control),
                  color: p.fg,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: HairlineTokens.pad),
        Expanded(
          child: Text(
            text,
            style: HairlineType.sub.copyWith(
              fontSize: context.hairlineSp(HairlineTokens.sub),
              color: p.dim,
              height: HairlineTokens.subLineHeight,
            ),
          ),
        ),
      ],
    );
  }
}

/// A settings-style row that opens one destination. The arrow is the only
/// outbound mark; the whole row is the target.
class _OutboundRow extends StatelessWidget {
  const _OutboundRow({
    required this.label,
    required this.value,
    required this.failed,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool failed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HairlinePressable(
      shape: HairlineHitShape.area,
      onTap: onTap,
      label: '$label, $value',
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: _infoLinkRowHeight(context)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HairlineTokens.pad,
            vertical: HairlineTokens.pad,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: HairlineRowText(
                  label: label,
                  sub: value,
                  subAccent: failed,
                ),
              ),
              const SizedBox(width: HairlineTokens.pad),
              const Padding(
                padding: EdgeInsets.only(top: HairlineTokens.gap),
                child: _OutboundArrow(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Diagonal arrow pointing up and to the right.
class _OutboundArrow extends StatelessWidget {
  const _OutboundArrow();

  /// Tight box around the drawn arrow, so the right inset matches the label.
  static const double glyph = 18;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size.square(_OutboundArrow.glyph),
      painter: _OutboundArrowPainter(color: context.hairline.fg),
    );
  }
}

class _OutboundArrowPainter extends CustomPainter {
  _OutboundArrowPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = HairlineTokens.iconStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final inset = HairlineTokens.iconStroke;
    final start = Offset(inset, size.height - inset);
    final end = Offset(size.width - inset, inset);
    canvas.drawLine(start, end, stroke);
    canvas.drawLine(end, Offset(end.dx - 6, end.dy), stroke);
    canvas.drawLine(end, Offset(end.dx, end.dy + 6), stroke);
  }

  @override
  bool shouldRepaint(_OutboundArrowPainter old) => old.color != color;
}

class _CoffeeRow extends StatefulWidget {
  const _CoffeeRow({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_CoffeeRow> createState() => _CoffeeRowState();
}

class _CoffeeRowState extends State<_CoffeeRow> {
  bool _failed = false;

  Future<void> _open() async {
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(AppConstants.buyMeACoffeeUrl));
    } on Object catch (error, stackTrace) {
      log(
        'Could not open coffee link',
        name: 'InfoScreen',
        error: error,
        stackTrace: stackTrace,
      );
    }
    if (!opened) {
      await Clipboard.setData(
        const ClipboardData(text: AppConstants.buyMeACoffeeUrl),
      );
    }
    if (!mounted) return;
    setState(() => _failed = !opened);
  }

  @override
  Widget build(BuildContext context) {
    final failed = _failed;
    return _OutboundRow(
      label: widget.l10n.buyCoffee,
      value: failed ? widget.l10n.linkOpenFailed : widget.l10n.coffeeSupport,
      failed: failed,
      onTap: () => unawaited(_open()),
    );
  }
}

class _LinkRow extends StatefulWidget {
  const _LinkRow({
    required this.label,
    required this.uri,
    required this.copyText,
    required this.value,
  });

  final String label;
  final String value;
  final Uri uri;
  final String copyText;

  @override
  State<_LinkRow> createState() => _LinkRowState();
}

class _LinkRowState extends State<_LinkRow> {
  bool _failed = false;

  Future<void> _open() async {
    var opened = false;
    try {
      opened = await launchUrl(widget.uri);
    } on Object catch (error, stackTrace) {
      log(
        'Could not open ${widget.uri}',
        name: 'InfoScreen',
        error: error,
        stackTrace: stackTrace,
      );
    }
    if (!opened) await Clipboard.setData(ClipboardData(text: widget.copyText));
    if (!mounted) return;

    setState(() => _failed = !opened);
    if (opened) return;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        AppLocalizations.of(context)!.linkOpenFailed,
        Directionality.of(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _OutboundRow(
      label: widget.label,
      value: _failed ? l10n.linkOpenFailed : widget.value,
      failed: _failed,
      onTap: () => unawaited(_open()),
    );
  }
}
