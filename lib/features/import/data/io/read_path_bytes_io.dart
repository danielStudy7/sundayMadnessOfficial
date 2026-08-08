import 'dart:io';

Future<List<int>> readPathBytes(String path) {
  return File(path).readAsBytes();
}
