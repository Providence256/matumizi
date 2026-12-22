// Bumps `version:` in pubspec.yaml before a store upload (see README, Release).
//
//   dart run tool/bump_version.dart build   # 1.2.3+7 -> 1.2.3+8
//   dart run tool/bump_version.dart patch   # 1.2.3+7 -> 1.2.4+8
//   dart run tool/bump_version.dart minor   # 1.2.3+7 -> 1.3.0+8
//   dart run tool/bump_version.dart major   # 1.2.3+7 -> 2.0.0+8
//
// The build number always goes up by one, whatever the part: Google Play and
// the App Store refuse a build number they have already received.
import 'dart:io';

const _parts = ['build', 'patch', 'minor', 'major'];

void main(List<String> args) {
  if (args.length != 1 || !_parts.contains(args.single)) {
    stderr.writeln(
      'Usage: dart run tool/bump_version.dart ${_parts.join('|')}',
    );
    exit(64);
  }
  final pubspec = File('pubspec.yaml');
  final text = pubspec.readAsStringSync();
  final line = RegExp(
    r'^version: (\d+)\.(\d+)\.(\d+)\+(\d+)$',
    multiLine: true,
  );
  final match = line.firstMatch(text);
  if (match == null) {
    stderr.writeln('pubspec.yaml: no "version: x.y.z+build" line.');
    exit(1);
  }
  final old = match.group(0)!.substring('version: '.length);
  var [major, minor, patch, build] = [
    for (var i = 1; i <= 4; i++) int.parse(match.group(i)!),
  ];
  switch (args.single) {
    case 'major':
      (major, minor, patch) = (major + 1, 0, 0);
    case 'minor':
      (minor, patch) = (minor + 1, 0);
    case 'patch':
      patch++;
  }
  build++;
  final next = '$major.$minor.$patch+$build';
  pubspec.writeAsStringSync(
    text.replaceRange(match.start, match.end, 'version: $next'),
  );
  stdout.writeln('$old -> $next');
}
