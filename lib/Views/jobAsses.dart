import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'geminiServics.dart';

class JobAssistantScreen extends StatefulWidget {
  @override
  State<JobAssistantScreen> createState() => _JobAssistantScreenState();
}

class _JobAssistantScreenState extends State<JobAssistantScreen> {
  final SpeechToText speech = SpeechToText();
  final FlutterTts tts = FlutterTts();
  final TextEditingController controller = TextEditingController();

  late GeminiService gemini;

  bool isListening = false;
  bool isLoading = false;

  List<Map<String, String>> messages = [];

  @override
  void initState() {
    super.initState();

    gemini = GeminiService("key");

    // TTS settings
    tts.setLanguage("en-US");
    tts.setSpeechRate(0.5);
  }

  // 🔊 Speak response
  Future<void> speak(String text) async {
    await speech.stop(); // mic band
    await tts.stop();
    await tts.speak(text);
  }

  // 🎤 Start listening
  Future<void> startListening() async {
    bool available = await speech.initialize();

    if (available) {
      setState(() => isListening = true);

      speech.listen(
        onResult: (result) {
          // Only final result update (no UI spam)
          if (result.finalResult) {
            setState(() {
              controller.text = result.recognizedWords;
            });
          }
        },
      );
    }
  }

  // 🛑 Stop listening
  Future<void> stopListening() async {
    await speech.stop();
    setState(() => isListening = false);
  }

  // 📩 Send message to Gemini
  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    await stopListening(); // ensure mic off

    setState(() {
      messages.add({"role": "user", "text": text});
      isLoading = true;
    });

    controller.clear();

    try {
      final reply = await gemini.generateResponse(text);
      print("GEMINI RESPONSE: $reply");

      setState(() {
        messages.add({"role": "ai", "text": reply});
        isLoading = false;
      });

      await speak(reply);
    } catch (e) {
      setState(() {
        messages.add({"role": "ai", "text": "Error: $e"});
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    speech.stop();
    tts.stop();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Job Assistant AI")),
      body: Column(
        children: [
          /// 💬 CHAT LIST
          Expanded(
            child: ListView.builder(
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                bool isUser = msg["role"] == "user";

                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.all(8),
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                      isUser ? Colors.blue : Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(12),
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

          /// ⏳ LOADING
          if (isLoading) LinearProgressIndicator(),

          /// 🧾 INPUT AREA
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                /// 🎤 MIC BUTTON
                IconButton(
                  icon: Icon(
                    isListening ? Icons.mic : Icons.mic_none,
                    color: isListening ? Colors.red : Colors.black,
                  ),
                  onPressed: () {
                    if (isListening) {
                      stopListening();
                    } else {
                      startListening();
                    }
                  },
                ),

                /// ✍️ TEXT FIELD
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText:
                      "Ask about jobs, resume, interviews...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),

                /// 📤 SEND BUTTON
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () => sendMessage(controller.text),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}