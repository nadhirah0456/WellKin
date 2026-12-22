import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'admin/admin_home_screen.dart';
import 'caregiver/caregiver_home_screen.dart';
import 'home_screen.dart';
import 'register_screen.dart';
import 'welcome_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController icController = TextEditingController();

  double scale = 1.0;
  bool isLoggingIn = false;

  @override
  void dispose() {
    icController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> openNormalUserScreen(int userId) async {
    final Uri checkUrl = Uri.parse(
      'http://10.0.2.2/wellkin_api/check_parent.php',
    );

    final http.Response checkResponse = await http
        .post(checkUrl, body: <String, String>{'user_id': userId.toString()})
        .timeout(const Duration(seconds: 15));

    if (checkResponse.body.trim().isEmpty) {
      throw Exception('check_parent.php returned an empty response.');
    }

    final dynamic checkData = jsonDecode(checkResponse.body);

    if (checkData is! Map<String, dynamic>) {
      throw Exception('Invalid check_parent.php response.');
    }

    if (!mounted) {
      return;
    }

    if (checkData['hasParent'] == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(userId: userId)),
        (Route<dynamic> route) => false,
      );
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => WelcomeScreen(userId: userId)),
        (Route<dynamic> route) => false,
      );
    }
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    final String icNumber = icController.text.trim();

    if (icNumber.isEmpty) {
      showMessage('Please enter IC number');

      return;
    }

    if (isLoggingIn) {
      return;
    }

    setState(() {
      isLoggingIn = true;
      scale = 1.0;
    });

    try {
      final Uri url = Uri.parse('http://10.0.2.2/wellkin_api/login.php');

      final http.Response response = await http
          .post(url, body: <String, String>{'ic_number': icNumber})
          .timeout(const Duration(seconds: 15));

      debugPrint('Login status: ${response.statusCode}');

      debugPrint('Login response: ${response.body}');

      if (response.body.trim().isEmpty) {
        throw Exception('login.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid login response.');
      }

      if (response.statusCode != 200 || decoded['success'] != true) {
        throw Exception(decoded['message']?.toString() ?? 'Login failed.');
      }

      final String role =
          decoded['role']?.toString().trim().toLowerCase() ?? '';

      final int returnedId =
          int.tryParse(
            (decoded['id'] ??
                    decoded['user_id'] ??
                    decoded['caregiver_id'] ??
                    0)
                .toString(),
          ) ??
          0;

      final String name = decoded['name']?.toString().trim() ?? '';

      if (returnedId <= 0) {
        throw Exception('The server returned an invalid account ID.');
      }

      if (!mounted) {
        return;
      }

      /*
      |--------------------------------------------------------------------------
      | Admin login
      |--------------------------------------------------------------------------
      */

      if (role == 'admin') {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AdminHomeScreen()),
          (Route<dynamic> route) => false,
        );

        return;
      }

      /*
      |--------------------------------------------------------------------------
      | Caregiver login
      |--------------------------------------------------------------------------
      |
      | login.php checks caregivers when the IC is not found in users.
      |
      */

      if (role == 'caregiver') {
        final int caregiverId =
            int.tryParse(
              (decoded['caregiver_id'] ?? decoded['id'] ?? 0).toString(),
            ) ??
            0;

        if (caregiverId <= 0) {
          throw Exception('The server returned an invalid caregiver ID.');
        }

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => CaregiverHomeScreen(
              caregiverId: caregiverId,
              caregiverName: name.isEmpty ? 'Caregiver' : name,
            ),
          ),
          (Route<dynamic> route) => false,
        );

        return;
      }

      /*
      |--------------------------------------------------------------------------
      | Normal family user login
      |--------------------------------------------------------------------------
      */

      if (role == 'user') {
        await openNormalUserScreen(returnedId);

        return;
      }

      throw Exception('Unknown account role: $role');
    } catch (error) {
      showMessage(error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) {
        setState(() {
          isLoggingIn = false;
          scale = 1.0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              /*
              |--------------------------------------------------------------------------
              | Logo and title
              |--------------------------------------------------------------------------
              */
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  const Text(
                    'WellKin',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Fredoka',
                    ),
                  ),

                  const SizedBox(width: 6),

                  Image.asset(
                    'assets/CareMak.jpg',
                    height: 36,
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return const Icon(Icons.health_and_safety, size: 36);
                        },
                  ),
                ],
              ),

              const SizedBox(height: 40),

              /*
              |--------------------------------------------------------------------------
              | IC field
              |--------------------------------------------------------------------------
              */
              TextField(
                controller: icController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,

                onSubmitted: (_) {
                  if (!isLoggingIn) {
                    login();
                  }
                },

                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey[200],
                  hintText: 'IC Number',

                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(10),

                    child: Image.asset(
                      'assets/personIcon.png',
                      width: 20,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stackTrace,
                          ) {
                            return const Icon(Icons.person_outline, size: 20);
                          },
                    ),
                  ),

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),

                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: const BorderSide(
                      color: Colors.blue,
                      width: 1.2,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /*
              |--------------------------------------------------------------------------
              | Login button
              |--------------------------------------------------------------------------
              */
              GestureDetector(
                onTapDown: isLoggingIn
                    ? null
                    : (_) {
                        setState(() {
                          scale = 0.90;
                        });
                      },

                onTapUp: isLoggingIn
                    ? null
                    : (_) {
                        setState(() {
                          scale = 1.0;
                        });
                      },

                onTapCancel: isLoggingIn
                    ? null
                    : () {
                        setState(() {
                          scale = 1.0;
                        });
                      },

                onTap: isLoggingIn ? null : login,

                child: AnimatedScale(
                  scale: scale,
                  duration: const Duration(milliseconds: 120),

                  child: Container(
                    width: 150,
                    height: 40,
                    alignment: Alignment.center,

                    decoration: BoxDecoration(
                      color: isLoggingIn ? Colors.blue.shade300 : Colors.blue,

                      borderRadius: BorderRadius.circular(30),
                    ),

                    child: isLoggingIn
                        ? const SizedBox(
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Log In',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text('or'),

              const SizedBox(height: 2),

              const Text("Don't have account"),

              const SizedBox(height: 5),

              /*
              |--------------------------------------------------------------------------
              | Registration link
              |--------------------------------------------------------------------------
              */
              GestureDetector(
                onTap: isLoggingIn
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RegisterScreen()),
                        );
                      },

                child: const Text(
                  'Sign in',
                  style: TextStyle(
                    color: Colors.blue,
                    decoration: TextDecoration.underline,
                    fontWeight: FontWeight.bold,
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
