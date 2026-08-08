// ignore_for_file: non_constant_identifier_names

import 'package:freezed_annotation/freezed_annotation.dart';

part 'manager.freezed.dart';
part 'manager.g.dart';

@freezed
abstract class Manager with _$Manager {
  const factory Manager({
    required String id,
    String? user_id,
    required String display_name,
    String? full_name,
    String? avatar_url,
    /// Legacy-Spiegel von [status] (`active` ↔ true).
    @Default(true) bool is_active,
    /// `active` | `ausgetreten` — ausgetretene Manager bleiben in den Stats.
    @Default('active') String status,
    DateTime? created_at,
    DateTime? updated_at,
  }) = _Manager;

  factory Manager.fromJson(Map<String, dynamic> json) =>
      _$ManagerFromJson(json);
}
