import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterScreen extends StatelessWidget {
  RegisterScreen({super.key});

  final nameController = TextEditingController();
  final icController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();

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

      // 🔥 CENTER LAYOUT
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

                  // 🔥 ANIMATED SUBMIT BUTTON
                  _AnimatedSubmitButton(
                    nameController: nameController,
                    icController: icController,
                    phoneController: phoneController,
                    emailController: emailController,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔵 TEXT FIELD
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

// 🔥 SEPARATE STATEFUL BUTTON (for animation)
class _AnimatedSubmitButton extends StatefulWidget {
  final TextEditingController nameController;
  final TextEditingController icController;
  final TextEditingController phoneController;
  final TextEditingController emailController;

  const _AnimatedSubmitButton({
    required this.nameController,
    required this.icController,
    required this.phoneController,
    required this.emailController,
  });

  @override
  State<_AnimatedSubmitButton> createState() => _AnimatedSubmitButtonState();
}

class _AnimatedSubmitButtonState extends State<_AnimatedSubmitButton> {
  double scale = 1.0;

  Future<void> _submit(BuildContext context) async {
    try {
      var url = Uri.parse("http://10.0.2.2/wellkin_api/add_user.php");

      if (widget.nameController.text.isEmpty ||
          widget.icController.text.isEmpty ||
          widget.phoneController.text.isEmpty ||
          widget.emailController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No information added"),
            backgroundColor: Colors.orange,
          ),
        );

        return;
      }

      var response = await http.post(
        url,
        body: {
          "name": widget.nameController.text,
          "ic_number": widget.icController.text,
          "phone": widget.phoneController.text,
          "email": widget.emailController.text,
        },
      );

      var data = json.decode(response.body);

      if (!mounted) return;

      if (data["success"] == true) {
        widget.nameController.clear();
        widget.icController.clear();
        widget.phoneController.clear();
        widget.emailController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"]),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"]),
            backgroundColor: Colors.blue,
          ),
        );
      }
    } catch (e) {
      debugPrint("ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => scale = 0.97), // hover shrink
      onExit: (_) => setState(() => scale = 1.0),

      child: GestureDetector(
        onTapDown: (_) => setState(() => scale = 0.93), // click shrink
        onTapUp: (_) => setState(() => scale = 0.97),
        onTapCancel: () => setState(() => scale = 1.0),

        onTap: () async {
          await _submit(context);
        },

        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 120),

          child: Container(
            width: 140,
            height: 45,
            alignment: Alignment.center,

            decoration: BoxDecoration(
              color: Colors.blue[700],
              borderRadius: BorderRadius.circular(30),
            ),

            child: const Text(
              "Submit",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
