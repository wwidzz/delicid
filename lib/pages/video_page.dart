import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class VideoPage extends StatelessWidget {
  final String className;

  const VideoPage({super.key, required this.className});

  String _getYoutubeUrl(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('rendang')) {
      return 'https://www.youtube.com/watch?v=DMcFqtm1lfY';
    } else if (lower.contains('pasta')) {
      return 'https://www.youtube.com/watch?v=bJUiWdM__Qw';
    } else if (lower.contains('kue')) {
      return 'https://www.youtube.com/watch?v=dsJtgmAhFF4';
    } else if (lower.contains('sushi')) {
      return 'https://www.youtube.com/watch?v=joweUxpHaqc';
    } else if (lower.contains('sehat')) {
      return 'https://www.youtube.com/watch?v=1N6hbRbyAeQ';
    } else if (lower.contains('roti')) {
      return 'https://www.youtube.com/watch?v=VrUdtzXquWk';
    }
    return 'https://www.youtube.com/results?search_query=resep+${Uri.encodeComponent(title)}';
  }

  Future<void> _openVideo(BuildContext context) async {
    final Uri url = Uri.parse(_getYoutubeUrl(className));
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuka video pembelajaran')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6EFE6),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF493B32)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Video Pembelajaran',
          style: TextStyle(
            color: Color(0xFF493B32),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                className,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF493B32),
                ),
              ),
              const SizedBox(height: 24),
              InkWell(
                onTap: () => _openVideo(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  height: 210,
                  decoration: BoxDecoration(
                    color: const Color(0xFF493B32),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_circle_fill,
                        size: 68,
                        color: Colors.white,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Tonton Video Cooking Class',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Ketuk untuk memutar video tutorial',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () => _openVideo(context),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Buka di YouTube'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF493B32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}