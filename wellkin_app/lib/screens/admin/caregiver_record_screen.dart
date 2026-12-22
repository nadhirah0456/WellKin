import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../config/api_config.dart';

class CaregiverRecordScreen extends StatefulWidget {
  const CaregiverRecordScreen({super.key});

  @override
  State<CaregiverRecordScreen> createState() => _CaregiverRecordScreenState();
}

class _CaregiverRecordScreenState extends State<CaregiverRecordScreen> {
  static const Color mint = Color(0xFFC8EEEA);
  static const Color blue = Color(0xFF3049F4);
  static const Color teal = Color(0xFF49C8C1);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();

  final TextEditingController codeController = TextEditingController();

  final TextEditingController icController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController specialityController = TextEditingController();

  final TextEditingController languagesController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  XFile? selectedImage;
  bool saving = false;

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    icController.dispose();
    phoneController.dispose();
    emailController.dispose();
    specialityController.dispose();
    languagesController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 1200,
        maxHeight: 1200,
      );

      if (image == null) return;

      final String extension = image.path.split('.').last.toLowerCase();

      if (!<String>{'png', 'jpg', 'jpeg'}.contains(extension)) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only PNG, JPG and JPEG images are allowed.'),
            backgroundColor: Colors.redAccent,
          ),
        );

        return;
      }

      if (!mounted) return;

      setState(() {
        selectedImage = image;
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to select photo: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String? validateIc(String? value) {
    final String ic = value?.trim() ?? '';

    if (ic.isEmpty) {
      return 'Please enter IC No.';
    }

    if (!RegExp(r'^\d{12}$').hasMatch(ic)) {
      return 'IC No. must contain exactly 12 digits.';
    }

    return null;
  }

  String? validatePhone(String? value) {
    final String phone = value?.trim() ?? '';

    if (phone.isEmpty) {
      return 'Please enter Phone No.';
    }

    if (!RegExp(r'^[0-9]{9,12}$').hasMatch(phone)) {
      return 'Please enter a valid phone number.';
    }

    return null;
  }

  String? validateEmail(String? value) {
    final String email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Please enter Email.';
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Please enter a valid email address.';
    }

    return null;
  }

  Future<void> saveCaregiver() async {
    FocusScope.of(context).unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      saving = true;
    });

    try {
      final http.MultipartRequest request = http.MultipartRequest(
        'POST',
        Uri.parse('${ApiConfig.baseUrl}/save_caregiver.php'),
      );

      request.fields.addAll(<String, String>{
        'caregiver_id': '',
        'caregiver_code': codeController.text.trim(),
        'ic_number': icController.text.trim(),
        'name': nameController.text.trim(),
        'phone': phoneController.text.trim(),
        'email': emailController.text.trim(),
        'speciality': specialityController.text.trim(),
        'languages': languagesController.text.trim(),
      });

      if (selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', selectedImage!.path),
        );
      }

      final http.StreamedResponse streamed = await request.send();

      final http.Response response = await http.Response.fromStream(streamed);

      if (response.body.trim().isEmpty) {
        throw Exception('save_caregiver.php returned an empty response.');
      }

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to save caregiver.'
              : 'Invalid server response.',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Caregiver and login account created successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          saving = false;
        });
      }
    }
  }

  InputDecoration decoration() {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: mint,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget field({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(fontFamily: 'Fredoka', fontSize: 12),
          ),
          const SizedBox(height: 5),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            maxLength: maxLength,
            decoration: decoration(),
            validator:
                validator ??
                (String? value) => value == null || value.trim().isEmpty
                    ? 'Please enter $label.'
                    : null,
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
      padding: const EdgeInsets.only(top: 15),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                const Text(
                  'Caregiver',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Positioned(
                  left: 8,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: MediaQuery.of(context).size.width * 0.88,
            height: 2,
            color: Colors.black,
          ),
        ],
      ),
    );
  }

  Widget avatar() {
    return GestureDetector(
      onTap: pickImage,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: Color(0xFFE8F8FF),
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: selectedImage == null
                  ? const Icon(Icons.person_rounded, size: 58)
                  : Image.file(File(selectedImage!.path), fit: BoxFit.cover),
            ),
          ),
          const Positioned(
            right: -2,
            bottom: -2,
            child: CircleAvatar(
              radius: 15,
              backgroundColor: teal,
              child: Icon(
                Icons.camera_alt_rounded,
                size: 17,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            header(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 20, 26, 28),
                child: Form(
                  key: formKey,
                  child: Column(
                    children: <Widget>[
                      avatar(),
                      const SizedBox(height: 18),
                      field(label: 'Name', controller: nameController),
                      field(label: 'Caregiver ID', controller: codeController),
                      field(
                        label: 'IC No.',
                        controller: icController,
                        keyboardType: TextInputType.number,
                        maxLength: 12,
                        validator: validateIc,
                      ),
                      field(
                        label: 'Phone No.',
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 12,
                        validator: validatePhone,
                      ),
                      field(
                        label: 'Email',
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: validateEmail,
                      ),
                      field(
                        label: 'Speciality',
                        controller: specialityController,
                      ),
                      field(
                        label: 'Languages',
                        controller: languagesController,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 110,
                        height: 42,
                        child: FilledButton(
                          onPressed: saving ? null : saveCaregiver,
                          style: FilledButton.styleFrom(
                            backgroundColor: blue,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('Submit'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
