import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

class RecordManagementScreen extends StatefulWidget {
  final int? userId;

  const RecordManagementScreen({super.key, this.userId});

  bool get isExistingUser {
    return userId != null;
  }

  @override
  State<RecordManagementScreen> createState() {
    return _RecordManagementScreenState();
  }
}

class _RecordManagementScreenState extends State<RecordManagementScreen> {
  static const Color mintColor = Color(0xFFC8EEEA);

  static const Color darkMintColor = Color(0xFF49C8C1);

  static const Color blueColor = Color(0xFF3049F4);

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController userNameController = TextEditingController();

  final TextEditingController userIcController = TextEditingController();

  final TextEditingController userPhoneController = TextEditingController();

  final TextEditingController userEmailController = TextEditingController();

  final TextEditingController dadNameController = TextEditingController();

  final TextEditingController dadIcController = TextEditingController();

  final TextEditingController dadAgeController = TextEditingController();

  final TextEditingController momNameController = TextEditingController();

  final TextEditingController momIcController = TextEditingController();

  final TextEditingController momAgeController = TextEditingController();

  final List<String> services = [
    'Care at Home',
    'Care at Hospital',
    'Mobile Care',
  ];

  String? dadService;
  String? momService;

  bool isLoading = false;
  bool isSaving = false;
  bool editMode = false;

  @override
  void initState() {
    super.initState();

    if (widget.isExistingUser) {
      fetchDetails();
    } else {
      editMode = true;
    }
  }

  @override
  void dispose() {
    userNameController.dispose();
    userIcController.dispose();
    userPhoneController.dispose();
    userEmailController.dispose();

    dadNameController.dispose();
    dadIcController.dispose();
    dadAgeController.dispose();

    momNameController.dispose();
    momIcController.dispose();
    momAgeController.dispose();

    super.dispose();
  }

  Future<void> fetchDetails() async {
    setState(() {
      isLoading = true;
    });

    try {
      final Uri url = Uri.parse(
        '${ApiConfig.baseUrl}/'
        'get_admin_record_details.php'
        '?user_id=${widget.userId}',
      );

      final http.Response response = await http
          .get(url)
          .timeout(const Duration(seconds: 15));

      debugPrint('Record details response: ${response.body}');

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Unable to load record.'
              : 'Invalid server response.',
        );
      }

      final Map<String, dynamic> user = decoded['user'] is Map
          ? Map<String, dynamic>.from(decoded['user'] as Map)
          : {};

      final Map<String, dynamic> dad = decoded['dad'] is Map
          ? Map<String, dynamic>.from(decoded['dad'] as Map)
          : {};

      final Map<String, dynamic> mom = decoded['mom'] is Map
          ? Map<String, dynamic>.from(decoded['mom'] as Map)
          : {};

      if (!mounted) return;

