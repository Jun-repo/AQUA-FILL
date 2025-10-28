import 'package:aqual_fill/authentication/email_otp_helper.dart';
import 'package:aqual_fill/helper/snackbar_helper.dart';
import 'package:aqual_fill/authentication/verify_code_page.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Single Animation Controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_formKey.currentState!.validate()) {
      final email = _emailController.text.trim();

      EasyLoading.show(status: 'Checking user...');

      try {
        final supabase = Supabase.instance.client;

        // Check if user exists
        final response = await supabase
            .from('users')
            .select()
            .eq('email', email)
            .maybeSingle(); // returns null if no user

        if (response == null) {
          EasyLoading.dismiss();
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "No account found with this email",
              backgroundColor: Colors.red,
            );
          }
          return;
        }

        EasyLoading.show(status: 'Sending code...');

        // Configure EmailOTP
        final emailOTP = EmailOTPHelper.configureEmailOTP();

        final bool result = await EmailOTP.sendOTP(email: email);

        EasyLoading.dismiss(); // Dismiss loading

        if (result) {
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "Verification code sent to your email",
              backgroundColor: Colors.green,
            );

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    VerifyCodePage(emailOTP: emailOTP, email: email),
              ),
            );
          }
        } else {
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "Failed to send verification code",
            );
          }
        }
      } catch (e) {
        EasyLoading.dismiss(); // Dismiss loading in case of error
        if (mounted) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "An error occurred. Please try again!",
          );
        }
      }
    }
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Back Button
                Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1.5,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Icon(Icons.arrow_back, size: 24),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Title
                const Text(
                  "Forgot Password",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),

                // Description
                const Text(
                  "Enter your email address and we’ll send you a code to reset your password.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Email"),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: "example@gmail.com",
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(2.0),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your email";
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                          ).hasMatch(value)) {
                            return "Please enter a valid email";
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Send Code Button
                ElevatedButton(
                  onPressed: _sendCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 8, 144, 255),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                  child: const Text(
                    "Send Code",
                    style: TextStyle(color: Colors.white, fontSize: 16),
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
