import 'package:flutter/material.dart';
import 'package:safe_route/features/map/map_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _savedNumber;

  @override
  void initState() {
    super.initState();
    _loadSavedNumber();
  }

  Future<void> _loadSavedNumber() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedNumber = prefs.getString("emergency_number");
    });
  }

  Future<void> _saveNumber() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("emergency_number", _controller.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Emergency Contact Saved")),
    );

    _loadSavedNumber();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Emergency Contact")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: "Enter Emergency Contact Number",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                _saveNumber();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> const MapScreen()));
              },
              child: const Text("Save Contact"),
            ),
            const SizedBox(height: 20),
            if (_savedNumber != null) Text("Saved Contact: $_savedNumber"),
          ],
        ),
      ),
    );
  }
}
