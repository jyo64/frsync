// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme.dart';
import 'surface_card.dart';

/// Card configuring either the source or destination path and optional SSH settings.
class EndpointCard extends StatelessWidget {
  const EndpointCard({
    super.key,
    required this.title,
    required this.isSource,
    required this.isRunning,
    required this.useSsh,
    required this.onSshChanged,
    required this.useAlias,
    required this.onAliasChanged,
    required this.aliasController,
    required this.usernameController,
    required this.hostController,
    required this.portController,
    required this.pathController,
    required this.onBrowseFolder,
    this.onChooseFiles,
  });

  final String title;
  final bool isSource;
  final bool isRunning;
  final bool useSsh;
  final ValueChanged<bool> onSshChanged;
  final bool useAlias;
  final ValueChanged<bool> onAliasChanged;
  final TextEditingController aliasController;
  final TextEditingController usernameController;
  final TextEditingController hostController;
  final TextEditingController portController;
  final TextEditingController pathController;
  final VoidCallback onBrowseFolder;
  final VoidCallback? onChooseFiles;

  @override
  Widget build(BuildContext context) {
    final colors = FrsyncColors.of(context);
    final badgeColor = useSsh ? colors.sky : colors.accent;

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 430;
        return SurfaceCard(
          borderColor: useSsh
              ? colors.sky.withValues(alpha: 0.35)
              : colors.border,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Icon(
                      useSsh
                          ? (isSource
                                ? Icons.cloud_upload_outlined
                                : Icons.cloud_download_outlined)
                          : (isSource
                                ? Icons.upload_rounded
                                : Icons.download_rounded),
                      color: badgeColor,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 1),
                        Text(
                          useSsh ? 'Remote over SSH' : 'Local filesystem',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: useSsh
                                ? colors.sky.withValues(alpha: 0.9)
                                : colors.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SegmentedPillSwitch(
                    firstLabel: 'Local',
                    secondLabel: 'SSH',
                    firstIcon: Icons.computer_rounded,
                    secondIcon: Icons.lan_outlined,
                    secondSelected: useSsh,
                    enabled: !isRunning,
                    activeColor: colors.sky,
                    onChanged: onSshChanged,
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: useSsh
                    ? Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.sky.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colors.sky.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.key_rounded,
                                          size: 14,
                                          color: colors.sky,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'SSH Connection',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    SegmentedPillSwitch(
                                      firstLabel: 'Direct',
                                      secondLabel: 'Alias',
                                      secondSelected: useAlias,
                                      enabled: !isRunning,
                                      activeColor: colors.sky,
                                      onChanged: onAliasChanged,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                child: useAlias
                                    ? TextField(
                                        key: const ValueKey('ssh-alias'),
                                        controller: aliasController,
                                        enabled: !isRunning,
                                        style: TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 13,
                                          color: colors.textPrimary,
                                        ),
                                        decoration: const InputDecoration(
                                          labelText: 'SSH alias',
                                          hintText: 'e.g. prod-box (from ~/.ssh/config)',
                                          prefixIcon: Icon(
                                            Icons.alternate_email_rounded,
                                            size: 18,
                                          ),
                                        ),
                                      )
                                    : Column(
                                        key: const ValueKey('ssh-direct'),
                                        children: [
                                          if (narrow) ...[
                                            TextField(
                                              controller: usernameController,
                                              enabled: !isRunning,
                                              style: TextStyle(
                                                color: colors.textPrimary,
                                                fontSize: 13,
                                              ),
                                              decoration: const InputDecoration(
                                                labelText: 'Username',
                                                hintText: 'ubuntu',
                                                prefixIcon: Icon(
                                                  Icons.person_outline_rounded,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            TextField(
                                              controller: hostController,
                                              enabled: !isRunning,
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 13,
                                                color: colors.textPrimary,
                                              ),
                                              decoration: const InputDecoration(
                                                labelText: 'Host',
                                                hintText: '192.168.1.50',
                                                prefixIcon: Icon(
                                                  Icons.dns_outlined,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            TextField(
                                              controller: portController,
                                              enabled: !isRunning,
                                              keyboardType:
                                                  TextInputType.number,
                                              style: TextStyle(
                                                fontFamily: 'monospace',
                                                fontSize: 13,
                                                color: colors.textPrimary,
                                              ),
                                              decoration: const InputDecoration(
                                                labelText: 'Port',
                                                hintText: '22',
                                                prefixIcon: Icon(
                                                  Icons
                                                      .settings_ethernet_rounded,
                                                  size: 18,
                                                ),
                                              ),
                                            ),
                                          ] else
                                            Row(
                                              children: [
                                                Expanded(
                                                  flex: 4,
                                                  child: TextField(
                                                    controller:
                                                        usernameController,
                                                    enabled: !isRunning,
                                                    style: TextStyle(
                                                      color: colors.textPrimary,
                                                      fontSize: 13,
                                                    ),
                                                    decoration:
                                                        const InputDecoration(
                                                          labelText: 'Username',
                                                          hintText: 'ubuntu',
                                                          prefixIcon: Icon(
                                                            Icons
                                                                .person_outline_rounded,
                                                            size: 18,
                                                          ),
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  flex: 5,
                                                  child: TextField(
                                                    controller: hostController,
                                                    enabled: !isRunning,
                                                    style: TextStyle(
                                                      fontFamily: 'monospace',
                                                      fontSize: 13,
                                                      color: colors.textPrimary,
                                                    ),
                                                    decoration:
                                                        const InputDecoration(
                                                          labelText: 'Host',
                                                          hintText:
                                                              '192.168.1.50',
                                                          prefixIcon: Icon(
                                                            Icons.dns_outlined,
                                                            size: 18,
                                                          ),
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                SizedBox(
                                                  width: 96,
                                                  child: TextField(
                                                    controller: portController,
                                                    enabled: !isRunning,
                                                    keyboardType:
                                                        TextInputType.number,
                                                    style: TextStyle(
                                                      fontFamily: 'monospace',
                                                      fontSize: 13,
                                                      color: colors.textPrimary,
                                                    ),
                                                    decoration:
                                                        const InputDecoration(
                                                          labelText: 'Port',
                                                          hintText: '22',
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 14),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: pathController,
                builder: (context, value, _) {
                  final hasText = value.text.isNotEmpty;
                  final multiCount = isSource
                      ? value.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .length
                      : 0;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: pathController,
                        enabled: !isRunning,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 13,
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          labelText: isSource
                              ? 'Source path'
                              : 'Destination path',
                          hintText: isSource
                              ? '/path/to/source (comma-separate multiple)'
                              : '/path/to/destination/',
                          prefixIcon: Icon(
                            isSource
                                ? Icons.folder_open_rounded
                                : Icons.folder_rounded,
                            size: 19,
                          ),
                          suffixIcon: hasText && !isRunning
                              ? IconButton(
                                  tooltip: 'Clear path',
                                  onPressed: pathController.clear,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    size: 17,
                                    color: colors.textMuted,
                                  ),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: isRunning ? null : onBrowseFolder,
                                  icon: const Icon(
                                    Icons.folder_open_rounded,
                                    size: 16,
                                  ),
                                  label: const Text('Browse folder'),
                                ),
                                if (isSource && onChooseFiles != null)
                                  OutlinedButton.icon(
                                    onPressed: isRunning ? null : onChooseFiles,
                                    icon: const Icon(
                                      Icons.description_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Choose files'),
                                  ),
                              ],
                            ),
                          ),
                          if (isSource && multiCount > 1)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.accent.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: colors.accent.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                '$multiCount items',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: colors.accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
