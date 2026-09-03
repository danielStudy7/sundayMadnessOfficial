import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/legal/data/supabase/supabase_data_export_repository.dart';
import 'package:sunday_madness_official/features/legal/domain/repositories/data_export_repository.dart';

final dataExportRepositoryProvider = Provider<DataExportRepository>((ref) {
  return SupabaseDataExportRepository();
});
