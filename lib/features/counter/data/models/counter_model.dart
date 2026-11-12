import 'package:app_core/app_core.dart';
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:template/features/counter/domain/entities/counter.dart';
import 'package:template/features/counter/domain/value_objects/counter_value.dart';

part 'counter_model.freezed.dart';
part 'counter_model.g.dart';

/// Storage/transport representation of a [Counter].
///
/// Holds raw, unvalidated data. Converting back to the domain goes through
/// [toDomain], which validates and can fail.
@freezed
abstract class CounterModel with _$CounterModel {
  /// Creates a model from raw fields.
  const factory({required String id, required int value}) = _CounterModel;

  const new _();

  /// Builds a model from a domain [counter]. Cannot fail.
  factory fromDomain(Counter counter) =>
      CounterModel(id: counter.id, value: counter.value.value);

  /// Decodes a model from JSON.
  factory fromJson(Map<String, dynamic> json) => _$CounterModelFromJson(json);

  /// Validates the raw data and converts it to a domain [Counter].
  Either<ValueFailure<int>, Counter> toDomain() =>
      CounterValue.create(value).map((value) => Counter(id: id, value: value));
}
