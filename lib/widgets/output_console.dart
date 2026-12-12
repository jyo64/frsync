// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import 'surface_card.dart';

/// Displays the live rsync command preview alongside the Run / Stop action button.
class CommandActionBar extends StatefulWidget {
  const CommandActionBar({
    super.key,
    required this.commandPreview,
    required this.isRunning,
    required this.dryRun,
    required this.deleteFiles,
    required this.progress,
    required this.onRun,
    required this.onStop,
  });

  final String commandPreview;
  final bool isRunning;
  final bool dryRun;
  final bool deleteFiles;
  final double? progress;
  final VoidCallback onRun;
  final VoidCallback onStop;

  @override
  State<CommandActionBar> createState() => _CommandActionBarState();
}

class _CommandActionBarState extends State<CommandActionBar> {
  bool _copied = false;

  Future<void> _copyCommand() async {
    await Clipboard.setData(ClipboardData(text: widget.commandPreview));
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 600;

        final commandBox = Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: colors.terminalBg,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Text(
                r'$',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SelectableText(
                    widget.commandPreview,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: _copied ? 'Copied!' : 'Copy command',
                visualDensity: VisualDensity.compact,
                onPressed: _copyCommand,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 160),
                  child: Icon(
                    _copied ? Icons.check_rounded : Icons.content_copy_rounded,
                    key: ValueKey(_copied),
                    size: 16,
                    color: _copied ? colors.accent : colors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        );

        final actionButton = widget.isRunning
            ? FilledButton.icon(
                onPressed: widget.onStop,
                style: FilledButton.styleFrom(
                  minimumSize: Size(narrow ? double.infinity : 176, 48),
                  backgroundColor: colors.coral.withValues(alpha: 0.16),
                  foregroundColor: colors.coral,
                  side: BorderSide(color: colors.coral.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.stop_rounded, size: 20),
                label: const Text(
                  'Stop transfer',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: widget.dryRun
                        ? [colors.dryRunGradientStart, colors.dryRunGradientEnd]
                        : [colors.runGradientStart, colors.runGradientEnd],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: (widget.dryRun ? colors.sky : colors.accent)
                          .withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: FilledButton.icon(
                  onPressed: widget.onRun,
                  style: FilledButton.styleFrom(
                    minimumSize: Size(narrow ? double.infinity : 176, 48),
                    backgroundColor: Colors.transparent,
                    foregroundColor: colors.accentForeground,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    widget.dryRun
                        ? Icons.science_outlined
                        : Icons.play_arrow_rounded,
                    size: 21,
                  ),
                  label: const Text(
                    'Run rsync',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              );

        return SurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(Icons.code_rounded, size: 16, color: colors.textMuted),
                  const SizedBox(width: 6),
                  Text(
                    'Command preview',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (widget.dryRun)
                    _NoticePill(
                      label: 'Dry Run',
                      color: colors.sky,
                      icon: Icons.science_outlined,
                    ),
                  if (widget.deleteFiles && !widget.dryRun) ...[
                    if (widget.dryRun) const SizedBox(width: 6),
                    _NoticePill(
                      label: 'Delete enabled',
                      color: colors.amber,
                      icon: Icons.warning_amber_rounded,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              if (narrow) ...[
                commandBox,
                const SizedBox(height: 12),
                actionButton,
              ] else
                Row(
                  children: [
                    Expanded(child: commandBox),
                    const SizedBox(width: 12),
                    actionButton,
                  ],
                ),
              if (widget.isRunning) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: widget.progress,
                    minHeight: 5,
                    backgroundColor: colors.surfaceInset,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _NoticePill extends StatelessWidget {
  const _NoticePill({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

/// Collapsible, auto-scrolling monospace console showing rsync output.
class OutputConsolePanel extends StatefulWidget {
  const OutputConsolePanel({
    super.key,
    required this.output,
    required this.expanded,
    required this.isRunning,
    required this.onToggleExpanded,
    required this.onClear,
  });

  final String output;
  final bool expanded;
  final bool isRunning;
  final VoidCallback onToggleExpanded;
  final VoidCallback onClear;

  @override
  State<OutputConsolePanel> createState() => _OutputConsolePanelState();
}

class _OutputConsolePanelState extends State<OutputConsolePanel> {
  final ScrollController _scrollController = ScrollController();
  bool _copied = false;

  @override
  void didUpdateWidget(covariant OutputConsolePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.output != oldWidget.output && widget.expanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _copyOutput() async {
    if (widget.output.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.output));
    if (!mounted) return;
    setState(() => _copied = true);
    Future<void>.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);
    final lineCount = widget.output.isEmpty
        ? 0
        : widget.output.trimRight().split('\n').length;

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: widget.onToggleExpanded,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.terminal_rounded, size: 18, color: colors.accent),
                  const SizedBox(width: 9),
                  Text(
                    'Output',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (lineCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceInset,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: colors.border),
                      ),
                      child: Text(
                        '$lineCount ${lineCount == 1 ? 'line' : 'lines'}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (widget.output.isNotEmpty) ...[
                    IconButton(
                      tooltip: _copied ? 'Copied!' : 'Copy output',
                      visualDensity: VisualDensity.compact,
                      onPressed: _copyOutput,
                      icon: Icon(
                        _copied
                            ? Icons.check_rounded
                            : Icons.content_copy_rounded,
                        size: 16,
                        color: _copied ? colors.accent : colors.textSecondary,
                      ),
                    ),
                    if (!widget.isRunning)
                      IconButton(
                        tooltip: 'Clear output',
                        visualDensity: VisualDensity.compact,
                        onPressed: widget.onClear,
                        icon: Icon(
                          Icons.delete_sweep_outlined,
                          size: 17,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                  Icon(
                    widget.expanded
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                    color: colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: widget.expanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 4),
                    child: Container(
                      height: 280,
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.terminalBg,
                        border: Border.all(color: colors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: widget.output.isEmpty
                          ? Center(
                              child: Text(
                                'Click "Run rsync" to start a transfer and stream output here.',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12.5,
                                  color: colors.textMuted,
                                ),
                              ),
                            )
                          : Scrollbar(
                              controller: _scrollController,
                              thumbVisibility: true,
                              child: SingleChildScrollView(
                                controller: _scrollController,
                                child: SelectableText.rich(
                                  _highlightOutput(widget.output, colors),
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12.5,
                                    height: 1.5,
                                    color: colors.terminalText,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  TextSpan _highlightOutput(String text, FrsyncColors colors) {
    final lines = text.split('\n');
    return TextSpan(
      children: [
        for (var i = 0; i < lines.length; i++) ...[
          TextSpan(
            text: i < lines.length - 1 ? '${lines[i]}\n' : lines[i],
            style: _lineStyle(lines[i], colors),
          ),
        ],
      ],
    );
  }

  TextStyle? _lineStyle(String line, FrsyncColors colors) {
    if (line.startsWith('ERROR:') || line.contains('❌')) {
      return TextStyle(color: colors.coral);
    }
    if (line.contains('✅')) {
      return TextStyle(color: colors.accent, fontWeight: FontWeight.w600);
    }
    if (line.startsWith(r'$ rsync ')) {
      return TextStyle(color: colors.sky, fontWeight: FontWeight.w600);
    }
    return null;
  }
}
