import 'package:sunday_madness_official/features/leagues/domain/entities/league_platform.dart';

class League {
  const League({
    required this.id,
    required this.name,
    required this.platform,
    this.externalId,
    this.createdBy,
    this.createdAt,
  });

  final String id;
  final String name;
  final LeaguePlatform platform;

  /// ID der Liga auf der Quellplattform, z. B. die Sleeper `league_id`.
  final String? externalId;
  final String? createdBy;
  final DateTime? createdAt;
}
