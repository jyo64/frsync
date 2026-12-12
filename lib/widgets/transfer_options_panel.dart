// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/rsync_config.dart';
import '../theme.dart';
import 'surface_card.dart';

/// Card displaying rsync transfer flags with descriptions, flag badges, and quick presets.
class TransferOptionsPanel extends StatelessWidget {
  const TransferOptionsPanel({
    super.key,
    required this.options,
    required this.activeCount,
    required this.isRunning,
    required this.onApplyBackupPreset,
    required this.onApplyMirrorPreset,
    required this.onResetDefaults,
  });

  final List<RsyncOptionDescriptor> options;
  final int activeCount;
  final bool isRunning;
  final VoidCallback onApplyBackupPreset;
  final VoidCallback onApplyMirrorPreset;
  final VoidCallback onResetDefaults;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: colors.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        size: 17,
                        color: colors.accent,
                      ),
                    ),
                    Text(
                      'Transfer options',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceInset,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: colors.border),
                      ),
                      child: Text(
                        '$activeCount active',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.textSecondary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _PresetChip(
                      label: 'Backup',
                      tooltip: 'Archive, verbose, recursive, progress',
                      onTap: isRunning ? null : onApplyBackupPreset,
                    ),
                    _PresetChip(
                      label: 'Mirror',
                      tooltip:
                          'Backup preset + delete extraneous destination files',
                      onTap: isRunning ? null : onApplyMirrorPreset,
                    ),
                    _PresetChip(
                      label: 'Reset',
                      tooltip: 'Restore default options',
                      onTap: isRunning ? null : onResetDefaults,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 740
                  ? 3
                  : width >= 460
                  ? 2
                  : 1;
              const spacing = 10.0;
              final itemWidth = (width - spacing * (columns - 1)) / columns;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final option in options)
                    SizedBox(
                      width: itemWidth,
                      child: _OptionTile(
                        descriptor: option,
                        enabled: !isRunning,
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.tooltip,
    required this.onTap,
  });

  final String label;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surfaceInset,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: onTap == null ? colors.textMuted : colors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.descriptor, required this.enabled});

  final RsyncOptionDescriptor descriptor;
  final bool enabled;

  Color _toneColor(FrsyncColors colors) {
    return switch (descriptor.tone) {
      RsyncOptionTone.standard => colors.accent,
      RsyncOptionTone.info => colors.sky,
      RsyncOptionTone.caution => colors.amber,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);
    final selected = descriptor.value;
    final activeColor = _toneColor(colors);

    return Material(
      color: selected
          ? activeColor.withValues(alpha: 0.10)
          : colors.surfaceInset,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? () => descriptor.onChanged(!selected) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? activeColor.withValues(alpha: 0.5)
                  : colors.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: selected ? activeColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: selected ? activeColor : colors.borderHighlight,
                      width: 1.5,
                    ),
                  ),
                  child: selected
                      ? Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: colors.accentForeground,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            descriptor.label,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: selected
                                  ? colors.textPrimary
                                  : colors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? activeColor.withValues(alpha: 0.16)
                                : colors.surface,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: selected
                                  ? activeColor.withValues(alpha: 0.35)
                                  : colors.borderSubtle,
                            ),
                          ),
                          child: Text(
                            descriptor.flag,
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: selected ? activeColor : colors.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      descriptor.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: colors.textMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
