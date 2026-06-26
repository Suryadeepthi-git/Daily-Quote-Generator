import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';

void main() {
  runApp(const QuoteApp());
}

/* ---------------- APP ---------------- */

class QuoteApp extends StatefulWidget {
  const QuoteApp({super.key});

  @override
  State<QuoteApp> createState() => _QuoteAppState();
}

class _QuoteAppState extends State<QuoteApp> {
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      home: QuoteScreen(
        onToggleTheme: () {
          setState(() => isDark = !isDark);
        },
      ),
    );
  }
}

/* ---------------- SCREEN ---------------- */

class QuoteScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const QuoteScreen({super.key, required this.onToggleTheme});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  DateTime now = DateTime.now();
  late Timer timer;

  final ScreenshotController screenshotController = ScreenshotController();

  List<String> favorites = [];

  final List<Map<String, String>> quotes = [
    {"quote": "Stay hungry, stay foolish.", "author": "Steve Jobs", "image": "assets/images/stars.jpg"},
    {"quote": "Success is not final.", "author": "Winston Churchill", "image": "assets/images/mountain.jpg"},
    {"quote": "Believe in yourself.", "author": "Unknown", "image": "assets/images/sunrise.jpg"},
    {"quote": "Dream big.", "author": "Unknown", "image": "assets/images/sky.jpg"},
    {"quote": "Never give up.", "author": "Unknown", "image": "assets/images/lion.jpg"},
    {"quote": "Keep going.", "author": "Unknown", "image": "assets/images/road.jpg"},
    {"quote": "Discipline is power.", "author": "Jim Rohn", "image": "assets/images/stairs.jpg"},
    {"quote": "Push yourself.", "author": "Unknown", "image": "assets/images/gym.jpg"},
    {"quote": "Create your future.", "author": "Gandhi", "image": "assets/images/future.jpg"},
    {"quote": "Small steps matter.", "author": "Unknown", "image": "assets/images/sky.jpg"},
  ];

  @override
  void initState() {
    super.initState();

    loadFav();

    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  /* ---------------- DAILY QUOTE ---------------- */

  int getIndex() {
    final key = "${now.year}-${now.month}-${now.day}";
    final hash = key.codeUnits.fold(0, (a, b) => a + b);
    return hash % quotes.length;
  }

  String dayName(int d) {
    const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    return days[d % 7];
  }

  /* ---------------- FAVORITES ---------------- */

  Future<void> loadFav() async {
    final prefs = await SharedPreferences.getInstance();
    favorites = prefs.getStringList("fav") ?? [];
    setState(() {});
  }

  Future<void> saveFav() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setStringList("fav", favorites);
  }

  void toggleFav(String q) {
    setState(() {
      favorites.contains(q) ? favorites.remove(q) : favorites.add(q);
    });
    saveFav();
  }

  /* ---------------- SHARE ---------------- */

  void shareQuote(String q, String a) {
    Share.share("$q\n- $a");
  }

  /* ---------------- SAVE IMAGE ---------------- */

  Future<void> saveToGallery() async {
    final Uint8List? image = await screenshotController.capture(
      delay: const Duration(milliseconds: 300),
    );

    if (image == null) return;

    await ImageGallerySaverPlus.saveImage(
      image,
      quality: 100,
      name: "quote_${DateTime.now().millisecondsSinceEpoch}",
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Saved to Gallery ✅")),
    );
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    final q = quotes[getIndex()];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Quotes"),
        actions: [
          IconButton(
            icon: const Icon(Icons.dark_mode),
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: saveToGallery,
          ),
        ],
      ),

      body: Stack(
        children: [

          // 🔹 SCREENSHOT AREA (ONLY QUOTE + BACKGROUND)
          Center(
            child: Screenshot(
              controller: screenshotController,
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(q["image"]!),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  color: Colors.black45,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        q["quote"]!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "- ${q["author"]!}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 🔹 DATE / TIME / DAY (NOT SAVED)
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black45,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "${dayName(now.weekday)} | ${now.day}/${now.month}/${now.year} | "
                  "${now.hour.toString().padLeft(2,'0')}:"
                  "${now.minute.toString().padLeft(2,'0')}:"
                  "${now.second.toString().padLeft(2,'0')}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}