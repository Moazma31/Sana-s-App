import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../auth_controller.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final auth = Get.find<AuthController>();

  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirmPassword = TextEditingController();

  String bloodGroup = 'A+';

  final groups = [
    'A+', 'A-', 'B+', 'B-',
    'AB+', 'AB-', 'O+', 'O-',
  ];

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    phone.dispose();
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  Future<void> signup() async {
    if (name.text.trim().isEmpty ||
        !GetUtils.isEmail(email.text.trim()) ||
        phone.text.trim().isEmpty ||
        password.text.length < 6 ||
        password.text != confirmPassword.text) {
      Get.snackbar(
        'Error',
        'Please check all fields and passwords.',
      );
      return;
    }

    final success = await auth.registerUser(
      name: name.text.trim(),
      email: email.text.trim(),
      phone: phone.text.trim(),
      password: password.text,
      bloodGroup: bloodGroup,
    );

    if (success != null) {
      Get.offAllNamed('/email-verification');
    }
  }

  Widget input(
      TextEditingController controller,
      String label, {
        bool secret = false,
        TextInputType? type,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: TextField(
        controller: controller,
        obscureText: secret,
        keyboardType: type,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9D1426),
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: const Color(0xFF9D1426),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            input(name, 'Full Name'),
            input(
              email,
              'Email',
              type: TextInputType.emailAddress,
            ),
            input(
              phone,
              'Phone Number',
              type: TextInputType.phone,
            ),
            input(password, 'Password', secret: true),
            input(
              confirmPassword,
              'Confirm Password',
              secret: true,
            ),
            DropdownButtonFormField<String>(
              value: bloodGroup,
              decoration: const InputDecoration(
                labelText: 'Blood Group',
                filled: true,
                fillColor: Colors.white,
              ),
              items: groups.map((group) {
                return DropdownMenuItem(
                  value: group,
                  child: Text(group),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => bloodGroup = value);
                }
              },
            ),
            const SizedBox(height: 20),
            Obx(
                  () => SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                  auth.isLoading.value ? null : signup,
                  child: auth.isLoading.value
                      ? const CircularProgressIndicator()
                      : const Text('Create Account'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}