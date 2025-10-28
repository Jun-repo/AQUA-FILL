import 'package:aqual_fill/authentication/sign_in_page.dart';
import 'package:aqual_fill/home/business_owner_home_page.dart';
import 'package:aqual_fill/home/consumer_home_page.dart';
import 'package:aqual_fill/home/riders_home_page.dart';
import 'package:aqual_fill/intro_page.dart';
import 'package:aqual_fill/pages/business_info_form_page.dart';
import 'package:aqual_fill/pages/business_pending_approval_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://cnqahdbvgxcmpryzxcle.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNucWFoZGJ2Z3hjbXByeXp4Y2xlIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTU2NjEyNDcsImV4cCI6MjA3MTIzNzI0N30.pEQLd9nZCUu1hSmySt4Wz5cqmSvVVBRCvDzz-BU5Jd4',
  );
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  bool _hasSeenIntro = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
    _supabase.auth.onAuthStateChange.listen((data) {
      setState(() {});
    });
  }

  Future<void> _initializeApp() async {
    // Check if user has seen intro/terms (you might want to store this in shared preferences)
    // For now, we'll assume they need to see it unless they're already logged in

    // Check if user is already logged in
    final session = _supabase.auth.currentSession;

    setState(() {
      _hasSeenIntro = session != null; // If logged in, skip intro
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Color.fromARGB(255, 8, 144, 255),
              ),
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: EasyLoading.init(),
      home: _buildHomePage(),
    );
  }

  Widget _buildHomePage() {
    // If user hasn't seen intro/terms, show intro page
    if (!_hasSeenIntro) {
      return IntroPage(
        onCompleted: () {
          setState(() {
            _hasSeenIntro = true;
          });
        },
      );
    }

    // Check authentication state
    final session = _supabase.auth.currentSession;

    if (session == null) {
      // User is not logged in, show sign in page
      return SignInPage();
    } else {
      // User is logged in, determine which home page to show based on user data
      return FutureBuilder(
        future: _getUserData(session.user.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color.fromARGB(255, 8, 144, 255),
                  ),
                ),
              ),
            );
          }

          if (snapshot.hasError) {
            return Scaffold(
              body: Center(child: Text('Error loading user data')),
            );
          }

          final userData = snapshot.data;
          if (userData == null) {
            return SignInPage(); // Fallback to sign in if user data not found
          }

          return _buildUserHomePage(userData);
        },
      );
    }
  }

  Future<Map<String, dynamic>?> _getUserData(String userId) async {
    try {
      final response = await _supabase
          .from('users')
          .select()
          .eq('id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching user data: $e');
      }
      return null;
    }
  }

  Widget _buildUserHomePage(Map<String, dynamic> userData) {
    final userRole = userData['role'] ?? 'consumer';

    switch (userRole) {
      case 'business owner':
        return FutureBuilder(
          future: _getBusinessData(userData['id']),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Scaffold(
                backgroundColor: Colors.white,
                body: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color.fromARGB(255, 8, 144, 255),
                    ),
                  ),
                ),
              );
            }

            if (snapshot.hasData) {
              final businessData = snapshot.data;
              if (businessData == null) {
                // No business info yet
                return BusinessInfoFormPage(userData: userData);
              } else if (businessData['is_approved'] == false) {
                // Pending approval
                return BusinessPendingApprovalPage(stationData: businessData);
              } else {
                // Approved business
                return BusinessOwnerHomePage(userData: userData);
              }
            }

            return BusinessInfoFormPage(userData: userData);
          },
        );

      case 'rider':
        return RiderHomePage(userData: userData);

      default:
        return ConsumerHomePage(userData: userData);
    }
  }

  Future<Map<String, dynamic>?> _getBusinessData(String ownerId) async {
    try {
      final response = await _supabase
          .from('water_stations')
          .select()
          .eq('owner_id', ownerId)
          .maybeSingle();
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching business data: $e');
      }
      return null;
    }
  }
}
