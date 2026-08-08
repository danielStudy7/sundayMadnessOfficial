// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'league_member.freezed.dart';
part 'league_member.g.dart';

@freezed
abstract class LeagueMember with _$LeagueMember {
  const factory LeagueMember({
    required String league_id,
    required String manager_id,
    required String role,
    DateTime? joined_at,
  }) = _LeagueMember;

  factory LeagueMember.fromJson(Map<String, dynamic> json) =>
      _$LeagueMemberFromJson(json);
}
