import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunday_madness_official/features/import/data/supabase/supabase_season_import_repository.dart';
import 'package:sunday_madness_official/features/import/domain/repositories/season_import_repository.dart';

final seasonImportRepositoryProvider = Provider<SeasonImportRepository>((ref) {
  return SupabaseSeasonImportRepository();
});
