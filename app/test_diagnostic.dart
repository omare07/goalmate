import 'dart:io';

void main() async {
  final result = await Process.run('C:\\flutter\\bin\\flutter.bat', ['test', 'test/widget_test.dart']);
  print('Exit code: ${result.exitCode}');
  print('STDOUT:');
  print(result.stdout);
  print('STDERR:');
  print(result.stderr);
}
