// ignore_for_file: use_build_context_synchronously

import 'package:aqual_fill/authentication/change_password_page.dart';
import 'package:aqual_fill/helper/snackbar_helper.dart';
import 'package:email_otp/email_otp.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class VerifyCodePage extends StatefulWidget {
  final EmailOTP emailOTP;
  final String email; // <-- add this

  const VerifyCodePage({
    super.key,
    required this.emailOTP,
    required this.email,
  });
  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage>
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

    // Single slide animation for all widgets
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
    final code = _codeControllers.map((c) => c.text).join(); // combine 4 digits

    // Show loading
    EasyLoading.show(status: 'Verifying...');

    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // optional slight delay for UX

    final isValid = EmailOTP.verifyOTP(otp: code);

    EasyLoading.dismiss(); // hide loading

    if (isValid) {
      if (mounted) {
        SnackbarHelper.showFloatingSnackBar(
          context,
          "Code verified successfully!",
          backgroundColor: Colors.green,
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChangePasswordPage(email: widget.email),
          ),
        );
      }
    } else {
      if (mounted) {
        SnackbarHelper.showFloatingSnackBar(
          context,
          "Invalid code, please try again",
          backgroundColor: Colors.redAccent,
        );
      }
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
        validator: (value) => (value == null || value.isEmpty) ? "" : null,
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
                  "Verification Code",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),

                // Description
                const Text(
                  "We’ve sent a code to your email.\nEnter the 4-digit code below:",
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
                  onPressed: () async {
                    final sent = await EmailOTP.sendOTP(email: widget.email);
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
                  },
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
