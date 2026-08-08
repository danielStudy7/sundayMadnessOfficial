import 'package:json_annotation/json_annotation.dart';

/// Postgres `numeric` / JSON numbers often arrive as [int] or [String].
class NumDoubleConverter implements JsonConverter<double, Object?> {
  const NumDoubleConverter();

  @override
  double fromJson(Object? json) {
    if (json is num) return json.toDouble();
    if (json is String) return double.parse(json);
    throw ArgumentError('Cannot convert $json (${json.runtimeType}) to double');
  }

  @override
  Object toJson(double object) => object;
}

/// Nullable variant of [NumDoubleConverter].
class NumDoubleNullableConverter implements JsonConverter<double?, Object?> {
  const NumDoubleNullableConverter();

  @override
  double? fromJson(Object? json) {
    if (json == null) return null;
    return const NumDoubleConverter().fromJson(json);
  }

  @override
  Object? toJson(double? object) => object;
}

/// Aggregates (`count`, `sum` of ints) may arrive as [int] or [num].
class NumIntConverter implements JsonConverter<int, Object?> {
  const NumIntConverter();

  @override
  int fromJson(Object? json) {
    if (json is int) return json;
    if (json is num) return json.toInt();
    if (json is String) return int.parse(json);
    throw ArgumentError('Cannot convert $json (${json.runtimeType}) to int');
  }

  @override
  Object toJson(int object) => object;
}

/// Nullable variant of [NumIntConverter].
class NumIntNullableConverter implements JsonConverter<int?, Object?> {
  const NumIntNullableConverter();

  @override
  int? fromJson(Object? json) {
    if (json == null) return null;
    return const NumIntConverter().fromJson(json);
  }

  @override
  Object? toJson(int? object) => object;
}
