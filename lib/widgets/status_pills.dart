// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme.dart';

/// Overall execution phase displayed in the header status pill.
enum TransferStatus { ready, running, succeeded, failed }

/// Top application header with branding, Linux memory telemetry, live status, and theme toggle.
class FrsyncHeader extends StatelessWidget {
  const FrsyncHeader({
    super.key,
    required this.status,
    required this.showLinuxMemory,
    required this.dirty,
    required this.writeback,
    required this.memoryError,
    this.isDark = true,
    this.onToggleTheme,
  });

  final TransferStatus status;
  final bool showLinuxMemory;
  final String dirty;
  final String writeback;
  final String? memoryError;
  final bool isDark;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);

    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F5F7),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colors.borderHighlight.withValues(alpha: 0.8),
            ),
            boxShadow: [
              BoxShadow(
                color: colors.accent.withValues(alpha: 0.14),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Transform.scale(
            scale: 1.55,
            child: Image.asset('assets/Logo.jpg', fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 14),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Frsync',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.6,
                      color: colors.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceElevated,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: colors.border),
                    ),
                    child: Text(
                      'rsync GUI',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textSecondary,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                'Fast, flexible local & remote file synchronization',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  color: colors.textMuted,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final themeToggle = _ThemeToggleButton(
      isDark: isDark,
      onToggle: onToggleTheme,
    );

    final telemetry = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (showLinuxMemory) ...[
          _TelemetryChip(
            icon: Icons.memory_rounded,
            label: 'Dirty',
            value: dirty.isEmpty ? 'Reading...' : dirty,
          ),
          _TelemetryChip(
            icon: Icons.sync_alt_rounded,
            label: 'Writeback',
            value: writeback.isEmpty ? 'Reading...' : writeback,
          ),
        ],
        _StatusPill(status: status),
        themeToggle,
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 740;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (narrow) ...[
              Row(
                children: [
                  Expanded(child: brand),
                  const SizedBox(width: 10),
                  _StatusPill(status: status),
                  const SizedBox(width: 8),
                  themeToggle,
                ],
              ),
              if (showLinuxMemory) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _TelemetryChip(
                      icon: Icons.memory_rounded,
                      label: 'Dirty',
                      value: dirty.isEmpty ? 'Reading...' : dirty,
                    ),
                    _TelemetryChip(
                      icon: Icons.sync_alt_rounded,
                      label: 'Writeback',
                      value: writeback.isEmpty ? 'Reading...' : writeback,
                    ),
                  ],
                ),
              ],
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: brand),
                  const SizedBox(width: 16),
                  telemetry,
                ],
              ),
            if (memoryError != null) ...[
              const SizedBox(height: 8),
              Text(
                memoryError!,
                style: TextStyle(fontSize: 12, color: colors.coral),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton({required this.isDark, required this.onToggle});

  final bool isDark;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);
    final tooltip = isDark ? 'Switch to light mode' : 'Switch to dark mode';

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            key: const Key('theme-toggle'),
            borderRadius: BorderRadius.circular(10),
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 32,
              height: 30,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border),
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => RotationTransition(
                    turns: Tween<double>(
                      begin: 0.75,
                      end: 1.0,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    key: ValueKey(isDark),
                    size: 16,
                    color: isDark ? colors.amber : colors.sky,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TelemetryChip extends StatelessWidget {
  const _TelemetryChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.accent),
          const SizedBox(width: 6),
          Text(
            '$label:',
            style: TextStyle(
              color: colors.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 11.5,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            value,
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final TransferStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);

    final (label, color, icon) = switch (status) {
      TransferStatus.ready => (
        'Ready',
        colors.textSecondary,
        Icons.check_circle_outline_rounded,
      ),
      TransferStatus.running => ('Running', colors.accent, Icons.sync_rounded),
      TransferStatus.succeeded => (
        'Completed',
        colors.accent,
        Icons.task_alt_rounded,
      ),
      TransferStatus.failed => (
        'Failed',
        colors.coral,
        Icons.error_outline_rounded,
      ),
    };

    final active = status != TransferStatus.ready;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.14) : colors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active ? color.withValues(alpha: 0.5) : colors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status == TransferStatus.running)
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            )
          else
            Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? color : colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
