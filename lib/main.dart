import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'models/rsync_config.dart';
import 'theme.dart';
import 'widgets/endpoint_card.dart';
import 'widgets/output_console.dart';
import 'widgets/status_pills.dart';
import 'widgets/transfer_options_panel.dart';

void main() {
  runApp(const FrsyncApp());
}

class FrsyncApp extends StatefulWidget {
  const FrsyncApp({super.key, this.initialThemeMode = ThemeMode.dark});

  final ThemeMode initialThemeMode;

  @override
  State<FrsyncApp> createState() => _FrsyncAppState();
}

class _FrsyncAppState extends State<FrsyncApp> {
  late ThemeMode _themeMode = widget.initialThemeMode;

  void _toggleTheme() {
    setState(() {
      final isCurrentlyDark = switch (_themeMode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          MediaQuery.platformBrightnessOf(context) == Brightness.dark,
      };
      _themeMode = isCurrentlyDark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Frsync',
      debugShowCheckedModeBanner: false,
      theme: buildFrsyncTheme(Brightness.light),
      darkTheme: buildFrsyncTheme(Brightness.dark),
      themeMode: _themeMode,
      home: FrsyncHome(onToggleTheme: _toggleTheme),
    );
  }
}

class FrsyncHome extends StatefulWidget {
  const FrsyncHome({super.key, this.onToggleTheme});

  final VoidCallback? onToggleTheme;

  @override
  State<FrsyncHome> createState() => _FrsyncHomeState();
}

class _FrsyncHomeState extends State<FrsyncHome> {
  final sourceController = TextEditingController(text: '/home/File.txt');
  final destinationController = TextEditingController(text: '/home/');
  final sourceAliasController = TextEditingController();
  final destinationAliasController = TextEditingController();
  final sourceUsernameController = TextEditingController();
  final destinationUsernameController = TextEditingController();
  final sourceHostController = TextEditingController();
  final destinationHostController = TextEditingController();
  final sourcePortController = TextEditingController(text: '22');
  final destinationPortController = TextEditingController(text: '22');

  late final Listenable _inputListenable;

  bool sourceSsh = false;
  bool destinationSsh = false;
  bool sourceAlias = true;
  bool destinationAlias = true;
  bool archive = false;
  bool verbose = true;
  bool deleteFiles = false;
  bool dryRun = false;
  bool showProgress = true;
  bool recursive = true;
  bool fsync = false;

  bool isRunning = false;
  bool outputExpanded = false;
  TransferStatus status = TransferStatus.ready;
  double? progress;
  String output = '';
  String dirty = '';
  String writeback = '';
  String? memoryError;
  Timer? dirtyTimer;
  Process? _activeProcess;

  static final RegExp _progressRegex = RegExp(r'\s(\d{1,3})%\s');

  @override
  void initState() {
    super.initState();
    _inputListenable = Listenable.merge([
      sourceController,
      destinationController,
      sourceAliasController,
      destinationAliasController,
      sourceUsernameController,
      destinationUsernameController,
      sourceHostController,
      destinationHostController,
      sourcePortController,
      destinationPortController,
    ]);
    if (Platform.isLinux) {
      _readMemory();
      dirtyTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => _readMemory(),
      );
    }
  }

