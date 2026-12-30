// Asset audit: fails on external asset or font links in lib/ and pubspec.yaml.
import 'dart:io';

const _allowedFiles = ['lib/core/config/app_config.dart'];

void main() {
  final violations = <String>[];
  final files = <File>[
    File('pubspec.yaml'),
    ...Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart')),
  ];

  final banned = <RegExp>[
    RegExp(r'Image\.network'),
    RegExp(r'NetworkImage'),
    RegExp(r'google_fonts'),
    RegExp(r'url_launcher'),
  ];

  for (final file in files) {
    final path = file.path.replaceAll('\\', '/');
    final lines = file.readAsLinesSync();
    final isAllowed = _allowedFiles.contains(path);
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i];
      final trimmed = raw.trim();
      if (trimmed.startsWith('//')) continue;
      final line = raw.replaceAll(RegExp(r'//.*$'), '');
      for (final re in banned) {
        if (re.hasMatch(line)) {
          violations.add('$path:${i + 1}: banned pattern ${re.pattern}');
        }
      }
      final hasLink = line.contains('http://') || line.contains('https://');
      if (hasLink && !isAllowed && !trimmed.startsWith('///')) {
        violations.add('$path:${i + 1}: external link "$line"');
      }
    }
  }

  if (violations.isEmpty) {
    stdout.writeln('asset_audit: PASS (${files.length} files scanned)');
    exit(0);
  }
  for (final v in violations) {
    stderr.writeln('asset_audit: FAIL $v');
  }
  exit(1);
}
