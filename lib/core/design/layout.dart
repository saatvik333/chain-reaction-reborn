import 'package:chain_reaction/core/constants/app_dimensions.dart';
import 'package:chain_reaction/core/design/controls.dart';
import 'package:chain_reaction/core/design/glyphs.dart';
import 'package:chain_reaction/core/design/pressable.dart';
import 'package:chain_reaction/core/design/scope.dart';
import 'package:chain_reaction/core/design/type.dart';
import 'package:chain_reaction/core/presentation/widgets/pill_button.dart';
import 'package:flutter/material.dart';

/// A secondary page's header: a centred title and a back chevron at the
/// start. Always [AppDimensions.headerHeight] tall, so pages never shift
/// under it.
class AppHeader extends StatelessWidget {
  const AppHeader({required this.title, this.onBack, super.key});

  final String title;

  /// Defaults to popping the route.
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SizedBox(
      width: double.infinity,
      height: AppDimensions.headerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.minTapTarget + AppDimensions.paddingM,
            ),
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppType.title.copyWith(color: p.fg),
              ),
            ),
          ),
          PositionedDirectional(
            start: AppDimensions.paddingS,
            child: GlyphButton(
              glyph: Glyph.back,
              label: MaterialLocalizations.of(context).backButtonTooltip,
              color: p.fg,
              onTap: onBack ?? () => Navigator.of(context).maybePop(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A secondary page: [AppHeader], then [rows] in one centred column at most
/// [AppDimensions.column] wide, a hairline between each pair, scrolling with
/// a thin thumb.
class AppPage extends StatefulWidget {
  const AppPage({required this.title, required this.rows, super.key});

  final String title;
  final List<Widget> rows;

  @override
  State<AppPage> createState() => _AppPageState();
}

class _AppPageState extends State<AppPage> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Material(
      color: p.bg,
      child: SafeArea(
        child: Column(
          children: [
            AppHeader(title: widget.title),
            Expanded(
              child: RawScrollbar(
                controller: _scroll,
                thumbColor: p.line,
                thickness: 2,
                minThumbLength: 24,
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.paddingL,
                    0,
                    AppDimensions.paddingL,
                    AppDimensions.paddingL,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppDimensions.column,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: ruled(widget.rows, p.line),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// [rows] with a hairline between each pair.
List<Widget> ruled(List<Widget> rows, Color line) => [
  for (final (i, row) in rows.indexed) ...[
    if (i > 0)
      Divider(
        height: AppDimensions.hairline,
        thickness: AppDimensions.hairline,
        color: line,
      ),
    row,
  ],
];

/// A row of a list page: a [label], an optional second line [sub] (dim, or
/// accentText when [subIsAlert]: a question or an error), an optional
/// [leading] mark, a [trailing] control beside the text and a [below]
/// control under it. With [onTap] the whole row is one target.
///
/// The row is at least 64 tall and never changes height when only its
/// control changes; with very large text the trailing control goes under
/// the text instead of squeezing it.
class SettingRow extends StatelessWidget {
  const SettingRow({
    required this.label,
    this.sub,
    this.subIsAlert = false,
    this.leading,
    this.trailing,
    this.below,
    this.onTap,
    this.semanticLabel,
    this.toggled,
    this.isLink = false,
    super.key,
  });

  final String label;
  final String? sub;
  final bool subIsAlert;
  final Widget? leading;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;

  /// The row target's accessible name (defaults to label and second line).
  final String? semanticLabel;

  /// Makes the row target a switch in this state.
  final bool? toggled;
  final bool isLink;

  static const double minHeight = 64;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sub = this.sub;
    final stack = MediaQuery.textScalerOf(context).scale(16) > 16 * 1.6;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppType.label.copyWith(color: p.fg)),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(
            sub,
            style: AppType.sub.copyWith(
              color: subIsAlert ? p.accentText : p.dim,
            ),
          ),
        ],
      ],
    );

    final trailing = this.trailing;
    final leading = this.leading;
    Widget content = Row(
      children: [
        if (leading != null) ...[
          leading,
          const SizedBox(width: AppDimensions.paddingSM),
        ],
        Expanded(child: text),
        if (trailing != null && !stack) ...[
          const SizedBox(width: AppDimensions.paddingSM),
          trailing,
        ],
      ],
    );
    if (trailing != null && stack) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          content,
          const SizedBox(height: AppDimensions.paddingSM),
          trailing,
        ],
      );
    }

    content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingSM),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: content,
        ),
      ),
    );

    if (onTap != null) {
      content = Pressable(
        shape: PressShape.box,
        onTap: onTap,
        toggled: toggled,
        isLink: isLink,
        feedback: toggled == null ? UiFeedback.tap : UiFeedback.toggle,
        label: semanticLabel ?? [label, ?sub].join(', '),
        child: content,
      );
    } else if (semanticLabel != null) {
      content = Semantics(
        container: true,
        label: semanticLabel,
        excludeSemantics: true,
        child: content,
      );
    }

    final below = this.below;
    if (below == null) return content;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        content,
        below,
        const SizedBox(height: AppDimensions.paddingM),
      ],
    );
  }
}

