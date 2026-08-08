// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'league.freezed.dart';
part 'league.g.dart';

@freezed
abstract class League with _$League {
  const factory League({
    required String id,
    required String name,
    required String platform,
    String? external_id,
    String? created_by,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _League;

  factory League.fromJson(Map<String, dynamic> json) => _$LeagueFromJson(json);
}
