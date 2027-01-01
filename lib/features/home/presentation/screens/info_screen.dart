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
          top: HairlineTokens.settingsListStart,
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HairlineRowText(label: l10n.howToPlayHeader),
                        const SizedBox(height: HairlineTokens.labelControlGap),
                        _HowToPlayText(l10n.htpBullet1),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: HairlineTokens.pad,
                    ),
                    child: _HowToPlayText(l10n.htpBullet2),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: HairlineTokens.pad,
                    ),
                    child: _HowToPlayText(l10n.htpBullet3),
                  ),
                  HairlineStatus(
                    label: l10n.versionLabel,
                    state: versionState,
                    message: version,
                  ),
                  _LinkRow(
                    label: l10n.developerLabel,
                    value: l10n.developerName,
                    uri: Uri.parse(AppConstants.developerUrl),
                    copyText: AppConstants.developerUrl,
                  ),
                  _LinkRow(
                    label: l10n.privacyPolicy,
                    uri: Uri.parse(AppConstants.privacyPolicyUrl),
                    copyText: AppConstants.privacyPolicyUrl,
                  ),
                  _LinkRow(
                    label: l10n.contactLabel,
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

/// Reading text for how to play. Scrolling pages wrap; they do not shrink.
class _HowToPlayText extends StatelessWidget {
  const _HowToPlayText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: HairlineType.sub.copyWith(
        fontSize: context.hairlineSp(HairlineTokens.sub),
        color: context.hairline.dim,
        height: HairlineTokens.subLineHeight,
      ),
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
    final p = context.hairline;
    final label = Text(
      widget.l10n.buyCoffee,
      style: HairlineType.label.copyWith(
        fontSize: context.hairlineSp(HairlineTokens.label),
        color: p.fg,
        height: HairlineTokens.labelLineHeight,
      ),
    );
    final message = Text(
      failed ? widget.l10n.linkOpenFailed : widget.l10n.coffeeSupport,
      style: HairlineType.sub.copyWith(
        fontSize: context.hairlineSp(HairlineTokens.sub),
        color: failed ? p.accentText : p.dim,
        height: HairlineTokens.subLineHeight,
      ),
    );
    final open = HairlinePill(
      label: widget.l10n.openLabel,
      onTap: () => unawaited(_open()),
    );
    return HairlineSlot(
      minHeight: HairlineTokens.touch,
      state: failed ? HairlineUiState.error : HairlineUiState.idle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: HairlineTokens.gap),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final text = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label,
                const SizedBox(height: HairlineTokens.subGap),
                message,
              ],
            );
            final stacked =
                constraints.maxWidth <
                HairlineTokens.pillMinWidth + HairlineTokens.columnMargin * 4;
            if (stacked) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  text,
                  const SizedBox(height: HairlineTokens.labelControlGap),
                  Align(alignment: Alignment.centerRight, child: open),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: text),
                const SizedBox(width: HairlineTokens.gap),
                Flexible(child: open),
              ],
            );
          },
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
    this.value,
  });

  final String label;
  final String? value;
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
    return HairlineStatus(
      label: widget.label,
      state: _failed ? HairlineUiState.error : HairlineUiState.idle,
      message: _failed
          ? AppLocalizations.of(context)!.linkOpenFailed
          : widget.value,
      actionLabel: AppLocalizations.of(context)!.openLabel,
      onAction: () => unawaited(_open()),
    );
  }
}
