import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  final Map<String, dynamic>? userData;

  const ProfilePage({super.key, this.userData});

  @override
  Widget build(BuildContext context) {
    final user = userData ?? {};
    final fullName = "${user['first_name'] ?? ''} ${user['last_name'] ?? ''}"
        .trim();
    final profileImage = user['profile_image'];
    final coverImage =
        user['cover_image'] ??
        "https://via.placeholder.com/600x200.png?text=Water+Refilling+Station";

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Back Button
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Align(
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
              ),

              // Cover + Avatar Section
              Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // Cover image
                  Container(
                    height: 160,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: NetworkImage(coverImage),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),

                  // Profile avatar
                  Positioned(
                    bottom: -50,
                    child: CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: Colors.grey.shade300,
                        backgroundImage:
                            profileImage != null && profileImage.isNotEmpty
                            ? NetworkImage(profileImage)
                            : null,
                        child: profileImage == null || profileImage.isEmpty
                            ? const Icon(
                                Icons.local_drink,
                                size: 50,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 60), // space for avatar overlap
              // Profile info + stats + social
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  children: [
                    Text(
                      fullName.isNotEmpty ? fullName : "Water Station Owner",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Water Refilling Station",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),

                    // Stats row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: const [
                        _StatItem(label: "Orders", value: "1,200"),
                        _StatItem(label: "Delivered", value: "850"),
                        _StatItem(label: "Pick-up", value: "350"),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Social icons row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _socialIcon("assets/icons/facebook_icon.png"),
                        _socialIcon("assets/icons/tik_tok_icon.png"),
                        _socialIcon("assets/icons/message_icon.png"),
                        _socialIcon("assets/icons/call_icon.png"),
                        _socialIcon("assets/icons/link_icon.png"),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Tabs (About Station, Services, Reviews)
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _tabButton("About Station", true),
                    _tabButton("Services", false),
                    _tabButton("Reviews", false),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // About Station
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: const Text(
                  "We provide safe and clean drinking water for every household. "
                  "Customers can order for delivery, pick-up, or refill their containers directly at our station. "
                  "Our goal is to make clean water affordable and accessible to the community.",
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Services
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "We offer 💧",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _skillItem("Refill your container"),
                    _skillItem("Water delivery to your home"),
                    _skillItem("Pick-up service for water orders"),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // See Orders button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          child: const Text(
            "See Orders",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // Reusable tab button
  static Widget _tabButton(String label, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? Colors.blue : Colors.transparent,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isActive ? Colors.white : Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // Reusable service item
  static Widget _skillItem(String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  // Reusable social icon (with image asset)
  static Widget _socialIcon(String assetPath) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        shape: BoxShape.circle,
      ),
      child: Image.asset(
        assetPath,
        height: 20,
        width: 20,
        fit: BoxFit.contain,
        color: Colors.black54, // optional tint
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;

  const _StatItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