/// A row that switches [value]; the whole row is the target.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.sub,
    super.key,
  });

  final String label;
  final String? sub;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SettingRow(
    label: label,
    sub: sub,
    toggled: value,
    onTap: () => onChanged(!value),
    trailing: ToggleSwitch(value: value),
  );
}

/// A destructive action that asks in place instead of in a dialog: the row
/// offers [actionLabel] as an outlined pill; pressed, its second line becomes
/// [question] in accentText and the answers appear under it, the safe
/// [keepLabel] first and the destructive [confirmLabel] filled. Keyboard
/// focus moves to the safe answer. Leaving the page drops the question.
/// After [onConfirm], the second line says [doneMessage] until the row is
/// used again.
class ConfirmRow extends StatefulWidget {
  const ConfirmRow({
    required this.label,
    required this.actionLabel,
    required this.question,
    required this.keepLabel,
    required this.confirmLabel,
    required this.onConfirm,
    this.sub,
    this.doneMessage,
    super.key,
  });

  final String label;
  final String? sub;
  final String actionLabel;
  final String question;
  final String keepLabel;
  final String confirmLabel;
  final Future<void> Function() onConfirm;
  final String? doneMessage;

  @override
  State<ConfirmRow> createState() => _ConfirmRowState();
}

class _ConfirmRowState extends State<ConfirmRow> {
  bool _asking = false;
  bool _done = false;
  final _keep = FocusNode();

  @override
  void dispose() {
    _keep.dispose();
    super.dispose();
  }

  void _ask() {
    setState(() {
      _asking = true;
      _done = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _keep.context != null) _keep.requestFocus();
    });
  }

  Future<void> _confirm() async {
    await widget.onConfirm();
    if (!mounted) return;
    setState(() {
      _asking = false;
      _done = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_asking) {
      return SettingRow(
        label: widget.label,
        sub: _done ? widget.doneMessage ?? widget.sub : widget.sub,
        trailing: PillButton(
          text: widget.actionLabel,
          compact: true,
          onTap: _ask,
        ),
      );
    }
    return SettingRow(
      label: widget.label,
      sub: widget.question,
      subIsAlert: true,
      below: Row(
        children: [
          Expanded(
            child: PillButton(
              text: widget.keepLabel,
              compact: true,
              focusNode: _keep,
              onTap: () => setState(() => _asking = false),
            ),
          ),
          const SizedBox(width: AppDimensions.paddingSM),
          Expanded(
            child: PillButton(
              text: widget.confirmLabel,
              compact: true,
              type: PillButtonType.primary,
              onTap: _confirm,
            ),
          ),
        ],
      ),
    );
  }
}

/// A full-screen page over the current one on the canvas colour (the pause
/// menu), cross-fading in and out; back closes it.
class CanvasPageRoute<T> extends PageRouteBuilder<T> {
  CanvasPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        opaque: false,
        transitionDuration: const Duration(
          milliseconds: AppDimensions.pageMotionMs,
        ),
        reverseTransitionDuration: const Duration(
          milliseconds: AppDimensions.pageMotionMs,
        ),
        pageBuilder: (context, _, _) => builder(context),
        transitionsBuilder: (context, animation, _, child) {
          if (MediaQuery.disableAnimationsOf(context)) return child;
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
      );
}
