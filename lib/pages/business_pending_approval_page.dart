import 'package:flutter/material.dart';

class BusinessPendingApprovalPage extends StatelessWidget {
  final Map<String, dynamic> stationData;

  const BusinessPendingApprovalPage({super.key, required this.stationData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.pending_actions, size: 100, color: Colors.blue),
              const SizedBox(height: 20),
              const Text(
                "Business Registration Submitted!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text(
                "Your business is currently under review by the admin. You will be notified once it is approved.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () {
                  // Optionally, allow refreshing the approval status
                  Navigator.pop(context);
                },
                child: const Text("Back to Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
