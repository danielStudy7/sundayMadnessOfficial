import 'package:sunday_madness_official/features/legal/domain/repositories/data_export_repository.dart';

class FakeDataExportRepository implements DataExportRepository {
  FakeDataExportRepository({this.failure});

  final DataExportFailure? failure;

  int callCount = 0;

  @override
  Future<String> exportMyDataAsJson() async {
    callCount++;
    final failure = this.failure;
    if (failure != null) {
      throw failure;
    }
    return '{\n  "export_version": 1\n}';
  }
}
