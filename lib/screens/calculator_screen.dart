import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../painters/vehicle_painters.dart';
import '../models/trip.dart';
import '../services/trip_service.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> with SingleTickerProviderStateMixin {
  String vehicleType = "Car";
  String fuelType = "Petrol";
  final TextEditingController _distanceController = TextEditingController(text: "45");
  final TextEditingController _mileageController = TextEditingController(text: "15");
  double emission = 6.9;
  late AnimationController _controller;
  final TripService _tripService = TripService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    _calculateEmission();
  }

  @override
  void dispose() {
    _controller.dispose();
    _distanceController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  void _calculateEmission() {
    double distance = double.tryParse(_distanceController.text) ?? 0;
    double mileage = double.tryParse(_mileageController.text) ?? 1;
    if (mileage <= 0) mileage = 1;

    double fuelFactor = (fuelType == "Diesel") ? 2.68 : 2.31;
    double litersUsed = distance / mileage;
    double baseEmission = litersUsed * fuelFactor;

    double impactMultiplier = 1.0;
    if (vehicleType == "Bike") impactMultiplier = 1.05;
    if (vehicleType == "Bus") impactMultiplier = 1.15;
    if (vehicleType == "Truck") impactMultiplier = 1.25;

    setState(() {
      emission = baseEmission * impactMultiplier;
    });
  }

  void _saveTrip() async {
    final trip = Trip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      vehicleType: vehicleType,
      fuelType: fuelType,
      distance: double.tryParse(_distanceController.text) ?? 0,
      mileage: double.tryParse(_mileageController.text) ?? 1,
      emission: emission,
    );
    await _tripService.saveTrip(trip);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Trip saved to history!"),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.white,
          showCloseIcon: true,
          closeIconColor: Colors.black,
          margin: EdgeInsets.all(24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Header with Slide Animation
            TweenAnimationBuilder<double>(
              tween: Tween(begin: -100, end: 0),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => Transform.translate(
                offset: Offset(0, value),
                child: child,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(top: -1000, left: 0, right: 0, height: 1000, child: Container(color: Colors.white)),
                  Container(
                    color: Colors.white,
                    width: double.infinity,
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        children: [
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text("EMISSION TRACKER", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 18)),
                          ),
                          _buildAnimationArea(),
                          _buildStatsRow(),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Body Controls with Fade-in and Slide-up
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeOut,
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 50 * (1 - value)),
                  child: child,
                ),
              ),
              child: Container(
                color: Colors.black,
                width: double.infinity,
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _buildGlassContainer(child: _buildControlPanelContent()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: GestureDetector(
                        onTap: _saveTrip,
                        child: Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Center(
                            child: Text("SAVE TRIP", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w900, letterSpacing: 2)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildAnimationArea() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.03),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 50, left: 0, right: 0,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) => CustomPaint(painter: InfiniteRoadPainter(_controller.value, isDark: true), size: const Size(double.infinity, 20)),
              ),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) => CustomPaint(painter: RealisticSmokePainter(_controller.value, emission, isDark: true), size: const Size(double.infinity, double.infinity)),
            ),
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                double hOffset = math.sin(_controller.value * 2 * math.pi) * 15;
                return Transform.translate(offset: Offset(hOffset, -15), child: CustomPaint(size: const Size(120, 60), painter: VehiclePainter(type: vehicleType)));
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _statItem("TOTAL EMISSION", "${emission.toStringAsFixed(1)}", "kg CO2"),
          Container(width: 1, height: 40, color: Colors.black.withOpacity(0.1)),
          _statItem("TREES OFFSET", "${(emission / 20).toStringAsFixed(2)}", "Trees/yr"),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value, String unit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.black.withOpacity(0.4), fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.black)),
            const SizedBox(width: 4),
            Text(unit, style: TextStyle(fontSize: 10, color: Colors.black.withOpacity(0.4), fontWeight: FontWeight.bold)),
          ],
        ),
      ],
    );
  }

  Widget _buildControlPanelContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("VEHICLE TYPE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white38, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        _vehicleSelector(),
        const SizedBox(height: 32),
        Row(
          children: [
            Expanded(child: _inputField("DISTANCE (KM)", _distanceController, Icons.route_outlined)),
            const SizedBox(width: 20),
            Expanded(child: _inputField("MILEAGE (KM/L)", _mileageController, Icons.speed_outlined)),
          ],
        ),
        const SizedBox(height: 32),
        _fuelSelector(),
        const SizedBox(height: 32),
        _buildStatusIndicator(),
      ],
    );
  }

  Widget _buildStatusIndicator() {
    String status; Color color;
    if (emission < 10) { status = "ECO FRIENDLY"; color = Colors.greenAccent; }
    else if (emission < 30) { status = "MODERATE IMPACT"; color = Colors.orangeAccent; }
    else { status = "HIGH IMPACT"; color = Colors.redAccent; }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      width: double.infinity, height: 56,
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 12),
            Text(status, style: TextStyle(color: color, fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _vehicleSelector() {
    final types = ["Car", "Bike", "Bus", "Truck"];
    return Wrap(
      spacing: 12, runSpacing: 12,
      children: types.map((type) {
        bool isSelected = vehicleType == type;
        return GestureDetector(
          onTap: () {
            setState(() {
              vehicleType = type;
              if (type == "Bike") _mileageController.text = "40";
              if (type == "Car") _mileageController.text = "15";
              if (type == "Bus") _mileageController.text = "4";
              if (type == "Truck") _mileageController.text = "3";
            });
            _calculateEmission();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: isSelected ? Colors.white : Colors.white10),
            ),
            child: Text(type, style: TextStyle(color: isSelected ? Colors.black : Colors.white38, fontWeight: FontWeight.w900, fontSize: 12)),
          ),
        );
      }).toList(),
    );
  }

  Widget _fuelSelector() {
    final fuels = ["Petrol", "Diesel"];
    return Row(
      children: fuels.map((fuel) {
        bool isSelected = fuelType == fuel;
        return Expanded(
          child: GestureDetector(
            onTap: () { setState(() => fuelType = fuel); _calculateEmission(); },
            child: Container(
              margin: EdgeInsets.only(right: fuel == "Petrol" ? 10 : 0, left: fuel == "Diesel" ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.03),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: isSelected ? Colors.white24 : Colors.white10),
              ),
              child: Center(child: Text(fuel, style: TextStyle(color: isSelected ? Colors.white : Colors.white38, fontWeight: FontWeight.w900, letterSpacing: 1))),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _inputField(String label, TextEditingController controller, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white38, letterSpacing: 1)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
          child: Row(
            children: [
              Icon(icon, size: 16, color: Colors.white30),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller, keyboardType: TextInputType.number,
                  onChanged: (v) => _calculateEmission(),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Colors.white),
                  decoration: const InputDecoration(border: InputBorder.none, isDense: true),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
