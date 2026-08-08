// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'pickem_pick.freezed.dart';
part 'pickem_pick.g.dart';

@freezed
abstract class PickemPick with _$PickemPick {
  const factory PickemPick({
    required String id,
    required String matchup_id,
    required String manager_id,
    required String predicted_winner_id,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _PickemPick;

  factory PickemPick.fromJson(Map<String, dynamic> json) =>
      _$PickemPickFromJson(json);
}
