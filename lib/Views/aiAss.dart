import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class AIAssistantScreen extends StatefulWidget {
  @override
  _AIAssistantScreenState createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final SpeechToText speech = SpeechToText();
  final FlutterTts tts = FlutterTts();

  bool isListening = false;
  String userText = "";

  List<Map<String, String>> messages = [];

  // 🎤 Start listening
  void startListening() async {
    bool available = await speech.initialize();

    if (available) {
      setState(() => isListening = true);

      speech.listen(onResult: (result) {
        setState(() {
          userText = result.recognizedWords;
        });
      });
    }
  }

  // 🔊 Speak
  void speak(String text) async {
    await tts.speak(text);
  }

  // 💬 Send message (dummy AI)
  void sendMessage() {
    if (userText.isEmpty) return;

    setState(() {
      messages.add({"role": "user", "text": userText});
    });

    // 🤖 Dummy AI reply
    String aiReply = "I am your AI assistant. You said: $userText";

    setState(() {
      messages.add({"role": "ai", "text": aiReply});
      userText = "";
      isListening = false;
    });

    speak(aiReply);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("AI Assistant")),
      body: Column(
        children: [
          // 💬 Chat list
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                bool isUser = msg["role"] == "user";

                return Align(
                  alignment:
                  isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.all(8),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.blue : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg["text"]!,
                      style: TextStyle(
                          color: isUser ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),

          // 🎤 + Text input
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                // 🎤 Mic button
                IconButton(
                  icon: Icon(
                    isListening ? Icons.mic : Icons.mic_none,
                    color: isListening ? Colors.red : Colors.black,
                  ),
                  onPressed: startListening,
                ),

                // ⌨️ Text preview
                Expanded(
                  child: Text(
                    userText.isEmpty
                        ? "Speak or type..."
                        : userText,
                  ),
                ),

                // 📤 Send
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: sendMessage,
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}