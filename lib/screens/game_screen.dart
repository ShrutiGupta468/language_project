import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LanguageGamesPage extends StatelessWidget {
  const LanguageGamesPage({super.key});

  // Function to launch a URL
  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> games = [
      {
        'title': 'Word Match',
        'description': 'Match words with their meanings.',
        'image': 'lib/assets/images/word_match.jpeg',
        'url': 'https://poki.com/en/g/word-match',
      },
      {
        'title': 'Grammar Quiz',
        'description': 'Test your grammar knowledge.',
        'image': 'lib/assets/images/grammer_quiz.png',
        'url': 'https://www.oxfordonlineenglish.com/english-level-test/gramma',
      },
      {
        'title': 'Translate It',
        'description': 'Translate phrases into other languages.',
        'image': 'lib/assets/images/translate_it.jpeg',
        'url': 'https://www.digitaldialects.com/', // Example link
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Language Games")),
      body: ListView.builder(
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];
          return Card(
            margin: const EdgeInsets.all(12),
            child: Column(
              children: [
                Image.asset(game['image']!, height: 160, fit: BoxFit.cover),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(game['title']!,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(game['description']!),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () => _launchURL(game['url']!),
                          child: const Text("Play"),
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
