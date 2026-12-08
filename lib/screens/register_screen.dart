import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  String? gender;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final mobileController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'Create Account',
          style: TextStyle(color: AppColors.dark, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: AppColors.dark),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Enjoy Food Of Foodgo!',
                  style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Create your account.',
                  style: TextStyle(color: AppColors.grey),
                ),

                const SizedBox(height: 30),

                const Text('Full Name'),
                const SizedBox(height: 8),

                CustomTextField(
                  hint: 'Enter your name',
                  icon: Icons.person_outline,
                  controller: nameController,
                ),

                const SizedBox(height: 18),

                const Text('Email Address'),
                const SizedBox(height: 8),

                CustomTextField(
                  hint: 'Enter your email',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  controller: emailController,
                ),

                const SizedBox(height: 18),

                const Text('Mobile Number'),
                const SizedBox(height: 8),

                CustomTextField(
                  hint: 'Enter mobile number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  controller: mobileController,
                ),

                const SizedBox(height: 18),

                const Text('Password'),
                const SizedBox(height: 8),

                CustomTextField(
                  hint: 'Create password',
                  icon: Icons.lock_outline,
                  obscureText: true,
                  controller: passwordController,
                ),

                const SizedBox(height: 18),

                const Text('Gender'),
                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  value: gender,
                  decoration: InputDecoration(
                    hintText: 'Select gender',
                    prefixIcon: const Icon(Icons.person),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'male', child: Text('Male')),
                    DropdownMenuItem(value: 'female', child: Text('Female')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      gender = value;
                    });
                  },
                  validator: (value) {
                    if (value == null) {
                      return 'Please select gender';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                CustomButton(
                  title: isLoading ? 'Please wait...' : 'Create Account',
                  onPressed: isLoading
                      ? () {}
                      : () async {
                          if (!_formKey.currentState!.validate()) return;

                          if (gender == null) return;

                          setState(() => isLoading = true);

                          try {
                            await AuthService.register(
                              name: nameController.text.trim(),
                              email: emailController.text.trim(),
                              password: passwordController.text,
                              mobile: mobileController.text.trim(),
                              gender: gender!,
                            );

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Registration successful! Please login.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );

                            Navigator.pop(context);
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  e.toString().replaceFirst('Exception: ', ''),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => isLoading = false);
                            }
                          }
                        },
                ),

                const SizedBox(height: 20),

                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text(
                      'Already have Account? Login',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