      setState(() {
        userNameController.text = user['name']?.toString() ?? '';

        userIcController.text = user['ic_number']?.toString() ?? '';

        userPhoneController.text = user['phone']?.toString() ?? '';

        userEmailController.text = user['email']?.toString() ?? '';

        dadNameController.text = dad['name']?.toString() ?? '';

        dadIcController.text = dad['ic_number']?.toString() ?? '';

        dadAgeController.text = dad['age']?.toString() ?? '';

        dadService = emptyToNull(dad['service']?.toString());

        momNameController.text = mom['name']?.toString() ?? '';

        momIcController.text = mom['ic_number']?.toString() ?? '';

        momAgeController.text = mom['age']?.toString() ?? '';

        momService = emptyToNull(mom['service']?.toString());

        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to load record: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String? emptyToNull(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    return value;
  }

  bool familyHasAnyValue({
    required TextEditingController name,
    required TextEditingController ic,
    required TextEditingController age,
    required String? service,
  }) {
    return name.text.trim().isNotEmpty ||
        ic.text.trim().isNotEmpty ||
        age.text.trim().isNotEmpty ||
        service != null;
  }

  bool familyIsComplete({
    required TextEditingController name,
    required TextEditingController ic,
    required TextEditingController age,
    required String? service,
  }) {
    return name.text.trim().isNotEmpty &&
        ic.text.trim().length == 12 &&
        age.text.trim().isNotEmpty &&
        service != null;
  }

  Future<void> saveRecord() async {
    FocusScope.of(context).unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final bool dadHasAny = familyHasAnyValue(
      name: dadNameController,
      ic: dadIcController,
      age: dadAgeController,
      service: dadService,
    );

    final bool momHasAny = familyHasAnyValue(
      name: momNameController,
      ic: momIcController,
      age: momAgeController,
      service: momService,
    );

    final bool dadComplete = familyIsComplete(
      name: dadNameController,
      ic: dadIcController,
      age: dadAgeController,
      service: dadService,
    );

    final bool momComplete = familyIsComplete(
      name: momNameController,
      ic: momIcController,
      age: momAgeController,
      service: momService,
    );

    if (dadHasAny && !dadComplete) {
      showMessage('Please complete all Dad information.', isError: true);

      return;
    }

    if (momHasAny && !momComplete) {
      showMessage('Please complete all Mom information.', isError: true);

      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final Map<String, dynamic> requestBody = {
        'user_id': widget.userId,
        'user': {
          'name': userNameController.text.trim(),
          'ic_number': userIcController.text.trim(),
          'phone': userPhoneController.text.trim(),
          'email': userEmailController.text.trim(),
        },
        'dad': dadComplete
            ? {
                'name': dadNameController.text.trim(),
                'ic_number': dadIcController.text.trim(),
                'age': dadAgeController.text.trim(),
                'service': dadService!,
              }
            : null,
        'mom': momComplete
            ? {
                'name': momNameController.text.trim(),
                'ic_number': momIcController.text.trim(),
                'age': momAgeController.text.trim(),
                'service': momService!,
              }
            : null,
      };

      final http.Response response = await http.post(
        Uri.parse(
          '${ApiConfig.baseUrl}/'
          'save_admin_record.php',
        ),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      debugPrint('Save record response: ${response.body}');

      final dynamic decoded = jsonDecode(response.body);

      if (response.statusCode != 200 ||
          decoded is! Map<String, dynamic> ||
          decoded['success'] != true) {
        throw Exception(
          decoded is Map<String, dynamic>
              ? decoded['message']?.toString() ?? 'Save failed.'
              : 'Invalid save response.',
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Record saved successfully.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      showMessage('Save failed: $error', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  InputDecoration fieldDecoration() {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: mintColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: darkMintColor, width: 1.5),
      ),
    );
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    bool requiredField = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 10.5,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            enabled: editMode,
            keyboardType: keyboardType,
            maxLength: maxLength,
            inputFormatters: keyboardType == TextInputType.number
                ? [FilteringTextInputFormatter.digitsOnly]
                : null,
            decoration: fieldDecoration().copyWith(counterText: ''),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12.5,
              color: Colors.black,
            ),
            validator: (String? value) {
              if (!requiredField) {
                return null;
              }

              if (value == null || value.trim().isEmpty) {
                return 'Required';
              }

              if (label.contains('Identification') &&
                  value.trim().length != 12) {
                return 'Enter 12 digits';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget buildDropdown({
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontFamily: 'Fredoka', fontSize: 10.5),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value: services.contains(value) ? value : null,
            decoration: fieldDecoration(),
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 12.5,
              color: Colors.black,
            ),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            items: services.map((String service) {
              return DropdownMenuItem<String>(
                value: service,
                child: Text(service),
              );
            }).toList(),
            onChanged: editMode ? onChanged : null,
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 16, 18, 0),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Center(
                child: Text(
                  'Record',
                  style: TextStyle(
                    fontFamily: 'Fredoka',
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Positioned(
                left: 0,
                child: IconButton(
                  tooltip: 'Back',
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 21),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(width: double.infinity, height: 2.5, color: Colors.black),
        ],
      ),
    );
  }

  Widget buildUserSection() {
    return Column(
      children: [
        Text(
          widget.isExistingUser
              ? userNameController.text.isEmpty
                    ? 'User Record'
                    : userNameController.text
              : 'User',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        buildTextField(
          label: 'Name',
          controller: userNameController,
          requiredField: true,
        ),
        buildTextField(
          label: 'Identification card no.',
          controller: userIcController,
          keyboardType: TextInputType.number,
          maxLength: 12,
          requiredField: true,
        ),
        buildTextField(
          label: 'Phone',
          controller: userPhoneController,
          keyboardType: TextInputType.phone,
          maxLength: 11,
          requiredField: true,
        ),
        buildTextField(
          label: 'Email',
          controller: userEmailController,
          keyboardType: TextInputType.emailAddress,
          requiredField: true,
        ),
      ],
    );
  }

  Widget buildFamilySection({
    required String title,
    required TextEditingController nameController,
    required TextEditingController icController,
    required TextEditingController ageController,
    required String? service,
    required ValueChanged<String?> onServiceChanged,
  }) {
    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 9),
        buildTextField(label: 'Name', controller: nameController),
        buildTextField(
          label: 'Identification card no.',
          controller: icController,
          keyboardType: TextInputType.number,
          maxLength: 12,
        ),
        buildTextField(
          label: 'Age',
          controller: ageController,
          keyboardType: TextInputType.number,
          maxLength: 3,
        ),
        buildDropdown(
          label: 'Service',
          value: service,
          onChanged: onServiceChanged,
        ),
      ],
    );
  }

  Widget buildBottomActions() {
    if (!widget.isExistingUser) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              'Back',
              style: TextStyle(
                fontFamily: 'Fredoka',
                color: darkMintColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(
            width: 92,
            height: 36,
            child: FilledButton(
              onPressed: isSaving ? null : saveRecord,
              style: FilledButton.styleFrom(
                backgroundColor: blueColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Submit',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () {
            setState(() {
              editMode = true;
            });
          },
          child: Text(
            editMode ? 'Editing' : 'Edit',
            style: const TextStyle(
              fontFamily: 'Fredoka',
              color: darkMintColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (editMode)
          SizedBox(
            width: 92,
            height: 36,
            child: FilledButton(
              onPressed: isSaving ? null : saveRecord,
              style: FilledButton.styleFrom(
                backgroundColor: blueColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              child: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save',
                      style: TextStyle(
                        fontFamily: 'Fredoka',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          )
        else
          TextButton(
            onPressed: () {
              setState(() {
                editMode = true;
              });

              showMessage('You can now add or edit family information.');
            },
            child: const Text(
              'Add',
              style: TextStyle(
                fontFamily: 'Fredoka',
                color: darkMintColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            if (isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: darkMintColor),
                ),
              )
            else
              Expanded(
                child: Form(
                  key: formKey,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 17, 22, 24),
                    children: [
                      buildUserSection(),
                      const SizedBox(height: 18),
                      buildFamilySection(
                        title: widget.isExistingUser
                            ? '${userNameController.text}\'s Dad'
                            : 'Dad',
                        nameController: dadNameController,
                        icController: dadIcController,
                        ageController: dadAgeController,
                        service: dadService,
                        onServiceChanged: (String? value) {
                          setState(() {
                            dadService = value;
                          });
                        },
                      ),
                      const SizedBox(height: 18),
                      buildFamilySection(
                        title: widget.isExistingUser
                            ? '${userNameController.text}\'s Mom'
                            : 'Mom',
                        nameController: momNameController,
                        icController: momIcController,
                        ageController: momAgeController,
                        service: momService,
                        onServiceChanged: (String? value) {
                          setState(() {
                            momService = value;
                          });
                        },
                      ),
                      const SizedBox(height: 18),
                      buildBottomActions(),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
