// import 'package:flutter/material.dart';
// import 'package:safe_route/features/map/map_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';

// class ContactScreen extends StatefulWidget {
//   const ContactScreen({super.key});

//   @override
//   State<ContactScreen> createState() => _ContactScreenState();
// }

// class _ContactScreenState extends State<ContactScreen> {
//   final TextEditingController _controller = TextEditingController();
//   String? _savedNumber;

//   @override
//   void initState() {
//     super.initState();
//     _loadSavedNumber();
//   }

//   Future<void> _loadSavedNumber() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _savedNumber = prefs.getString("emergency_number");
//     });
//   }

//   Future<void> _saveNumber() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString("emergency_number", _controller.text);

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Emergency Contact Saved")),
//     );

//     _loadSavedNumber();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Emergency Contact")),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             TextField(
//               controller: _controller,
//               keyboardType: TextInputType.phone,
//               decoration: const InputDecoration(
//                 labelText: "Enter Emergency Contact Number",
//                 border: OutlineInputBorder(),
//               ),
//             ),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: () {
//                 _saveNumber();
//                 Navigator.pushReplacement(context,
//                     MaterialPageRoute(builder: (context) => const MapScreen()));
//               },
//               child: const Text("Save Contact"),
//             ),
//             const SizedBox(height: 20),
//             if (_savedNumber != null) Text("Saved Contact: $_savedNumber"),
//           ],
//         ),
//       ),
//     );
//   }
// }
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
  final _formKey = GlobalKey<FormState>(); // 🔥 Added form key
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
    await prefs.setString("emergency_number", _controller.text.trim());

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Emergency Contact Saved")),
    );

    _loadSavedNumber();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Emergency Contact"),
        backgroundColor: Colors.grey[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          // 🔥 Wrapped with Form
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                // 🔥 Changed to TextFormField
                controller: _controller,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Enter Emergency Contact Number",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Emergency number is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _saveNumber();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const MapScreen()),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 4,
                  ),
                  child: Ink(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF004D40), // Deep Teal
                          Color(0xFF0D47A1), // Deep Navy Blue
                        ],
                      ),
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.verified_user, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "Save & Continue",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_savedNumber != null) Text("Saved Contact: $_savedNumber"),
            ],
          ),
        ),
      ),
    );
  }
}
