import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/trip.dart';

class TripService {
  static const String _storageKey = 'trips_history';

  Future<void> saveTrip(Trip trip) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_storageKey) ?? [];
    history.add(trip.toJson());
    await prefs.setStringList(_storageKey, history);
  }

  Future<List<Trip>> getTrips() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> history = prefs.getStringList(_storageKey) ?? [];
    return history.map((e) => Trip.fromJson(e)).toList().reversed.toList();
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}
