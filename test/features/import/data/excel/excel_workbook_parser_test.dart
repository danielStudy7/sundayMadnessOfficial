import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunday_madness_official/features/import/data/excel/excel_workbook_parser.dart';

void main() {
  test('parseWorkbook liest Privat2.xlsx', () {
    final file = File('Privat2.xlsx');
    expect(file.existsSync(), isTrue, reason: 'Privat2.xlsx muss im Repo liegen');

    final data = parseWorkbook(file.readAsBytesSync());

    expect(data.seasons, isNotEmpty);
    expect(data.managers, isNotEmpty);
    expect(data.seasons.first.year, lessThanOrEqualTo(data.seasons.last.year));
    expect(data.seasons.first.entries, isNotEmpty);
  });
}
