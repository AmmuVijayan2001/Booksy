import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';

class StoryPage extends StatefulWidget {
  final String title;
  final String content;

  const StoryPage({
    Key? key,
    required this.title,
    required this.content,
  }) : super(key: key);

  @override
  _StoryPageState createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  late FlutterTts flutterTts;
  bool isPlaying = false;
  bool isPaused = false;
  int currentIndex = 0;
  late List<String> textChunks;

  // Voice selection
  String selectedVoice = 'female';
  double speechRate = 0.6;
  double pitch = 1.0;

  // UI state
  bool showVoiceSettings = false;

  @override
  void initState() {
    super.initState();
    flutterTts = FlutterTts();
    textChunks = widget.content.split('. ');
    _initializeTTS();
  }

  Future<void> _initializeTTS() async {
    await _checkAvailableLanguages();
    await _setVoiceSettings();

    flutterTts.setStartHandler(() {
      setState(() {
        isPlaying = true;
        isPaused = false;
      });
    });

    flutterTts.setCompletionHandler(() {
      if (currentIndex < textChunks.length - 1) {
        setState(() {
          currentIndex++;
        });
        _speakChunk();
      } else {
        setState(() {
          isPlaying = false;
          isPaused = false;
          currentIndex = 0;
        });
      }
    });

    flutterTts.setErrorHandler((msg) {
      print("TTS Error: $msg");
      setState(() {
        isPlaying = false;
        isPaused = false;
      });
    });
  }

  Future<void> _checkAvailableLanguages() async {
    List<dynamic> languages = await flutterTts.getLanguages;
    print("Supported TTS Languages: $languages");
  }

  Future<void> _setVoiceSettings() async {
    if (selectedVoice == 'female') {
      await flutterTts.setPitch(1.3);
      await flutterTts.setSpeechRate(speechRate);
    } else {
      await flutterTts.setPitch(0.8);
      await flutterTts.setSpeechRate(speechRate);
    }
  }

  String _mapLanguageCode(
      String detectedLang, List<dynamic> supportedLanguages) {
    Map<String, String> languageMap = {
      'ml': 'ml-IN',
      'ta': 'ta-IN',
      'hi': 'hi-IN',
    };

    String fallbackLanguage = 'en-IN';
    String mappedLanguage = languageMap[detectedLang] ?? fallbackLanguage;

    if (!supportedLanguages.contains(mappedLanguage)) {
      return fallbackLanguage;
    }
    return mappedLanguage;
  }

  Future<void> _speakChunk() async {
    if (currentIndex < textChunks.length) {
      try {
        final translator = GoogleTranslator();
        Translation translation =
            await translator.translate(textChunks[currentIndex], to: 'en');
        String detectedLang = translation.sourceLanguage.code;

        List<dynamic> supportedLanguages = await flutterTts.getLanguages;
        String languageCode =
            _mapLanguageCode(detectedLang, supportedLanguages);

        await flutterTts.setLanguage(languageCode);
        await _setVoiceSettings();
        await flutterTts.speak(textChunks[currentIndex]);

        setState(() {
          isPlaying = true;
          isPaused = false;
        });
      } catch (e) {
        print("Error in speech: $e");
        setState(() {
          isPlaying = false;
          isPaused = false;
        });
      }
    }
  }

  Future<void> _toggleSpeech() async {
    if (isPlaying) {
      await flutterTts.stop();
      setState(() {
        isPlaying = false;
        isPaused = true;
      });
    } else {
      if (isPaused) {
        await _speakChunk();
      } else {
        currentIndex = 0;
        await _speakChunk();
      }
    }
  }

  void _resetPlayback() {
    setState(() {
      isPlaying = false;
      isPaused = false;
      currentIndex = 0;
    });
    flutterTts.stop();
  }

  void _changeVoice(String voice) {
    setState(() {
      selectedVoice = voice;
    });
    _setVoiceSettings();
  }

  Widget _buildHighlightedText() {
    return RichText(
      text: TextSpan(
        children: textChunks.map((chunk) {
          int index = textChunks.indexOf(chunk);
          return TextSpan(
            text: '$chunk. ',
            style: TextStyle(
              color:
                  index == currentIndex ? Colors.brown[800] : Colors.grey[700],
              fontSize: 18,
              fontFamily: 'hand',
              fontWeight:
                  index == currentIndex ? FontWeight.w600 : FontWeight.w400,
              height: 2.0,
              letterSpacing: 0.5,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildVoiceSettings() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: showVoiceSettings ? 120 : 0,
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildVoiceOption('female', 'Female Voice', Icons.person),
                _buildVoiceOption('male', 'Male Voice', Icons.person_outline),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Speed',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Slider(
                        value: speechRate,
                        min: 0.3,
                        max: 1.0,
                        divisions: 7,
                        activeColor: Colors.brown[600],
                        onChanged: (value) {
                          setState(() {
                            speechRate = value;
                          });
                          _setVoiceSettings();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pitch',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Slider(
                        value: pitch,
                        min: 0.5,
                        max: 2.0,
                        divisions: 15,
                        activeColor: Colors.brown[600],
                        onChanged: (value) {
                          setState(() {
                            pitch = value;
                          });
                          _setVoiceSettings();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceOption(String voice, String label, IconData icon) {
    bool isSelected = selectedVoice == voice;
    return GestureDetector(
      onTap: () => _changeVoice(voice),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.brown[100] : Colors.grey[100],
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected ? Colors.brown[400]! : Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.brown[700] : Colors.grey[600],
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.brown[700] : Colors.grey[600],
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const Icon(Icons.arrow_back, color: Colors.brown),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                showVoiceSettings ? Icons.settings : Icons.tune,
                color: Colors.brown,
              ),
            ),
            onPressed: () {
              setState(() {
                showVoiceSettings = !showVoiceSettings;
              });
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.brown[50]!,
                    Colors.brown[100]!,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    widget.title,
                    style: TextStyle(
                      color: Colors.brown[800],
                      fontSize: 32,
                      fontFamily: 'hand',
                      fontWeight: FontWeight.w900,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),

                  // Control Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildControlButton(
                        icon: isPlaying ? Icons.pause : Icons.play_arrow,
                        label: isPlaying ? 'Pause' : 'Play',
                        onTap: _toggleSpeech,
                        isActive: isPlaying,
                      ),
                      _buildControlButton(
                        icon: Icons.refresh,
                        label: 'Reset',
                        onTap: _resetPlayback,
                        isActive: false,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Voice Settings
            _buildVoiceSettings(),

            const SizedBox(height: 24),

            // Content Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.brown[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.menu_book,
                          color: Colors.brown[700],
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Story Content',
                        style: TextStyle(
                          color: Colors.brown[800],
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildHighlightedText(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isActive,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isActive ? Colors.brown[600] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.brown[600],
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.brown[600],
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    flutterTts.stop();
    super.dispose();
  }
}
