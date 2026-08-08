// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'trophy_room.freezed.dart';
part 'trophy_room.g.dart';

@freezed
abstract class TrophyRoom with _$TrophyRoom {
  const factory TrophyRoom({
    required String manager_id,
    required String display_name,
    @NumIntConverter() required int championships,
    @NumIntConverter() required int runner_ups,
    @NumIntConverter() required int toilet_bowls,
    @NumIntConverter() required int regular_season_titles,
  }) = _TrophyRoom;

  factory TrophyRoom.fromJson(Map<String, dynamic> json) =>
      _$TrophyRoomFromJson(json);
}
