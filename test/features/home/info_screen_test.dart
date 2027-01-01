import 'dart:async';

import 'package:chain_reaction/core/design/design.dart';
import 'package:chain_reaction/core/utils/app_version.dart';
import 'package:chain_reaction/features/home/presentation/screens/info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/presentation/test_app.dart';

const _launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
const _failed = "Couldn't open it. Copied to the clipboard.";

/// Home placeholder with the Info screen pushed on top, like the app's stack.
Future<GoRouter> pumpInfo(
  WidgetTester tester, {
  double textScale = 1,
  Size size = const Size(400, 900),
}) async {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('home page')),
        routes: [
          GoRoute(path: 'info', builder: (_, _) => const InfoScreen()),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);

  await pumpTestApp(tester, router: router, textScale: textScale, size: size);
  unawaited(router.push('/info'));
  await tester.pumpAndSettle();
  return router;
}

/// The row a [label] is in.
Finder rowOf(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(SettingRow),
);

const _rowLabels = [
  'How to play',
  'Version',
  'Developer',
  'Privacy policy',
  'Contact',
];

/// Scrolls the row named [label] into view and presses it.
Future<void> tapRow(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
}

Map<String, Rect> rowRects(WidgetTester tester) => {
  for (final label in _rowLabels) label: tester.getRect(rowOf(label)),
};