  @override
  void dispose() {
    dirtyTimer?.cancel();
    _activeProcess?.kill();
    for (final controller in [
      sourceController,
      destinationController,
      sourceAliasController,
      destinationAliasController,
      sourceUsernameController,
      destinationUsernameController,
      sourceHostController,
      destinationHostController,
      sourcePortController,
      destinationPortController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  RsyncConfig _currentConfig() {
    return RsyncConfig(
      source: RsyncEndpointConfig(
        path: sourceController.text,
        useSsh: sourceSsh,
        useAlias: sourceAlias,
        alias: sourceAliasController.text,
        username: sourceUsernameController.text,
        host: sourceHostController.text,
        port: sourcePortController.text,
      ),
      destination: RsyncEndpointConfig(
        path: destinationController.text,
        useSsh: destinationSsh,
        useAlias: destinationAlias,
        alias: destinationAliasController.text,
        username: destinationUsernameController.text,
        host: destinationHostController.text,
        port: destinationPortController.text,
      ),
      archive: archive,
      verbose: verbose,
      deleteFiles: deleteFiles,
      dryRun: dryRun,
      showProgress: showProgress,
      recursive: recursive,
      fsync: fsync,
    );
  }

  Future<void> _readMemory() async {
    try {
      final lines = await File('/proc/meminfo').readAsLines();
      String nextDirty = '';
      String nextWriteback = '';
      for (final line in lines) {
        if (line.startsWith('Dirty:')) {
          nextDirty = _formatMemory(line.substring(6).trim());
        }
        if (line.startsWith('Writeback:')) {
          nextWriteback = _formatMemory(line.substring(10).trim());
        }
      }
      if (mounted) {
        setState(() {
          dirty = nextDirty;
          writeback = nextWriteback;
          memoryError = null;
        });
      }
    } on FileSystemException catch (error) {
      if (mounted) {
        setState(
          () => memoryError = 'Unable to read memory status: ${error.message}',
        );
      }
    }
  }

  String _formatMemory(String value) {
    final match = RegExp(
      r'^([\d.]+)\s*kB$',
      caseSensitive: false,
    ).firstMatch(value);
    if (match == null) return value;
    final kb = double.tryParse(match.group(1) ?? '') ?? 0;
    final bytes = kb * 1024;
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(2)} GB';
    }
    if (bytes >= 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    return '${bytes.toStringAsFixed(0)} B';
  }

  Future<void> _pickFolder({required bool source}) async {
    final uri = await FilePicker.pickDirectory(
      dialogTitle: source
          ? 'Select Source Folder'
          : 'Select Destination Folder',
    );
    final path = uri?.toFilePath(windows: Platform.isWindows);
    if (path == null) return;
    if (source) {
      setState(() => sourceController.text = path);
    } else {
      setState(() => destinationController.text = path);
    }
  }

  Future<void> _pickFiles() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Select Source Files',
    );
    final paths = result.map((file) => file.path).whereType<String>().toList();
    if (paths.isNotEmpty) {
      setState(() => sourceController.text = paths.join(','));
    }
  }

  void _swapEndpoints() {
    if (isRunning) return;
    setState(() {
      final path = sourceController.text;
      sourceController.text = destinationController.text;
      destinationController.text = path;

      final ssh = sourceSsh;
      sourceSsh = destinationSsh;
      destinationSsh = ssh;

      final aliasMode = sourceAlias;
      sourceAlias = destinationAlias;
      destinationAlias = aliasMode;

      final alias = sourceAliasController.text;
      sourceAliasController.text = destinationAliasController.text;
      destinationAliasController.text = alias;

      final user = sourceUsernameController.text;
      sourceUsernameController.text = destinationUsernameController.text;
      destinationUsernameController.text = user;

      final host = sourceHostController.text;
      sourceHostController.text = destinationHostController.text;
      destinationHostController.text = host;

      final port = sourcePortController.text;
      sourcePortController.text = destinationPortController.text;
      destinationPortController.text = port;
    });
  }

  void _applyBackupPreset() {
    setState(() {
      archive = true;
      verbose = true;
      deleteFiles = false;
      dryRun = false;
      showProgress = true;
      recursive = true;
      fsync = false;
    });
  }

  void _applyMirrorPreset() {
    setState(() {
      archive = true;
      verbose = true;
      deleteFiles = true;
      dryRun = false;
      showProgress = true;
      recursive = true;
      fsync = false;
    });
  }

  void _resetDefaults() {
    setState(() {
      archive = false;
      verbose = true;
      deleteFiles = false;
      dryRun = false;
      showProgress = true;
      recursive = true;
      fsync = false;
    });
  }

  Future<void> _stopRsync() async {
    final process = _activeProcess;
    if (process == null) return;
    process.kill();
    if (mounted) {
      setState(() {
        output += '\n⚠️ Transfer cancelled by user.\n';
      });
    }
  }

