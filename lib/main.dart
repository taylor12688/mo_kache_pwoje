import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mo Kache',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const GameScreen(),
    );
  }
}

// ===================== EKRAN JEU =====================
class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final List<Map<String, String>> mots = [
    {"mot": "BONJOU", "endis": "Se yon mo ki itilize pou salye moun 🌞"},
    {"mot": "LEKOL", "endis": "Se kote yo bay edikasyon 📚"},
    {"mot": "LAPLI", "endis": "Li tonbe nan syèl lè tan an pa bon 🌧️"},
    {"mot": "AYITI", "endis": "Se yon peyi nan Karayib la 🇭🇹"},
  ];

  late String motCache;
  late String endis;
  int chances = 5;

  List<String> lettresTrouvees = [];
  List<String> lettresUtilisees = [];

  late AnimationController _controller;
  late Animation<double> _animation;

  final List<String> phrasesInspire = [
    "💡 Chak aksyon pote aprantisaj!",
    "🌟 Ou se yon champion, pa janm lage!",
    "🚀 Chak etap se yon pwochen siksè!",
    "✨ Kouraj se kle pou grandi!",
    "🌈 Kenbe fèm, epi pran plezi nan chak etap!",
  ];
  String currentInspire = "💡 Kòmanse jwe epi pran plezi!";

  @override
  void initState() {
    super.initState();
    _initialiserJeu();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 1,
      end: 1.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticInOut));
  }

  void _initialiserJeu() {
    final random = Random();
    final selected = mots[random.nextInt(mots.length)];
    motCache = selected["mot"]!;
    endis = selected["endis"]!;
    chances = 5;
    lettresTrouvees.clear();
    lettresUtilisees.clear();
    currentInspire = "💡 Kòmanse jwe epi pran plezi!";
  }

  String afficherMot() {
    return motCache
        .split('')
        .map((lettre) {
          return lettresTrouvees.contains(lettre) ? lettre : '*';
        })
        .join(' ');
  }

  void onLettreCliquee(String lettre) {
    if (lettresUtilisees.contains(lettre)) return;

    setState(() {
      lettresUtilisees.add(lettre);

      if (motCache.contains(lettre)) {
        lettresTrouvees.add(lettre);
        currentInspire =
            phrasesInspire[Random().nextInt(phrasesInspire.length)];
        _controller.forward(from: 0);
      } else {
        chances--;
        currentInspire =
            phrasesInspire[Random().nextInt(phrasesInspire.length)];
      }

      if (!afficherMot().contains('*')) {
        allerResultat(true);
      } else if (chances == 0) {
        allerResultat(false);
      }
    });
  }

  void allerResultat(bool gagne) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(gagne: gagne, motCache: motCache),
      ),
    );
  }

  Color couleurBouton(String lettre) {
    if (lettresTrouvees.contains(lettre)) return Colors.green;
    return Colors.deepPurple;
  }

  // ===================== KLAVYE QWERTY =====================
  Widget buildClavier() {
    final List<List<String>> qwerty = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['Z', 'X', 'C', 'V', 'B', 'N', 'M'],
    ];

    return Container(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      color: Colors.deepPurple.shade50,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: qwerty.map((ligne) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ligne.map((lettre) {
                final dejaUtilisee = lettresUtilisees.contains(lettre);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: couleurBouton(lettre),
                      minimumSize: const Size(
                        45,
                        45,
                      ), // bouton pi gwo pou telefòn
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: dejaUtilisee
                        ? null
                        : () => onLettreCliquee(lettre),
                    child: Text(
                      lettre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mo Kache🌟"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: Text(
                "Chans: $chances",
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Mo kache ak animasyon
          ScaleTransition(
            scale: _animation,
            child: Text(
              afficherMot(),
              style: const TextStyle(
                fontSize: 40,
                letterSpacing: 4,
                fontWeight: FontWeight.bold,
                color: Colors.indigo,
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Endis
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              endis,
              style: const TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const Spacer(),

          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.deepPurple.shade50,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.3),
                  offset: const Offset(0, 4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Text(
              currentInspire,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: Colors.deepPurple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // ===================== KLAVYE ANBA =====================
          buildClavier(),
        ],
      ),
    );
  }
}

// ===================== EKRAN REZILTA =====================
class ResultScreen extends StatelessWidget {
  final bool gagne;
  final String motCache;
  const ResultScreen({super.key, required this.gagne, required this.motCache});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gagne
                ? [Colors.greenAccent.shade100, Colors.green.shade400]
                : [Colors.redAccent.shade100, Colors.red.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                gagne ? "🎉 Ou Genyen !" : "😢 Ou Pèdi !",
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (!gagne) ...[
                const SizedBox(height: 10),
                Text(
                  "Mo a te: $motCache",
                  style: const TextStyle(
                    fontSize: 24,
                    color: Colors.yellowAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
              const SizedBox(height: 30),
              ElevatedButton.icon(
                icon: const Icon(Icons.replay),
                label: const Text("Rejwe"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen()),
                  );
                },
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                icon: const Icon(Icons.exit_to_app),
                label: const Text("Kite"),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
