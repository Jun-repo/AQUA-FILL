import 'dart:convert';
import 'package:aqual_fill/authentication/forgot_password_page.dart';
import 'package:aqual_fill/helper/snackbar_helper.dart';
import 'package:aqual_fill/home/business_owner_home_page.dart';
import 'package:aqual_fill/home/consumer_home_page.dart';
import 'package:aqual_fill/home/riders_home_page.dart';
import 'package:aqual_fill/pages/business_info_form_page.dart';
import 'package:aqual_fill/pages/business_pending_approval_page.dart';
import 'package:aqual_fill/authentication/sign_up_page.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage>
    with SingleTickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  int _selectedRoleIndex = 0; // 0 = Consumer, 1 = Business Owner, 2 = Rider
  final List<String> roles = ["Consumer", "Business Owner", "Rider"];

  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Animation setup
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_formKey.currentState!.validate()) {
      final supabase = Supabase.instance.client;

      EasyLoading.show(status: 'Login...');

      // Hash password
      final passwordBytes = utf8.encode(_passwordController.text);
      final hashedPassword = sha256.convert(passwordBytes).toString();

      try {
        // Fetch user by email or username
        final data = await supabase
            .from('users')
            .select()
            .or(
              'username.eq.${_emailController.text.trim()},email.eq.${_emailController.text.trim()}',
            )
            .eq('password', hashedPassword)
            .maybeSingle();

        EasyLoading.dismiss();

        if (data == null) {
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "Invalid credentials",
              backgroundColor: Colors.redAccent,
            );
          }
          return;
        }

        // Get user role from database
        final userRole = data['role'] ?? 'consumer';

        // Map selected tab index to role string
        String selectedRole;
        switch (_selectedRoleIndex) {
          case 1:
            selectedRole = 'business owner';
            break;
          case 2:
            selectedRole = 'rider';
            break;
          default:
            selectedRole = 'consumer';
        }

        // Check if selected role matches user's role
        if (userRole != selectedRole) {
          if (mounted) {
            SnackbarHelper.showFloatingSnackBar(
              context,
              "Selected role does not match your account",
              backgroundColor: Colors.redAccent,
            );
          }
          return;
        }

        // Role matches, proceed to login
        if (mounted) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Login Successful!",
            backgroundColor: const Color.fromARGB(255, 8, 144, 255),
          );

          Widget homePage;
          switch (userRole) {
            case 'business owner':
              // Check if business owner has a station registered
              final station = await supabase
                  .from('water_stations')
                  .select()
                  .eq('owner_id', data['id'])
                  .maybeSingle();

              if (station == null) {
                // No business info yet → go to business registration form
                homePage = BusinessInfoFormPage(userData: data);
              } else if (station['is_approved'] == false) {
                // Station exists but pending approval
                homePage = BusinessPendingApprovalPage(stationData: station);
              } else {
                // Approved business → go to dashboard
                homePage = BusinessOwnerHomePage(userData: data);
              }
              break;

            case 'rider':
              homePage = RiderHomePage(userData: data);
              break;
            default:
              homePage = ConsumerHomePage(userData: data);
          }

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => homePage),
            );
          }
        }
      } catch (e) {
        EasyLoading.dismiss();
        if (mounted) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Server Error: $e",
            backgroundColor: Colors.redAccent,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 60),
                const Text(
                  "LOG IN",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Hi! Welcome back, you’ve been missed",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 24),

                // Role Tabs
                _buildRoleTabs(),

                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel("Username or Email"),
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          hintText: "Enter username or Email",
                          hintStyle: TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(2.0),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildLabel("Password"),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          hintText: "********",
                          hintStyle: TextStyle(color: Colors.grey),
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
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ForgotPasswordPage(),
                              ),
                            );
                          },
                          child: const Text(
                            "Forgot Password?",
                            style: TextStyle(
                              color: Colors.black54,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            255,
                            8,
                            144,
                            255,
                          ),
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(2.0),
                          ),
                        ),
                        child: const Text(
                          'Login',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Don't have an account? "),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const SignUpPage(),
                                ),
                              );
                            },
                            child: const Text(
                              "Register",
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