  Future<void> _runRsync() async {
    final config = _currentConfig();
    final error = config.validate();
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final arguments = config.buildArguments();
    final preview = config.formatCommandPreview();

    setState(() {
      isRunning = true;
      status = TransferStatus.running;
      progress = null;
      outputExpanded = true;
      output = '\$ $preview\n\n';
    });

    try {
      final process = await Process.start('rsync', arguments);
      _activeProcess = process;
      final stdoutSubscription = process.stdout
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter())
          .listen((line) {
            if (!mounted) return;
            final match = _progressRegex.firstMatch(line);
            final parsedPct = match != null
                ? int.tryParse(match.group(1) ?? '')
                : null;
            setState(() {
              if (parsedPct != null && parsedPct >= 0 && parsedPct <= 100) {
                progress = parsedPct / 100.0;
              }
              output += '$line\n';
            });
          });
      final stderrSubscription = process.stderr
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter())
          .listen((line) {
            if (!mounted) return;
            setState(() => output += 'ERROR: $line\n');
          });

      final exitCode = await process.exitCode;
      await stdoutSubscription.cancel();
      await stderrSubscription.cancel();
      _activeProcess = null;

      if (!mounted) return;
      setState(() {
        if (exitCode == 0) {
          output += '\n✅ Rsync completed successfully!\n';
          status = TransferStatus.succeeded;
          progress = 1.0;
        } else {
          output += '\n❌ Failed: Rsync exited with code $exitCode\n';
          status = TransferStatus.failed;
        }
        isRunning = false;
      });
    } on ProcessException catch (error) {
      _activeProcess = null;
      if (!mounted) return;
      setState(() {
        output += '\n❌ Failed: ${error.message}\n';
        status = TransferStatus.failed;
        isRunning = false;
      });
    } catch (error) {
      _activeProcess = null;
      if (!mounted) return;
      setState(() {
        output += '\n❌ Failed: $error\n';
        status = TransferStatus.failed;
        isRunning = false;
      });
    }
  }

  List<RsyncOptionDescriptor> _optionDescriptors() {
    return [
      RsyncOptionDescriptor(
        label: 'Archive',
        flag: '-a',
        description: 'Preserve permissions, timestamps & symlinks',
        value: archive,
        onChanged: (v) => setState(() => archive = v),
      ),
      RsyncOptionDescriptor(
        label: 'Verbose',
        flag: '-v',
        description: 'Log transferred files and summary details',
        value: verbose,
        onChanged: (v) => setState(() => verbose = v),
      ),
      RsyncOptionDescriptor(
        label: 'Delete',
        flag: '--delete',
        description: 'Remove extraneous files from destination',
        value: deleteFiles,
        tone: RsyncOptionTone.caution,
        onChanged: (v) => setState(() => deleteFiles = v),
      ),
      RsyncOptionDescriptor(
        label: 'Dry Run',
        flag: '-n',
        description: 'Simulate transfer without modifying files',
        value: dryRun,
        tone: RsyncOptionTone.info,
        onChanged: (v) => setState(() => dryRun = v),
      ),
      RsyncOptionDescriptor(
        label: 'Show Progress',
        flag: '--progress',
        description: 'Stream per-file and overall progress',
        value: showProgress,
        onChanged: (v) => setState(() => showProgress = v),
      ),
      RsyncOptionDescriptor(
        label: 'Recursive',
        flag: '-r',
        description: 'Recurse into nested subdirectories',
        value: recursive,
        onChanged: (v) => setState(() => recursive = v),
      ),
      RsyncOptionDescriptor(
        label: 'Fsync',
        flag: '--fsync',
        description: 'Flush file writes to physical disk',
        value: fsync,
        onChanged: (v) => setState(() => fsync = v),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.canvasTop,
                  colors.canvasMid,
                  colors.canvasBottom,
                ],
              ),
            ),
          ),
          Positioned(
            top: -180,
            left: -120,
            right: -120,
            height: 420,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 0.9,
                    colors: [
                      colors.accent.withValues(alpha: isDark ? 0.08 : 0.09),
                      colors.sky.withValues(alpha: isDark ? 0.03 : 0.04),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, viewport) {
                final availableWidth = viewport.maxWidth;
                final sideBySideEndpoints = availableWidth >= 860;

                final sourceCard = EndpointCard(
                  title: 'Source Path',
                  isSource: true,
                  isRunning: isRunning,
                  useSsh: sourceSsh,
                  onSshChanged: (value) => setState(() => sourceSsh = value),
                  useAlias: sourceAlias,
                  onAliasChanged: (value) =>
                      setState(() => sourceAlias = value),
                  aliasController: sourceAliasController,
                  usernameController: sourceUsernameController,
                  hostController: sourceHostController,
                  portController: sourcePortController,
                  pathController: sourceController,
                  onBrowseFolder: () => _pickFolder(source: true),
                  onChooseFiles: _pickFiles,
                );

                final destinationCard = EndpointCard(
                  title: 'Destination Path',
                  isSource: false,
                  isRunning: isRunning,
                  useSsh: destinationSsh,
                  onSshChanged: (value) =>
                      setState(() => destinationSsh = value),
                  useAlias: destinationAlias,
                  onAliasChanged: (value) =>
                      setState(() => destinationAlias = value),
                  aliasController: destinationAliasController,
                  usernameController: destinationUsernameController,
                  hostController: destinationHostController,
                  portController: destinationPortController,
                  pathController: destinationController,
                  onBrowseFolder: () => _pickFolder(source: false),
                );

                final swapButton = Tooltip(
                  message: 'Swap source and destination',
                  child: Material(
                    color: colors.surfaceElevated,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: isRunning ? null : _swapEndpoints,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.borderHighlight),
                          boxShadow: [
                            BoxShadow(
                              color: colors.controlShadow,
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          sideBySideEndpoints
                              ? Icons.swap_horiz_rounded
                              : Icons.swap_vert_rounded,
                          size: 19,
                          color: isRunning ? colors.textMuted : colors.accent,
                        ),
                      ),
                    ),
                  ),
                );

                return SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          availableWidth < 600 ? 16 : 28,
                          22,
                          availableWidth < 600 ? 16 : 28,
                          32,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FrsyncHeader(
                              status: status,
                              showLinuxMemory: Platform.isLinux,
                              dirty: dirty,
                              writeback: writeback,
                              memoryError: memoryError,
                              isDark: isDark,
                              onToggleTheme: widget.onToggleTheme,
                            ),
                            const SizedBox(height: 22),
                            if (sideBySideEndpoints)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: sourceCard),
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 10,
                                      right: 10,
                                      top: 66,
                                    ),
                                    child: swapButton,
                                  ),
                                  Expanded(child: destinationCard),
                                ],
                              )
                            else
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  sourceCard,
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Center(child: swapButton),
                                  ),
                                  destinationCard,
                                ],
                              ),
                            const SizedBox(height: 16),
                            TransferOptionsPanel(
                              options: _optionDescriptors(),
                              activeCount: _currentConfig().activeOptionCount,
                              isRunning: isRunning,
                              onApplyBackupPreset: _applyBackupPreset,
                              onApplyMirrorPreset: _applyMirrorPreset,
                              onResetDefaults: _resetDefaults,
                            ),
                            const SizedBox(height: 16),
                            ListenableBuilder(
                              listenable: _inputListenable,
                              builder: (context, _) {
                                final config = _currentConfig();
                                return CommandActionBar(
                                  commandPreview: config.formatCommandPreview(),
                                  isRunning: isRunning,
                                  dryRun: dryRun,
                                  deleteFiles: deleteFiles,
                                  progress: progress,
                                  onRun: _runRsync,
                                  onStop: _stopRsync,
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            OutputConsolePanel(
                              output: output,
                              expanded: outputExpanded,
                              isRunning: isRunning,
                              onToggleExpanded: () => setState(
                                () => outputExpanded = !outputExpanded,
                              ),
                              onClear: () => setState(() {
                                output = '';
                                status = TransferStatus.ready;
                                progress = null;
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
