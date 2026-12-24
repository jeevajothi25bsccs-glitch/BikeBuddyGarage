import 'service_reminder.dart';
import 'vehicle.dart';

class PriceEstimateItem {
  const PriceEstimateItem({
    required this.jobName,
    required this.category,
    required this.scooterMin,
    required this.scooterMax,
    required this.motorcycleMin,
    required this.motorcycleMax,
    required this.includesParts,
  });

  final String jobName;
  final ServiceCategory category;
  final double scooterMin;
  final double scooterMax;
  final double motorcycleMin;
  final double motorcycleMax;
  final bool includesParts;

  ({double min, double max}) rangeFor(VehicleType type) =>
      type == VehicleType.scooter
          ? (min: scooterMin, max: scooterMax)
          : (min: motorcycleMin, max: motorcycleMax);
}

class Mechanic {
  const Mechanic({
    required this.id,
    required this.name,
    required this.area,
    required this.distanceKm,
    required this.rating,
    required this.reviewCount,
    required this.phone,
    required this.hours,
    required this.specialties,
    required this.verified,
    required this.priceEstimates,
  });

  final String id;
  final String name;
  final String area;
  final double distanceKm;
  final double rating;
  final int reviewCount;
  final String phone;
  final String hours;
  final List<ServiceCategory> specialties;
  final bool verified;
  final List<PriceEstimateItem> priceEstimates;

  double? estimateMidpoint(ServiceCategory category, VehicleType type) {
    for (final PriceEstimateItem item in priceEstimates) {
      if (item.category == category) {
        final ({double min, double max}) range = item.rangeFor(type);
        return (range.min + range.max) / 2;
      }
    }
    return null;
  }
}
