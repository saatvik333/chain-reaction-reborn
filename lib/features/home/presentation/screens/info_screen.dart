import 'dart:async';
import 'dart:developer';

import 'package:chain_reaction/core/constants/constants.dart';
import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/utils/app_version.dart';
import 'package:chain_reaction/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shown in the version row until the platform has reported it, so the row
/// has its final layout from the first frame.
const String _versionPlaceholder = '…';

/// How to play, then the app's version and its links.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final version = ref
        .watch(appVersionProvider)
        .when(
          data: (version) => version,
          loading: () => _versionPlaceholder,
          error: (_, _) => l10n.versionUnknown,
        );

    return AppPage(
      title: l10n.infoTitle,
      rows: [
        SettingRow(
          label: l10n.howToPlayHeader,
          below: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, text) in [
                l10n.htpBullet1,
                l10n.htpBullet2,
                l10n.htpBullet3,
              ].indexed) ...[
                if (i > 0) const SizedBox(height: AppDimensions.paddingSM),
                Text(text, style: AppType.body.copyWith(color: p.fg)),
              ],
            ],
          ),
        ),
        SettingRow(
          label: l10n.versionLabel,
          semanticLabel: version == _versionPlaceholder
              ? l10n.versionLabel
              : '${l10n.versionLabel}, $version',
          trailing: Text(
            version,
            style: AppType.label.copyWith(
              color: p.dim,
              fontFeatures: AppType.tabular,
            ),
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
          uri: Uri.parse(AppConstants.privacyPolicyUrl),
          copyText: AppConstants.privacyPolicyUrl,
        ),
        _LinkRow(
          label: l10n.contactLabel,
          uri: Uri(scheme: 'mailto', path: l10n.supportEmail),
          copyText: l10n.supportEmail,
        ),
      ],
    );
  }
}

/// A row that opens [uri] outside the app. When nothing can handle it, [copyText]
/// goes to the clipboard and the row's own second line says so, so the user
/// is never left with a row that does nothing.
class _LinkRow extends StatefulWidget {
  const _LinkRow({
    required this.label,
    required this.uri,
    required this.copyText,
    this.value,
  });

  final String label;

  /// What the link is, shown at the row's end (the developer's name).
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
    // The line changes under the user's finger, where a screen reader will
    // not look again by itself.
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
    final p = context.palette;
    final failure = _failed
        ? AppLocalizations.of(context)!.linkOpenFailed
        : null;
    final value = widget.value;

    return SettingRow(
      label: widget.label,
      sub: failure,
      subIsAlert: true,
      isLink: true,
      onTap: () => unawaited(_open()),
      semanticLabel: [widget.label, ?value, ?failure].join(', '),
      // Beside the label there is room for the value as it is; under it (very
      // large text) the row is bounded and a long value wraps instead.
      trailing: LayoutBuilder(
        builder: (context, constraints) {
          final text = value == null
              ? null
              : Text(value, style: AppType.label.copyWith(color: p.dim));
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (text != null) ...[
                if (constraints.hasBoundedWidth)
                  Flexible(child: text)
                else
                  text,
                const SizedBox(width: AppDimensions.paddingS),
              ],
              GlyphIcon(
                Glyph.outward,
                color: p.dim,
                size: AppDimensions.iconS,
              ),
            ],
          );
        },
      ),
    );
  }
}
