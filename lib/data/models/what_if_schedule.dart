// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sunday_madness_official/data/models/json_converters.dart';

part 'what_if_schedule.freezed.dart';
part 'what_if_schedule.g.dart';

@freezed
abstract class WhatIfSchedule with _$WhatIfSchedule {
  const factory WhatIfSchedule({
    required String season_id,
    required String manager_id,
    required String schedule_of,
    @NumIntConverter() required int games,
    @NumIntConverter() required int wins,
    @NumIntConverter() required int losses,
    @NumIntConverter() required int ties,
    @NumDoubleNullableConverter() double? win_pct,
  }) = _WhatIfSchedule;

  factory WhatIfSchedule.fromJson(Map<String, dynamic> json) =>
      _$WhatIfScheduleFromJson(json);
}
