import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  DateTime? _lastTestDate;
  final TextEditingController _vehicleNameController = TextEditingController(text: "My Primary Car");

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? dateStr = prefs.getString('last_test_date');
      final String? name = prefs.getString('vehicle_name');
      if (mounted) {
        setState(() {
          if (dateStr != null) {
            try {
              _lastTestDate = DateTime.parse(dateStr);
            } catch (e) {
              _lastTestDate = null;
            }
          }
          if (name != null) _vehicleNameController.text = name;
        });
      }
    } catch (e) {
      debugPrint("Error loading profile: $e");
    }
  }

  Future<void> _saveProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_lastTestDate != null) {
        await prefs.setString('last_test_date', _lastTestDate!.toIso8601String());
      }
      await prefs.setString('vehicle_name', _vehicleNameController.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile updated!"),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.white,
            margin: EdgeInsets.all(24),
          ),
        );
      }
    } catch (e) {
      debugPrint("Error saving profile: $e");
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastTestDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.white,
              onPrimary: Colors.black,
              surface: Color(0xFF121212),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _lastTestDate = picked);
      _saveProfile();
    }
  }

  @override
  Widget build(BuildContext context) {
    DateTime? nextDue = _lastTestDate?.add(const Duration(days: 180));
    
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("VEHICLE PROFILE", style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2, fontSize: 18)),
        backgroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle("GENERAL INFORMATION"),
            const SizedBox(height: 16),
            _buildTextField("Vehicle Nickname", _vehicleNameController),
            const SizedBox(height: 32),
            _buildSectionTitle("EMISSION CERTIFICATION"),
            const SizedBox(height: 16),
            _buildInfoTile(
              "Last Emission Test",
              _lastTestDate != null ? DateFormat('MMM dd, yyyy').format(_lastTestDate!) : "Not set",
              Icons.calendar_today_outlined,
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            _buildInfoTile(
              "Next Renewal Due",
              nextDue != null ? DateFormat('MMM dd, yyyy').format(nextDue) : "N/A",
              Icons.event_repeat_outlined,
              isHighlight: nextDue != null && nextDue.isBefore(DateTime.now().add(const Duration(days: 14))),
            ),
            const SizedBox(height: 40),
            GestureDetector(
              onTap: _saveProfile,
              child: Container(
                height: 56,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                ),
                child: const Center(
                  child: Text("SAVE CHANGES", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2));
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white24, fontSize: 12),
          border: InputBorder.none,
          floatingLabelBehavior: FloatingLabelBehavior.always,
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value, IconData icon, {VoidCallback? onTap, bool isHighlight = false}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isHighlight ? Colors.redAccent.withOpacity(0.05) : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isHighlight ? Colors.redAccent.withOpacity(0.2) : Colors.white.withOpacity(0.05)),
        ),
        child: Row(
          children: [
            Icon(icon, color: isHighlight ? Colors.redAccent : Colors.white30, size: 20),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  const SizedBox(height: 6),
                  Text(value, style: TextStyle(color: isHighlight ? Colors.redAccent : Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                ],
              ),
            ),
            if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 20, color: Colors.white10),
          ],
        ),
      ),
    );
  }
}
