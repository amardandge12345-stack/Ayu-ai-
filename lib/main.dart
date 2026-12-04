
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const AyuAI());
}

class AyuAI extends StatelessWidget {
  const AyuAI({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AYU AI',
      theme: ThemeData.dark(),
      home: const AyuHome(),
    );
  }
}

class AyuHome extends StatefulWidget {
  const AyuHome({super.key});

  @override
  State<AyuHome> createState() => _AyuHomeState();
}

class _AyuHomeState extends State<AyuHome> {
  final SpeechToText speech = SpeechToText();
  final FlutterTts voice = FlutterTts();

  bool listening = false;
  String status = 'Ayu is ready 💜';
  String heardText = '';

  @override
  void initState() {
    super.initState();
    setupVoice();
  }

  Future<void> setupVoice() async {
    await voice.setLanguage('hi-IN');
    await voice.setSpeechRate(0.45);
    await voice.setPitch(1.15);
    await speech.initialize();
  }

  Future<void> talkToAyu() async {
    if (listening) {
      await speech.stop();
      setState(() {
        listening = false;
        status = 'Ayu is ready 💜';
      });
      return;
    }

    bool available = await speech.initialize();

    if (!available) {
      setState(() {
        status = 'Microphone unavailable';
      });
      return;
    }

    setState(() {
      listening = true;
      heardText = '';
      status = 'Ayu is listening... 🎙️';
    });

    await speech.listen(
      localeId: 'hi_IN',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      onResult: (result) async {
        setState(() {
          heardText = result.recognizedWords;
        });

        if (result.finalResult) {
          await speech.stop();

          setState(() {
            listening = false;
            status = 'Ayu is replying... 💜';
          });

          await replyToUser(heardText);
        }
      },
    );
  }

  Future<void> replyToUser(String message) async {
    String reply;

    if (message.toLowerCase().contains('hello') ||
        message.toLowerCase().contains('हेलो')) {
      reply = 'Hello Amar bhai! कैसे हो आप?';
    } else if (message.contains('खाना')) {
      reply = 'अमर भाई, आपने खाना खाया?';
    } else if (message.contains('नाम')) {
      reply = 'मेरा नाम आयु है। मैं आपकी AI assistant हूँ।';
    } else {
      reply = 'अमर भाई, मैंने सुना: $message। मुझे और बताइए।';
    }

    await voice.speak(reply);

    setState(() {
      status = 'Ayu is ready 💜';
    });
  }

  @override
  void dispose() {
    speech.stop();
    voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10051F),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'AYU AI 💜',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE8A0FF),
                  ),
                ),
                const SizedBox(height: 40),
                Container(
                  height: 230,
                  width: 230,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF9C27B0),
                        Color(0xFF4527A0),
                        Color(0xFF180A35),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.5),
                        blurRadius: 35,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.face_3_rounded,
                    size: 130,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 35),
                const Text(
                  'Hello Amar bhai! ❤️',
                  style: TextStyle(fontSize: 23),
                ),
                const SizedBox(height: 12),
                Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                if (heardText.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    heardText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
                const SizedBox(height: 40),
                ElevatedButton.icon(
                  onPressed: talkToAyu,
                  icon: Icon(
                    listening ? Icons.stop : Icons.mic,
                  ),
                  label: Text(
                    listening ? 'Stop Ayu' : 'Talk with Ayu',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB000FF),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(280, 65),
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(35),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                const Text(
                  'Owner: Amar Dandge',
                  style: TextStyle(color: Colors.white60),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
