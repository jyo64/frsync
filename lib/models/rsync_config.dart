/// Endpoint configuration for either the rsync source or destination.
class RsyncEndpointConfig {
  const RsyncEndpointConfig({
    required this.path,
    required this.useSsh,
    required this.useAlias,
    required this.alias,
    required this.username,
    required this.host,
    required this.port,
  });

  final String path;
  final bool useSsh;
  final bool useAlias;
  final String alias;
  final String username;
  final String host;
  final String port;

  List<String> splitPaths() {
    return path
        .split(',')
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList();
  }
}

/// Complete configuration for an rsync invocation.
class RsyncConfig {
  const RsyncConfig({
    required this.source,
    required this.destination,
    required this.archive,
    required this.verbose,
    required this.deleteFiles,
    required this.dryRun,
    required this.showProgress,
    required this.recursive,
    required this.fsync,
  });

  final RsyncEndpointConfig source;
  final RsyncEndpointConfig destination;
  final bool archive;
  final bool verbose;
  final bool deleteFiles;
  final bool dryRun;
  final bool showProgress;
  final bool recursive;
  final bool fsync;

  int get activeOptionCount => [
    archive,
    verbose,
    deleteFiles,
    dryRun,
    showProgress,
    recursive,
    fsync,
  ].where((enabled) => enabled).length;

  String? validate() {
    if (source.splitPaths().isEmpty || destination.path.trim().isEmpty) {
      return 'Please enter both source and destination paths';
    }
    if (source.useSsh && source.useAlias && source.alias.trim().isEmpty) {
      return 'Please enter SSH alias for source';
    }
    if (source.useSsh &&
        !source.useAlias &&
        (source.username.trim().isEmpty || source.host.trim().isEmpty)) {
      return 'Please enter SSH username and host for source';
    }
    if (destination.useSsh &&
        destination.useAlias &&
        destination.alias.trim().isEmpty) {
      return 'Please enter SSH alias for destination';
    }
    if (destination.useSsh &&
        !destination.useAlias &&
        (destination.username.trim().isEmpty ||
            destination.host.trim().isEmpty)) {
      return 'Please enter SSH username and host for destination';
    }
    return null;
  }

  List<String> buildArguments() {
    final arguments = <String>[];
    if (archive) arguments.add('--archive');
    if (verbose) arguments.add('--verbose');
    if (deleteFiles) arguments.add('--delete');
    if (dryRun) arguments.add('--dry-run');
    if (showProgress) arguments.addAll(['--progress', '--info=progress2']);
    if (recursive) arguments.add('--recursive');
    if (fsync) arguments.add('--fsync');

    final sourcePaths = source.splitPaths();
    if (source.useSsh) {
      if (source.useAlias) {
        final alias = source.alias.trim();
        for (final path in sourcePaths) {
          arguments.add('$alias:$path');
        }
      } else {
        final username = source.username.trim();
        final host = source.host.trim();
        final port = int.tryParse(source.port.trim());
        arguments.add('-e');
        arguments.add(
          port == null ? 'ssh -l $username' : 'ssh -p $port -l $username',
        );
        for (final path in sourcePaths) {
          arguments.add('$host:$path');
        }
      }
    } else {
      arguments.addAll(sourcePaths);
    }

    final destPath = destination.path.trim();
    if (destination.useSsh) {
      if (destination.useAlias) {
        final alias = destination.alias.trim();
        arguments.add('$alias:$destPath');
      } else {
        final username = destination.username.trim();
        final host = destination.host.trim();
        final port = int.tryParse(destination.port.trim());
        arguments.add('-e');
        arguments.add(
          port == null ? 'ssh -l $username' : 'ssh -p $port -l $username',
        );
        arguments.add('$host:$destPath');
      }
    } else {
      arguments.add(destPath);
    }

    return arguments;
  }

  String formatCommandPreview() {
    final args = buildArguments().map(_shellQuoteIfNeeded);
    return ['rsync', ...args].join(' ');
  }

  static String _shellQuoteIfNeeded(String arg) {
    if (arg.isEmpty) return "''";
    if (RegExp(r'^[a-zA-Z0-9_./:@=+-]+$').hasMatch(arg)) {
      return arg;
    }
    final escaped = arg.replaceAll("'", "'\\''");
    return "'$escaped'";
  }
}

/// Visual tone for an rsync option toggle card.
enum RsyncOptionTone { standard, info, caution }

/// Descriptor for an rsync transfer option shown in the options grid.
class RsyncOptionDescriptor {
  const RsyncOptionDescriptor({
    required this.label,
    required this.flag,
    required this.description,
    required this.value,
    required this.onChanged,
    this.tone = RsyncOptionTone.standard,
  });

  final String label;
  final String flag;
  final String description;
  final bool value;
  final ValueSetter<bool> onChanged;
  final RsyncOptionTone tone;
}

typedef ValueSetter<T> = void Function(T value);
