import 'package:flutter/material.dart';
import '../../services/gemini_service.dart';

class AIChatSheet extends StatefulWidget {
  final int police;
  final int hospital;
  final int gas;
  final String distance;
  final String duration;

  const AIChatSheet({
    super.key,
    required this.police,
    required this.hospital,
    required this.gas,
    required this.distance,
    required this.duration,
  });

  @override
  State<AIChatSheet> createState() => _AIChatSheetState();
}

class _AIChatSheetState extends State<AIChatSheet> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];

  final GeminiService _gemini = GeminiService("AIzaSyAYX5wTs2FQBIbrMKAzw9K9nxAhE8WJC24");

  bool _loading = false;

  Future<void> _sendMessage() async {
    if (_controller.text.isEmpty) return;

    final userText = _controller.text;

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
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text(
            "🤖 SafeRoute AI",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView(
              children: _messages.map((msg) {
                final isUser = msg["role"] == "user";
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey[300],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(
                          color: isUser ? Colors.white : Colors.black),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          if (_loading) const CircularProgressIndicator(),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration:
                      const InputDecoration(hintText: "Ask something..."),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: _sendMessage,
              )
            ],
          ),
        ],
      ),
    );
  }
}
