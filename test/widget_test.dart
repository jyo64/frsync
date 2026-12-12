import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/foundation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frsync/main.dart';
import 'package:frsync/models/rsync_config.dart';
import 'package:frsync/theme.dart';

void main() {
  testWidgets('Frsync app renders its main controls', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());

    expect(find.text('Frsync'), findsOneWidget);
    expect(find.text('Source Path'), findsOneWidget);
    expect(find.text('Destination Path'), findsOneWidget);
    expect(find.text('Run rsync'), findsOneWidget);
    expect(find.text('Command preview'), findsOneWidget);
    expect(find.textContaining('rsync --verbose'), findsOneWidget);
    if (Platform.isLinux) {
      expect(find.textContaining('Dirty:'), findsOneWidget);
      expect(find.textContaining('Writeback:'), findsOneWidget);
    }
  });

  testWidgets('Toggling SSH reveals alias and direct host fields', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());

    await tester.tap(find.text('SSH').first);
    await tester.pumpAndSettle();

    expect(find.text('SSH alias'), findsOneWidget);

    await tester.tap(find.text('Direct').first);
    await tester.pumpAndSettle();

    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Host'), findsOneWidget);
    expect(find.text('Port'), findsOneWidget);
  });

  testWidgets('Presets and option toggles update command preview', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());

    await tester.tap(find.text('Mirror'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'rsync --archive --verbose --delete --progress --info=progress2 --recursive /home/File.txt /home/',
      ),
      findsOneWidget,
    );
    expect(find.text('Delete enabled'), findsOneWidget);

    await tester.tap(find.text('Dry Run'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'rsync --archive --verbose --delete --dry-run --progress --info=progress2 --recursive /home/File.txt /home/',
      ),
      findsOneWidget,
    );
    expect(find.text('Dry Run'), findsWidgets);
  });

  testWidgets('Swap button exchanges source and destination paths', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());

    await tester.tap(find.byTooltip('Swap source and destination'));
    await tester.pumpAndSettle();

    expect(find.textContaining('/home/ /home/File.txt'), findsOneWidget);
  });

  testWidgets('Narrow viewport renders without overflow', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 820));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());
    await tester.tap(find.text('SSH').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Direct').first);
    await tester.pumpAndSettle();

    expect(find.text('Frsync'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
  });

  testWidgets('Theme toggle switches between dark and light modes', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());

    BuildContext homeContext() => tester.element(find.byType(FrsyncHome));

    expect(Theme.of(homeContext()).brightness, Brightness.dark);
    expect(FrsyncColors.of(homeContext()).surface, FrsyncColors.dark.surface);
    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
    expect(find.byIcon(Icons.light_mode_rounded), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();

    expect(Theme.of(homeContext()).brightness, Brightness.light);
    expect(FrsyncColors.of(homeContext()).surface, FrsyncColors.light.surface);
    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

    await tester.tap(find.byKey(const Key('theme-toggle')));
    await tester.pumpAndSettle();

    expect(Theme.of(homeContext()).brightness, Brightness.dark);
    expect(FrsyncColors.of(homeContext()).surface, FrsyncColors.dark.surface);
  });

  testWidgets(
    'Light mode renders cleanly on narrow viewport with SSH and output',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 820));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const FrsyncApp(initialThemeMode: ThemeMode.light),
      );

      final context = tester.element(find.byType(FrsyncHome));
      expect(Theme.of(context).brightness, Brightness.light);

      await tester.tap(find.text('SSH').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Output'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Output'));
      await tester.pumpAndSettle();

      expect(find.text('SSH alias'), findsOneWidget);
      expect(
        find.text(
          'Click "Run rsync" to start a transfer and stream output here.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Main scrollbar spans full viewport width on wide screens', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.binding.setSurfaceSize(const Size(1600, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const FrsyncApp());
    await tester.pumpAndSettle();

    final scrollViewFinder = find.byType(SingleChildScrollView).first;
    final scrollViewRect = tester.getRect(scrollViewFinder);
    expect(scrollViewRect.left, 0);
    expect(scrollViewRect.right, 1600);

    final scrollbarFinder = find.descendant(
      of: scrollViewFinder,
      matching: find.byType(Scrollbar),
    );
    final scrollbarRect = tester.getRect(scrollbarFinder.first);
    expect(scrollbarRect.left, 0);
    expect(scrollbarRect.right, 1600);

    final constrainedBoxFinder = find.descendant(
      of: scrollViewFinder,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox && widget.constraints.maxWidth == 1080,
      ),
    );
    final contentRect = tester.getRect(constrainedBoxFinder);
    expect(contentRect.width, 1080);
    expect(contentRect.left, 260);
    expect(contentRect.right, 1340);
  });

  group('RsyncConfig', () {
    test('builds arguments for local and direct SSH destination', () {
      const config = RsyncConfig(
        source: RsyncEndpointConfig(
          path: '/data/a.txt, /data/b.txt',
          useSsh: false,
          useAlias: true,
          alias: '',
          username: '',
          host: '',
          port: '22',
        ),
        destination: RsyncEndpointConfig(
          path: '/srv/backup/',
          useSsh: true,
          useAlias: false,
          alias: '',
          username: 'deploy',
          host: 'example.com',
          port: '2222',
        ),
        archive: true,
        verbose: true,
        deleteFiles: false,
        dryRun: true,
        showProgress: false,
        recursive: false,
        fsync: true,
      );

      expect(config.validate(), isNull);
      expect(config.buildArguments(), [
        '--archive',
        '--verbose',
        '--dry-run',
        '--fsync',
        '/data/a.txt',
        '/data/b.txt',
        '-e',
        'ssh -p 2222 -l deploy',
        'example.com:/srv/backup/',
      ]);
      expect(
        config.formatCommandPreview(),
        "rsync --archive --verbose --dry-run --fsync /data/a.txt /data/b.txt -e 'ssh -p 2222 -l deploy' example.com:/srv/backup/",
      );
    });

    test('validates missing SSH credentials', () {
      const config = RsyncConfig(
        source: RsyncEndpointConfig(
          path: '/tmp/a',
          useSsh: true,
          useAlias: true,
          alias: ' ',
          username: '',
          host: '',
          port: '22',
        ),
        destination: RsyncEndpointConfig(
          path: '/tmp/b',
          useSsh: false,
          useAlias: true,
          alias: '',
          username: '',
          host: '',
          port: '22',
        ),
        archive: false,
        verbose: false,
        deleteFiles: false,
        dryRun: false,
        showProgress: false,
        recursive: false,
        fsync: false,
      );

      expect(config.validate(), 'Please enter SSH alias for source');
    });
  });
}
