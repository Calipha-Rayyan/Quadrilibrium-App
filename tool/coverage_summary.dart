import 'dart:io';

class FileCoverage {
  FileCoverage(this.path);

  final String path;
  int linesFound = 0;
  int linesHit = 0;
  final List<int> missed = [];

  double get percent => linesFound == 0 ? 100 : linesHit * 100 / linesFound;
}

void main(List<String> arguments) {
  final path = arguments.isEmpty ? 'coverage/lcov.info' : arguments.first;
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Coverage file not found: $path');
    stderr.writeln('Run `flutter test --coverage` first.');
    exitCode = 2;
    return;
  }

  final reports = <String, FileCoverage>{};
  FileCoverage? current;
  for (final line in file.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final sourcePath = line.substring(3).trim();
      current = reports.putIfAbsent(sourcePath, () => FileCoverage(sourcePath));
    } else if (line.startsWith('DA:') && current != null) {
      final fields = line.substring(3).split(',');
      if (fields.length < 2) continue;
      final lineNumber = int.tryParse(fields[0]);
      final hitCount = int.tryParse(fields[1]);
      if (lineNumber == null || hitCount == null) continue;
      current.linesFound++;
      if (hitCount > 0) {
        current.linesHit++;
      } else {
        current.missed.add(lineNumber);
      }
    } else if (line == 'end_of_record') {
      current = null;
    }
  }

  final sorted = reports.values.toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  if (sorted.isEmpty) {
    stdout.writeln('No source line records were found in $path.');
    exitCode = 1;
    return;
  }

  final totalLines = sorted.fold<int>(0, (sum, item) => sum + item.linesFound);
  final totalHit = sorted.fold<int>(0, (sum, item) => sum + item.linesHit);
  stdout.writeln('Line coverage by source file');
  stdout.writeln('-----------------------------');
  for (final item in sorted) {
    final missed = item.missed.isEmpty
        ? '-'
        : item.missed.take(20).join(',') +
            (item.missed.length > 20 ? ',...' : '');
    stdout.writeln(
      '${item.percent.toStringAsFixed(1).padLeft(5)}%  '
      '${item.linesHit}/${item.linesFound}  ${item.path}',
    );
    if (item.missed.isNotEmpty) stdout.writeln('       not hit: $missed');
  }
  final overall = totalLines == 0 ? 100.0 : totalHit * 100 / totalLines;
  stdout.writeln('-----------------------------');
  stdout.writeln(
    'TOTAL ${overall.toStringAsFixed(1)}%  $totalHit/$totalLines lines',
  );
}
