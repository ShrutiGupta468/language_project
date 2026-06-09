import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'signin_screen.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  int currentStep = 0;

  String? languageLang;
  String? languageLevel;
  String? learningTime;
  String? learningGoal;
  String? spokenLanguage;

  final TextEditingController _spokenLangController = TextEditingController();

  final List<String> lang = [
    'Hindi',
    'English',
    'French',
    'Chinese',
    'Spanish',
    'Arabic',
    'Urdu',
    'Portuguese',
    'Russian',
    'Bengali',
  ];

  final List<String> levels = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'Fluent'
  ];

  final List<String> times = [
    '10-15 minutes',
    '15-30 minutes',
    '30-60 minutes',
    '1+ hours'
  ];

  final List<String> goals = [
    'Job Opportunities',
    'Culture',
    'Brain Training',
    'Family & Friends'
  ];

  Future<void> saveAnswers() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      print('User not logged in');
      return;
    }

    spokenLanguage = _spokenLangController.text.trim();

    try {
      await Supabase.instance.client.from('questionnaires').insert({
        'user_id': user.id,
        'language_lang': languageLang,
        'language_level': languageLevel,
        'learning_time': learningTime,
        'spoken_language': spokenLanguage,
        'learning_goal': learningGoal,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Your answers have been saved successfully!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('Insert failed: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to save data. Please try again."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void nextStep() async {
    if (currentStep < 4) {
      setState(() => currentStep++);
    } else {
      await saveAnswers();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
      );
    }
  }

  Widget buildStepContent() {
    switch (currentStep) {
      case 0:
        return buildOptions(
          "Which language do you want to learn?",
          lang,
          languageLang,
          (val) => setState(() => languageLang = val),
        );
      case 1:
        return buildOptions(
          "What is your language level?",
          levels,
          languageLevel,
          (val) => setState(() => languageLevel = val),
        );
      case 2:
        return buildOptions(
          "How much time do you plan to dedicate to learning daily?",
          times,
          learningTime,
          (val) => setState(() => learningTime = val),
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            const Text(
              "Which language(s) do you speak?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _spokenLangController,
              decoration: InputDecoration(
                hintText: "e.g. Hindi, English",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ],
        );
      case 4:
        return buildOptions(
          "Why are you learning a language?",
          goals,
          learningGoal,
          (val) => setState(() => learningGoal = val),
        );
      default:
        return Container();
    }
  }

  Widget buildOptions(String question, List<String> options, String? selected,
      Function(String) onSelect) {
    return Column(
      children: [
        const SizedBox(height: 20),
        Text(
          question,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        ...options.map((option) {
          final isSelected = selected == option;
          return GestureDetector(
            onTap: () => onSelect(option),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected ? Colors.blue[100] : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: isSelected ? Colors.blue : Colors.grey,
                  ),
                  const SizedBox(width: 10),
                  Text(option, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFDDEBCB),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Image.asset('lib/assets/images/fox.jpg', height: 300),
                  const SizedBox(height: 10),
                  const Text(
                    "Answer a few questions to tailor your lessons to your goals!",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: buildStepContent(),
              ),
            ),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: nextStep,
                child: Text(currentStep < 4 ? 'Next' : 'Finish'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
