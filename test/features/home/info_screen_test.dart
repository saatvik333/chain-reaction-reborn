import 'dart:async';

import 'package:chain_reaction/features/home/presentation/screens/info_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hairline/hairline.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/presentation/test_app.dart';

const _launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');

Future<GoRouter> pumpInfo(WidgetTester tester) async {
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
  await pumpTestApp(tester, router: router);
  unawaited(router.push('/info'));
  await tester.pumpAndSettle();
  return router;
}

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Chain Reaction Reborn',
      packageName: 'xyz.saatvik.chain_reaction_reborn',
      version: '9.8.7',
      buildNumber: '42',
      buildSignature: '',
    );
  });

  testWidgets('shows how to play, version, links, and one coffee link', (
    tester,
  ) async {
    await pumpInfo(tester);
    expect(find.byType(HairlinePage), findsOneWidget);
    expect(find.text('How to play'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('9.8.7'), findsOneWidget);
    expect(find.text('Buy Me a Coffee'), findsOneWidget);
    expect(find.text('https://chainreactioncrr.sattvic.me'), findsOneWidget);
    expect(
      find.text('https://chainreactioncrr.sattvic.me/privacy'),
      findsOneWidget,
    );
    expect(
      find.text('https://chainreactioncrr.sattvic.me/contact'),
      findsOneWidget,
    );
    expect(find.text('Open'), findsNothing);
    expect(find.byType(HairlinePill), findsNothing);
    expect(find.text('Shop'), findsNothing);
    expect(find.textContaining('tip'), findsNothing);
  });

  testWidgets('link rows keep the same inset on both sides', (tester) async {
    await pumpInfo(tester);
    await tester.ensureVisible(find.text('Developer'));
    final row = tester.getRect(
      find.ancestor(
        of: find.text('Developer'),
        matching: find.byType(HairlinePressable),
      ),
    );
    final label = tester.getRect(find.text('Developer'));
    final arrow = tester.getRect(
      find
          .descendant(
            of: find.ancestor(
              of: find.text('Developer'),
              matching: find.byType(HairlinePressable),
            ),
            matching: find.byType(CustomPaint),
          )
          .last,
    );
    expect(label.left - row.left, closeTo(row.right - arrow.right, 1));
    expect(label.left - row.left, closeTo(HairlineTokens.pad, 0.5));
    expect(row.width, greaterThan(200));
    expect(
      tester.getRect(find.text('How to play')).left,
      closeTo(label.left, 1),
    );
    expect(tester.getRect(find.text('Version')).left, closeTo(label.left, 1));
  });

  testWidgets('back returns to home', (tester) async {
    await pumpInfo(tester);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('home page'), findsOneWidget);
  });

  testWidgets('the coffee link opens the outbound URL', (tester) async {
    final launched = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _launcherChannel,
      (call) async {
        final arguments = call.arguments;
        if (arguments is Map && arguments['url'] is String) {
          launched.add(arguments['url'] as String);
        }
        return true;
      },
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _launcherChannel,
        null,
      );
    });

    await pumpInfo(tester);
    await tester.ensureVisible(find.text('Buy Me a Coffee'));
    await tester.tap(find.text('Buy Me a Coffee'));
    await tester.pump();
    expect(
      launched,
      contains('https://chainreactioncrr.sattvic.me/coffee'),
    );
  });

  testWidgets('320×640 at 200% text keeps every link reachable', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const InfoScreen()),
      ],
    );
    addTearDown(router.dispose);
    await pumpTestApp(
      tester,
      router: router,
      textScale: 2,
      size: const Size(320, 640),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final text in ['How', 'Coffee']) {
      final finder = find.textContaining(text);
      await tester.ensureVisible(finder.first);
      await tester.pump();
      expect(finder, findsWidgets, reason: text);
      final rect = tester.getRect(finder.first);
      expect(rect.left, greaterThanOrEqualTo(0), reason: text);
      expect(rect.right, lessThanOrEqualTo(320), reason: text);
    }
    final coffeeFinder = find.textContaining('Coffee');
    await tester.ensureVisible(coffeeFinder.first);
    await tester.pump();
    final coffee = tester.getRect(coffeeFinder.first);
    expect(coffee.left, greaterThanOrEqualTo(0));
    expect(coffee.right, lessThanOrEqualTo(320));
    expect(find.text('Open'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
