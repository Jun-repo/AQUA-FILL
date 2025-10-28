// ignore_for_file: use_build_context_synchronously

import 'package:aqual_fill/helper/snackbar_helper.dart';
import 'package:aqual_fill/authentication/sign_in_page.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class VerifyNewUserPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final EmailOTP emailOTP;
  final String email;

  const VerifyNewUserPage({
    super.key,
    required this.userData,
    required this.emailOTP,
    required this.email,
  });

  @override
  State<VerifyNewUserPage> createState() => _VerifyNewUserPageState();
}

class _VerifyNewUserPageState extends State<VerifyNewUserPage>
    with SingleTickerProviderStateMixin {
  final _codeControllers = List.generate(4, (_) => TextEditingController());
  final _formKey = GlobalKey<FormState>();

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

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
    for (var controller in _codeControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _verifyCode() async {
    final code = _codeControllers.map((c) => c.text).join();

    if (code.length < 4) {
      SnackbarHelper.showFloatingSnackBar(
        context,
        "Enter 4-digit code",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    // Show loading
    EasyLoading.show(status: 'Verifying OTP...');

    final isValid = EmailOTP.verifyOTP(otp: code);

    EasyLoading.dismiss(); // hide loading

    if (isValid) {
      SnackbarHelper.showFloatingSnackBar(
        context,
        "Code verified successfully!",
        backgroundColor: Colors.green,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SignInPage()),
      );
    } else {
      SnackbarHelper.showFloatingSnackBar(
        context,
        "Invalid code, please try again",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Future<void> _resendOTP() async {
    // Show loading
    EasyLoading.show(status: 'Resending OTP...');
    final sent = await EmailOTP.sendOTP(email: widget.email);
    EasyLoading.dismiss(); // hide loading

    if (sent) {
      SnackbarHelper.showFloatingSnackBar(
        context,
        "OTP resent successfully",
        backgroundColor: const Color.fromARGB(255, 8, 144, 255),
      );
    } else {
      SnackbarHelper.showFloatingSnackBar(
        context,
        "Failed to resend OTP",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  Widget _buildCodeBox(int index) {
    return SizedBox(
      width: 60,
      child: TextFormField(
        controller: _codeControllers[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: "",
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(2.0),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context).nextFocus();
          } else if (value.isEmpty && index > 0) {
            FocusScope.of(context).previousFocus();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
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

                const Text(
                  "Verification Code",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "We’ve sent a 4-digit code to your email.\nEnter it below to continue.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 40),

                // Code input fields
                Form(
                  key: _formKey,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(4, (index) => _buildCodeBox(index)),
                  ),
                ),

                const SizedBox(height: 40),

                // Verify button
                ElevatedButton(
                  onPressed: _verifyCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 8, 144, 255),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.0),
                    ),
                  ),
                  child: const Text(
                    "Verify",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 20),

                // Resend OTP button
                TextButton(
                  onPressed: _resendOTP,
                  child: const Text(
                    "Resend Code",
                    style: TextStyle(
                      color: Color.fromARGB(255, 8, 144, 255),
                      fontWeight: FontWeight.w600,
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
