import 'package:flutter/material.dart';
import 'record_screen.dart';

class WelcomeScreen extends StatefulWidget {
  final int userId;

  const WelcomeScreen({super.key, required this.userId});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  double scale = 1.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 🔙 BACK BUTTON
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey, size: 30),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🔥 TITLE + IMAGE
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "WellKin",
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Fredoka',
                    ),
                  ),

                  const SizedBox(width: 5),

                  Image.asset('assets/CareMak.jpg', height: 38),
                ],
              ),

              const SizedBox(height: 30),

              // 🔥 DESCRIPTION BOX
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 20,
                ),

                decoration: BoxDecoration(
                  color: Colors.teal[100],
                  borderRadius: BorderRadius.circular(20),
                ),

                child: const Text(
                  "A Family-Focused\nHealth Monitoring\nApp",
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 28,
                    height: 1.5,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Fredoka',
                  ),
                ),
              ),

              const SizedBox(height: 35),

              // 🔥 SMALL TEXT
              const Text(
                "Don't register\nfamily records yet",
                textAlign: TextAlign.center,

                style: TextStyle(fontSize: 14),
              ),

              const SizedBox(height: 15),

              // 🔵 REGISTER BUTTON
              GestureDetector(
                onTapDown: (_) => setState(() => scale = 0.90),

                onTapUp: (_) => setState(() => scale = 1.0),

                onTapCancel: () => setState(() => scale = 1.0),

                onTap: () async {
                  await Future.delayed(const Duration(milliseconds: 120));

                  if (!mounted) return;

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecordScreen(userId: widget.userId),
                    ),
                  );
                },

                child: AnimatedScale(
                  scale: scale,
                  duration: const Duration(milliseconds: 120),

                  child: Container(
                    width: 120,
                    height: 40,
                    alignment: Alignment.center,

                    decoration: BoxDecoration(
                      color: Colors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),

                    child: const Text(
                      "Register",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
