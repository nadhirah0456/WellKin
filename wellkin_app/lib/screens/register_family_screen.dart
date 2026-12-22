import 'package:flutter/material.dart';

class RegisterFamilyScreen extends StatelessWidget {
  RegisterFamilyScreen({super.key});

  final nameController = TextEditingController();
  final icController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // 🔙 BACK BUTTON (goes to Login screen)
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.grey, size: 30),
          onPressed: () {
            Navigator.pop(context); // back to LoginScreen
          },
        ),
      ),

      body: SizedBox.expand(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 🔥 TITLE
                  const Text(
                    "Sign in",
                    style: TextStyle(
                      fontSize: 36,
                      fontFamily: 'Fredoka',
                      fontWeight: FontWeight.w900,
                      color: Colors.black,
                    ),
                  ),

                  const SizedBox(height: 30),

                  buildField("Name", nameController),
                  const SizedBox(height: 15),

                  buildField("Identification Card No.", icController),
                  const SizedBox(height: 15),

                  buildField("Phone No.", phoneController),
                  const SizedBox(height: 15),

                  buildField("Email", emailController),

                  const SizedBox(height: 25),

                  // 🔥 SUBMIT BUTTON → GO HOME (3rd screen completes onboarding)
                  SizedBox(
                    width: 140,
                    height: 45,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[700],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                      child: const Text(
                        "Submit",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔥 FIELD WIDGET
  static Widget buildField(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.blue[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(30),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