void main() {
  late List<String> clipboard;
  late List<String> launched;
  late List<String> announcements;

  /// Makes `launchUrl` resolve to what [result] holds when it is called, or
  /// throw when that is `null`.
  void stubLauncher(WidgetTester tester, {required ValueGetter<bool?> result}) {
    tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(_launcherChannel, (call) async {
        final arguments = call.arguments;
        if (arguments is Map && arguments['url'] is String) {
          launched.add(arguments['url'] as String);
        }
        final answer = result();
        if (answer == null) throw PlatformException(code: 'no_handler');
        return answer;
      })
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboard.add((call.arguments as Map)['text'] as String);
        }
        return null;
      })
      ..setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (
        message,
      ) async {
        final event = message as Map;
        if (event['type'] == 'announce') {
          announcements.add((event['data'] as Map)['message'] as String);
        }
        return null;
      });
    addTearDown(() {
      tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(_launcherChannel, null)
        ..setMockMethodCallHandler(SystemChannels.platform, null)
        ..setMockDecodedMessageHandler<dynamic>(
          SystemChannels.accessibility,
          null,
        );
    });
  }

  setUp(() {
    clipboard = [];
    launched = [];
    announcements = [];
    PackageInfo.setMockInitialValues(
      appName: 'Chain Reaction Reborn',
      packageName: 'xyz.saatvik.chain_reaction_reborn',
      version: '9.8.7',
      buildNumber: '42',
      buildSignature: '',
    );
  });

  group('InfoScreen', () {
    testWidgets('is one ruled list of five rows under a header', (
      tester,
    ) async {
      await pumpInfo(tester);

      expect(find.byType(AppPage), findsOneWidget);
      expect(find.byType(SettingRow), findsNWidgets(_rowLabels.length));
      expect(find.byType(Divider), findsNWidgets(_rowLabels.length - 1));
      // No section headers, no button asking for contact.
      for (final gone in ['About', 'Support', 'Contact me']) {
        expect(find.text(gone), findsNothing, reason: gone);
      }
      // Top to bottom, in the decided order.
      final tops = [
        for (final label in _rowLabels) tester.getTopLeft(rowOf(label)).dy,
      ];
      expect([...tops]..sort(), tops);
    });

    testWidgets('the header is a named header and back returns', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInfo(tester);

      final header = tester
          .getSemantics(find.bySemanticsLabel('Info'))
          .getSemanticsData();
      expect(header.flagsCollection.isHeader, isTrue);
      expect(find.bySemanticsLabel('Back'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();

      expect(find.text('home page'), findsOneWidget);
      expect(find.byType(InfoScreen), findsNothing);
      handle.dispose();
    });

    testWidgets('how to play is one row of three body paragraphs', (
      tester,
    ) async {
      await pumpInfo(tester);

      for (final start in ['Take turns', 'Bursts can', 'Critical mass']) {
        final paragraph = find.textContaining(start);
        expect(paragraph, findsOneWidget, reason: start);
        expect(
          find.descendant(of: rowOf('How to play'), matching: paragraph),
          findsOneWidget,
        );
        final style = tester.widget<Text>(paragraph).style!;
        expect(style.fontSize, AppType.body.fontSize);
        expect(style.fontWeight, FontWeight.w400);
      }
    });

    testWidgets('shows the installed version in tabular figures', (
      tester,
    ) async {
      await pumpInfo(tester);

      expect(find.text('9.8.7'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('9.8.7')).style!.fontFeatures,
        AppType.tabular,
      );
    });

    testWidgets('the version row has its place before the version arrives', (
      tester,
    ) async {
      final version = Completer<String>();
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const InfoScreen())],
      );
      addTearDown(router.dispose);
      await pumpTestApp(
        tester,
        router: router,
        overrides: [appVersionProvider.overrideWith((ref) => version.future)],
      );

      // The platform has not answered yet: a text state holds the place.
      expect(find.text('9.8.7'), findsNothing);
      expect(find.text('…'), findsOneWidget);
      final before = rowRects(tester);
      final labelBefore = tester.getRect(find.text('Version'));

      version.complete('9.8.7');
      await tester.pumpAndSettle();

      expect(find.text('9.8.7'), findsOneWidget);
      expect(find.text('…'), findsNothing);
      expect(rowRects(tester), before);
      expect(tester.getRect(find.text('Version')), labelBefore);
    });

    testWidgets('the version row says so when the version is unknown', (
      tester,
    ) async {
      final router = GoRouter(
        routes: [GoRoute(path: '/', builder: (_, _) => const InfoScreen())],
      );
      addTearDown(router.dispose);
      await pumpTestApp(
        tester,
        router: router,
        overrides: [
          appVersionProvider.overrideWith(
            (ref) => Future<String>.error(StateError('no platform')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      expect(find.text('Unknown'), findsOneWidget);
    });

    testWidgets('the version row is announced once, with its value', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpInfo(tester);

      expect(find.bySemanticsLabel('Version, 9.8.7'), findsOneWidget);
      expect(find.bySemanticsLabel('Version'), findsNothing);
      expect(find.bySemanticsLabel('9.8.7'), findsNothing);
      handle.dispose();
    });

    testWidgets('each link row is announced once, as a link', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpInfo(tester);

      for (final name in [
        'Developer, saatvik333',
        'Privacy policy',
        'Contact',
      ]) {
        final node = find.bySemanticsLabel(name);
        expect(node, findsOneWidget, reason: name);
        final data = tester.getSemantics(node).getSemanticsData();
        expect(data.flagsCollection.isLink, isTrue, reason: name);
        expect(data.hasAction(SemanticsAction.tap), isTrue, reason: name);
      }
      expect(find.bySemanticsLabel(RegExp('saatvik333')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('Tab visits the back button and the three links only', (
      tester,
    ) async {
      await pumpInfo(tester);

      final stops = <String?>[];
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final name = FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<Pressable>()
            ?.label;
        if (stops.contains(name)) break;
        stops.add(name);
      }

      expect(stops, [
        'Back',
        'Developer, saatvik333',
        'Privacy policy',
        'Contact',
      ]);
    });

    testWidgets('keeps content out of the system insets', (tester) async {
      await pumpInfo(tester);

      expect(
        find.ancestor(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(SafeArea),
        ),
        findsOneWidget,
      );
    });

    testWidgets('320 x 640 at text scale 2 does not overflow', (tester) async {
      await pumpInfo(tester, textScale: 2, size: const Size(320, 640));

      for (final label in _rowLabels) {
        await tester.ensureVisible(find.text(label));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      expect(find.text('9.8.7'), findsOneWidget);
    });
  });

  group('InfoScreen when a link cannot be opened', () {
    for (final result in <bool?>[false, null]) {
      testWidgets(
        "says so in the row's second line and copies the link "
        '(launcher ${result == null ? 'throws' : 'returns false'})',
        (tester) async {
          stubLauncher(tester, result: () => result);
          await pumpInfo(tester);
          final before = rowRects(tester);
          final label = tester.getRect(find.text('Developer'));
          expect(find.text(_failed), findsNothing);

          await tester.tap(find.text('Developer'));
          await tester.pumpAndSettle();

          expect(clipboard, ['https://saatvik.xyz']);
          expect(find.text(_failed), findsOneWidget);
          expect(
            find.descendant(
              of: rowOf('Developer'),
              matching: find.text(_failed),
            ),
            findsOneWidget,
          );

          // In place: the second line sits under the label, in the accent
          // text colour; nothing else on the page moved but the rows under
          // the one that was pressed.
          final message = tester.getRect(find.text(_failed));
          final labelAfter = tester.getRect(find.text('Developer'));
          // The label is centred in its row, so it settles a little higher
          // to make room for the line, inside the same row.
          expect(labelAfter.left, label.left);
          expect(labelAfter.top, lessThanOrEqualTo(label.top));
          expect(message.left, labelAfter.left);
          expect(message.top, greaterThanOrEqualTo(labelAfter.bottom));
          expect(
            tester.widget<Text>(find.text(_failed)).style!.color,
            tester.element(find.byType(InfoScreen)).palette.accentText,
          );
          final after = rowRects(tester);
          for (final unmoved in ['How to play', 'Version']) {
            expect(after[unmoved], before[unmoved], reason: unmoved);
          }
          expect(after['Developer']!.top, before['Developer']!.top);
          final grew = after['Developer']!.height - before['Developer']!.height;
          expect(grew, greaterThanOrEqualTo(0));
          for (final below in ['Privacy policy', 'Contact']) {
            expect(
              after[below],
              before[below]!.shift(Offset(0, grew)),
              reason: below,
            );
          }

          // Not a snackbar, not a dialog.
          expect(find.byType(SnackBar), findsNothing);
          expect(find.byType(Dialog), findsNothing);
          // And a screen reader is told, since the line is not where it is
          // looking.
          expect(announcements, [_failed]);
        },
      );
    }

    testWidgets("the row's name then includes the message, once", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      stubLauncher(tester, result: () => false);
      await pumpInfo(tester);

      await tapRow(tester, 'Privacy policy');
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('Privacy policy, $_failed'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(_failed), findsNothing);
      handle.dispose();
    });

    testWidgets('copies the privacy policy URL', (tester) async {
      stubLauncher(tester, result: () => false);
      await pumpInfo(tester);

      await tapRow(tester, 'Privacy policy');
      await tester.pumpAndSettle();

      expect(clipboard, ['https://saatvik.xyz/privacy']);
      expect(
        find.descendant(
          of: rowOf('Privacy policy'),
          matching: find.text(_failed),
        ),
        findsOneWidget,
      );
    });

    testWidgets('copies the support email address', (tester) async {
      stubLauncher(tester, result: () => false);
      await pumpInfo(tester);

      await tapRow(tester, 'Contact');
      await tester.pumpAndSettle();

      expect(clipboard, ['saatvik333sharma@gmail.com']);
      expect(
        find.descendant(of: rowOf('Contact'), matching: find.text(_failed)),
        findsOneWidget,
      );
    });

    testWidgets('each row speaks for itself', (tester) async {
      stubLauncher(tester, result: () => false);
      await pumpInfo(tester);

      await tester.tap(find.text('Developer'));
      await tester.pumpAndSettle();
      await tapRow(tester, 'Contact');
      await tester.pumpAndSettle();

      expect(find.text(_failed), findsNWidgets(2));
      expect(
        find.descendant(
          of: rowOf('Privacy policy'),
          matching: find.text(_failed),
        ),
        findsNothing,
      );
    });

    testWidgets('fits at 320 x 640 and text scale 2', (tester) async {
      stubLauncher(tester, result: () => false);
      await pumpInfo(tester, textScale: 2, size: const Size(320, 640));

      await tester.ensureVisible(find.text('Contact'));
      await tester.pump();
      await tester.tap(find.text('Contact'));
      await tester.pumpAndSettle();

      expect(find.text(_failed), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('InfoScreen when a link opens', () {
    testWidgets('opens the right address and says nothing', (tester) async {
      stubLauncher(tester, result: () => true);
      await pumpInfo(tester);

      await tester.tap(find.text('Developer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Contact'));
      await tester.pumpAndSettle();

      expect(
        launched,
        containsAllInOrder([
          'https://saatvik.xyz',
          'mailto:saatvik333sharma@gmail.com',
        ]),
      );
      expect(clipboard, isEmpty);
      expect(announcements, isEmpty);
      expect(find.text(_failed), findsNothing);
    });

    testWidgets('a later success takes the message away', (tester) async {
      bool? answer = false;
      stubLauncher(tester, result: () => answer);
      await pumpInfo(tester);

      await tester.tap(find.text('Developer'));
      await tester.pumpAndSettle();
      expect(find.text(_failed), findsOneWidget);

      answer = true;
      await tester.tap(find.text('Developer'));
      await tester.pumpAndSettle();

      expect(find.text(_failed), findsNothing);
      expect(clipboard, hasLength(1));
    });
  });
}
