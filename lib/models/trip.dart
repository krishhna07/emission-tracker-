import 'dart:convert';

class Trip {
  final String id;
  final DateTime date;
  final String vehicleType;
  final String fuelType;
  final double distance;
  final double mileage;
  final double emission;

  Trip({
    required this.id,
    required this.date,
    required this.vehicleType,
    required this.fuelType,
    required this.distance,
    required this.mileage,
    required this.emission,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'vehicleType': vehicleType,
      'fuelType': fuelType,
      'distance': distance,
      'mileage': mileage,
      'emission': emission,
    };
  }

  factory Trip.fromMap(Map<String, dynamic> map) {
    try {
      return Trip(
        id: map['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
        vehicleType: map['vehicleType']?.toString() ?? "Car",
        fuelType: map['fuelType']?.toString() ?? "Petrol",
        distance: (map['distance'] as num?)?.toDouble() ?? 0.0,
        mileage: (map['mileage'] as num?)?.toDouble() ?? 1.0,
        emission: (map['emission'] as num?)?.toDouble() ?? 0.0,
      );
    } catch (e) {
      // Fallback for corrupted data
      return Trip(
        id: "error_${DateTime.now().millisecondsSinceEpoch}",
        date: DateTime.now(),
        vehicleType: "Unknown",
        fuelType: "Unknown",
        distance: 0.0,
        mileage: 1.0,
        emission: 0.0,
      );
    }
  }

  String toJson() => json.encode(toMap());

  factory Trip.fromJson(String source) {
    try {
      return Trip.fromMap(json.decode(source));
    } catch (e) {
      return Trip(
        id: "error",
        date: DateTime.now(),
        vehicleType: "Error",
        fuelType: "Error",
        distance: 0.0,
        mileage: 1.0,
        emission: 0.0,
      );
    }
  }
}
