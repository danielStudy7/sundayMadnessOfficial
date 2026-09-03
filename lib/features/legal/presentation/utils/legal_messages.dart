import 'package:sunday_madness_official/features/legal/domain/repositories/data_export_repository.dart';

abstract final class LegalMessages {
  static String forExportFailure(DataExportFailure failure) {
    return switch (failure.messageKey) {
      'notAuthenticated' =>
        'Bitte melde dich an, um deine Daten zu exportieren.',
      _ => 'Der Export ist fehlgeschlagen. Bitte versuche es später erneut.',
    };
  }
}
