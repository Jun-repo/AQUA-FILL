import 'package:aqual_fill/authentication/sign_in_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TermsPrivacyPage extends StatelessWidget {
  final VoidCallback onCompleted;

  const TermsPrivacyPage({super.key, required this.onCompleted});

  void _navigateToSignIn(BuildContext context) {
    // Mark intro as completed and go to sign in
    onCompleted();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const SignInPage()),
    );
  }

  void _declineAndExit() {
    SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(36.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Terms of Service and Privacy Policy',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  fontFamily: 'ProximaNova',
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(
                    '''
Welcome to AquaFill!

By using this app, you agree to our Terms of Service and Privacy Policy. Below is a summary of key points:

Terms of Service
You must use the app in accordance with applicable laws and regulations.
The app is provided "as is" without warranties of any kind.
We reserve the right to update or modify the app and its terms at any time.

Privacy Policy
We collect minimal personal data, such as app usage information, to improve our services.
Your data is not shared with third parties except as required by law.
We use secure methods to protect your data, but no system is completely secure.

By clicking "Accept", you agree to these terms and can proceed to use the app.
                    ''',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      fontFamily: 'ProximaNova',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _declineAndExit,
                    child: Text(
                      'Decline',
                      style: TextStyle(
                        color: Colors.red[600],
                        fontSize: 16,
                        fontFamily: 'ProximaNova',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _navigateToSignIn(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 8, 144, 255),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(2),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'Accept',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontFamily: 'ProximaNova',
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
    );
  }
}
