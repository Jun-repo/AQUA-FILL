// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:aqual_fill/authentication/email_otp_helper.dart';
import 'package:aqual_fill/helper/snackbar_helper.dart';
import 'package:aqual_fill/authentication/sign_in_page.dart';
import 'package:aqual_fill/authentication/verify_new_user_page.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crypto/crypto.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  int _selectedRoleIndex = 0; // 0 = Consumer, 1 = Business Owner
  final List<String> roles = ["Consumer", "Business Owner"];

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _buildRoleTabs() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(2),
      ),
      margin: const EdgeInsets.only(bottom: 24, left: 12, right: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(roles.length, (index) {
          final isActive = _selectedRoleIndex == index;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedRoleIndex = index;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? Colors.blue : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                roles[index],
                style: TextStyle(
                  color: isActive ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      final supabase = Supabase.instance.client;

      // Hash password
      final passwordBytes = utf8.encode(_passwordController.text);
      final hashedPassword = sha256.convert(passwordBytes).toString();

      final selectedRole = roles[_selectedRoleIndex].toLowerCase();

      try {
        EasyLoading.show(status: 'Creating account...');

        final inserted = await supabase
            .from('users')
            .insert({
              'first_name': _firstNameController.text.trim(),
              'last_name': _lastNameController.text.trim(),
              'username': _usernameController.text.trim(),
              'phone_number': _phoneController.text,
              'email': _emailController.text.trim(),
              'password': hashedPassword,
              'role': selectedRole,
            })
            .select()
            .maybeSingle();

        EasyLoading.dismiss();

        if (inserted == null) {
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "Please try again!",
              backgroundColor: Colors.redAccent,
            );
          }
          return;
        }

        if (mounted) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Sign Up Successful!",
            backgroundColor: Colors.green,
          );

          // Send OTP verification (optional)
          final emailOTP = EmailOTPHelper.configureEmailOTP();
          EasyLoading.show(status: 'Sending OTP...');
          final sent = await EmailOTP.sendOTP(
            email: _emailController.text.trim(),
          );
          EasyLoading.dismiss();

          if (sent && mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => VerifyNewUserPage(
                  userData: inserted,
                  emailOTP: emailOTP,
                  email: _emailController.text.trim(),
                ),
              ),
            );
          } else if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "Failed to send verification code",
              backgroundColor: Colors.red,
            );
          }
        }
      } catch (e) {
        EasyLoading.dismiss();
        // Handle unique constraint violation
        if (e.toString().contains('users_username_key')) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Username already exists",
            backgroundColor: Colors.redAccent,
          );
        } else if (e.toString().contains('users_email_key')) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Email already exists",
            backgroundColor: Colors.redAccent,
          );
        } else {
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              'Server Error 404: $e',
              backgroundColor: Colors.redAccent,
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(position: _slideAnimation, child: child),
            );
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 40),
                  const Center(
                    child: Text(
                      "REGISTER NOW",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      "Fill your information below or register",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Role selection
                  _buildRoleTabs(),

                  // User info fields
                  _buildLabel("First Name"),
                  TextFormField(
                    controller: _firstNameController,
                    decoration: _inputDecoration("Enter first name"),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? "Enter first name" : null,
                  ),
                  _buildLabel("Last Name"),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: _inputDecoration("Enter last name"),
                  ),
                  _buildLabel("Username"),
                  TextFormField(
                    controller: _usernameController,
                    decoration: _inputDecoration("Enter Username"),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? "Enter username" : null,
                  ),
                  _buildLabel("Phone Number"),
                  IntlPhoneField(
                    controller: _phoneController,
                    initialCountryCode: "PH",
                    decoration: _inputDecoration("Enter phone number"),
                  ),
                  _buildLabel("Email"),
                  TextFormField(
                    controller: _emailController,
                    decoration: _inputDecoration("example@gmail.com"),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Enter email";
                      if (!RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      ).hasMatch(v)) {
                        return "Enter valid email";
                      }
                      return null;
                    },
                  ),
                  _buildLabel("Password"),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      hintText: "********",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(2.0),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: Colors.grey,
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Enter password";
                      if (v.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _signUp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 8, 144, 255),
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                    ),
                    child: const Text(
                      "Register",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? "),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignInPage(),
                          ),
                        ),
                        child: const Text(
                          "Login",
                          style: TextStyle(
                            color: Color.fromARGB(255, 8, 144, 255),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.grey),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2.0),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6.0, top: 16.0),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
    ),
  );
}
