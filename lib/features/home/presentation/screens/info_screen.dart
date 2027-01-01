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
                  HairlineSlot(
                    minHeight:
                        HairlineTokens.touch +
                        HairlineTokens.sub * HairlineTokens.subLineHeight,
                    child: HairlineStatus(
                      label: l10n.versionLabel,
                      state: versionState,
                      message: version,
                    ),
                  ),
                  _LinkRow(
                    label: l10n.developerLabel,
                    value: l10n.developerName,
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
                    value: l10n.supportEmail,
                    uri: Uri(scheme: 'mailto', path: l10n.supportEmail),
                    copyText: l10n.supportEmail,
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
    return HairlineSlot(
      minHeight:
          HairlineTokens.touch +
          HairlineTokens.sub * HairlineTokens.subLineHeight +
          HairlineTokens.labelControlGap +
          HairlineTokens.touch,
      state: failed ? HairlineUiState.error : HairlineUiState.idle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HairlineRowText(
              label: widget.l10n.buyCoffee,
              sub: failed
                  ? widget.l10n.linkOpenFailed
                  : widget.l10n.coffeeSupport,
              subAccent: failed,
            ),
            const SizedBox(height: HairlineTokens.labelControlGap),
            LayoutBuilder(
              builder: (context, constraints) {
                return HairlinePill(
                  label: widget.l10n.openLabel,
                  maxWidth: constraints.maxWidth,
                  onTap: () => unawaited(_open()),
                );
              },
            ),
          ],
        ),
      ),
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
    return HairlineSlot(
      minHeight:
          HairlineTokens.touch +
          HairlineTokens.sub * HairlineTokens.subLineHeight +
          HairlineTokens.labelControlGap +
          HairlineTokens.touch,
      state: _failed ? HairlineUiState.error : HairlineUiState.idle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: HairlineTokens.pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HairlineRowText(
              label: widget.label,
              sub: _failed ? l10n.linkOpenFailed : widget.value,
              subAccent: _failed,
            ),
            const SizedBox(height: HairlineTokens.labelControlGap),
            LayoutBuilder(
              builder: (context, constraints) {
                return HairlinePill(
                  label: l10n.openLabel,
                  maxWidth: constraints.maxWidth,
                  onTap: () => unawaited(_open()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
