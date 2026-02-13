import 'package:flutter/material.dart';
import '../../services/gemini_service.dart';

class AIChatScreen extends StatefulWidget {
  final int police;
  final int hospital;
  final int gas;
  final String distance;
  final String duration;

  const AIChatScreen({
    super.key,
    required this.police,
    required this.hospital,
    required this.gas,
    required this.distance,
    required this.duration,
  });

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];

  final GeminiService _gemini =
      GeminiService("AIzaSyAYX5wTs2FQBIbrMKAzw9K9nxAhE8WJC24");

  bool _loading = false;

  Future<void> _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final userText = _controller.text.trim();

    setState(() {
      _messages.add({"role": "user", "text": userText});
      _loading = true;
    });

    final contextData = """
Police Nearby: ${widget.police}
Hospitals Nearby: ${widget.hospital}
Gas Stations: ${widget.gas}
Distance: ${widget.distance}
ETA: ${widget.duration}
""";

    final response = await _gemini.sendMessage(
      userMessage: userText,
      contextData: contextData,
    );

    setState(() {
      _messages.add({"role": "ai", "text": response});
      _loading = false;
    });

    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 4,
        // shadowColor: Colors.black,
        backgroundColor: Colors.grey[800],
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                // Color(0xFF6A1B9A), // Deep Purple
                // Color(0xFF1565C0), // Deep Blue
              ],
            ),
          ),
        ),
        title: Row(
          children: const [
            Icon(Icons.auto_awesome, size: 22, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "SafeRoute AI",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";

                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      msg["text"] ?? "",
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask about safety...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
