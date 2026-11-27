import 'package:freezed_annotation/freezed_annotation.dart';

import 'enums.dart';

part 'catalogue.freezed.dart';
part 'catalogue.g.dart';

/// A neighbourhood Fixit serves, e.g. Baneshwor (Kathmandu).
@freezed
abstract class ServiceArea with _$ServiceArea {
  const ServiceArea._();

  const factory ServiceArea({
    required int id,
    required District district,
    required String name,
    String? nameNe,
    double? lat,
    double? lng,
  }) = _ServiceArea;

  factory ServiceArea.fromJson(Map<String, Object?> json) => _$ServiceAreaFromJson(json);

  String localizedName(String languageCode) => languageCode == 'ne' && nameNe != null ? nameNe! : name;
}

/// A named place inside a service area (Dhapakhel is in the Satdobato area).
/// Suggested as the customer types their place; matching uses [areaId].
@freezed
abstract class Locality with _$Locality {
  const Locality._();

  const factory Locality({
    required int id,
    required District district,
    required String name,
    String? nameNe,
    required int areaId,
  }) = _Locality;

  factory Locality.fromJson(Map<String, Object?> json) => _$LocalityFromJson(json);

  String localizedName(String languageCode) => languageCode == 'ne' && nameNe != null ? nameNe! : name;
}

/// A top-level service category (Plumbing, Electrical, ...).
@freezed
abstract class Category with _$Category {
  const Category._();

  const factory Category({
    required int id,
    required String slug,
    required String name,
    String? nameNe,

    /// Material Symbols icon name, e.g. "plumbing".
    @Default('home_repair_service') String icon,
    @Default(0) int sortOrder,
  }) = _Category;

  factory Category.fromJson(Map<String, Object?> json) => _$CategoryFromJson(json);

  String localizedName(String languageCode) => languageCode == 'ne' && nameNe != null ? nameNe! : name;
}

/// A bookable service inside a category, e.g. Plumbing → Leaking tap.
@freezed
abstract class Service with _$Service {
  const Service._();

  const factory Service({
    required int id,
    required int categoryId,
    required String name,
    String? nameNe,
    required int priceMin,
    required int priceMax,
    @Default(30) int defaultWarrantyDays,

    /// Price when Fixit Team does the job (null = same range).
    int? fixitTeamPrice,

    /// Quick-pick problem chips, e.g. "leaking", "no water".
    @Default(<String>[]) List<String> quickChips,
  }) = _Service;

  factory Service.fromJson(Map<String, Object?> json) => _$ServiceFromJson(json);

  String localizedName(String languageCode) => languageCode == 'ne' && nameNe != null ? nameNe! : name;
}
