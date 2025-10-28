import 'package:flutter/material.dart';

class ConsumerProfilePage extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const ConsumerProfilePage({super.key, this.userData});

  @override
  State<ConsumerProfilePage> createState() => _ConsumerProfilePageState();
}

class _ConsumerProfilePageState extends State<ConsumerProfilePage> {
  int _selectedTab = 0; // 0 = Orders, 1 = Stations, 2 = Addresses

  @override
  Widget build(BuildContext context) {
    final user = widget.userData ?? {};
    final fullName = "${user['first_name'] ?? ''} ${user['last_name'] ?? ''}"
        .trim();
    final profileImage = user['profile_image'];

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      body: SafeArea(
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
            // Profile Section
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage:
                        profileImage != null && profileImage.isNotEmpty
                        ? NetworkImage(profileImage)
                        : null,
                    child: profileImage == null || profileImage.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 40,
                            color: Colors.white,
                          )
                        : null,
                  ),
                  const SizedBox(height: 8),

                  Text(
                    fullName.isNotEmpty ? fullName : "Consumer User",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Tabs
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _tabButton("Orders", 0),
                  _tabButton("Stations You Buy", 1),
                  _tabButton("Addresses", 2),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Tab Content
            Expanded(
              child: IndexedStack(
                index: _selectedTab,
                children: [_ordersTab(), _stationsTab(), _addressesTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tab button
  Widget _tabButton(String label, int index) {
    final bool isActive = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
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
      ),
    );
  }

  // Orders Tab → tracking cards
  Widget _ordersTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Deliver example
        _orderTrackingCard(
          stationName: "AquaPure Station",
          stationImage: "assets/images/station_profile.jpg",
          orderType: "Deliver",
          orderNumber: "#102938",
          totalPrice: 85,
          items: const [
            {"qty": 2, "size": "7.5 L"},
            {"qty": 1, "size": "18 L"},
          ],
          statusSteps: const [
            "Order Placed",
            "In Progress",
            "Out for Delivery",
            "Delivered",
          ],
          currentStep: 2,
        ),

        const SizedBox(height: 16),

        // Refill example
        _orderTrackingCard(
          stationName: "Crystal Water Hub",
          stationImage: "assets/images/station_profile2.jpg",
          orderType: "Refill",
          orderNumber: "#204587",
          totalPrice: 45,
          items: const [
            {"qty": 3, "size": "5 L"},
          ],
          statusSteps: const [
            "Order Placed",
            "Ready for Refill",
            "Refilled",
            "Completed",
          ],
          currentStep: 1,
        ),

        const SizedBox(height: 16),

        // Pickup example
        _orderTrackingCard(
          stationName: "BlueDrop Station",
          stationImage: "assets/images/station_profile3.jpg",
          orderType: "Pickup",
          orderNumber: "#305612",
          totalPrice: 60,
          items: const [
            {"qty": 1, "size": "18 L"},
            {"qty": 2, "size": "7.5 L"},
          ],
          statusSteps: const [
            "Order Placed",
            "Ready for Pickup",
            "Picked Up",
            "Completed",
          ],
          currentStep: 0,
        ),
      ],
    );
  }

  // Stations tab
  Widget _stationsTab() {
    return Center(
      child: Text("List of stations you ordered from will show here."),
    );
  }

  // Addresses tab
  Widget _addressesTab() {
    return Center(child: Text("Your saved delivery addresses will show here."));
  }

  // Reusable Order Tracking Card
  Widget _orderTrackingCard({
    required String stationName,
    required String stationImage,
    required String orderType, // "Deliver", "Refill", "Pickup"
    required String orderNumber,
    required int totalPrice,
    required List<Map<String, dynamic>> items, // {size, qty}
    required List<String> statusSteps,
    required int currentStep,
  }) {
    // Determine badge color based on order type
    Color badgeColor;
    switch (orderType.toLowerCase()) {
      case 'refill':
        badgeColor = Colors.orange.shade200;
        break;
      case 'pickup':
        badgeColor = Colors.green.shade200;
        break;
      case 'deliver':
      default:
        badgeColor = Colors.blue.shade200;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order type badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(0),
                ),
                child: Text(
                  orderType,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.normal,
                    fontSize: 10,
                  ),
                ),
              ),
              Icon(Icons.square_outlined, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 12),

          // Top row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Station profile image
              CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(stationImage),
              ),
              const SizedBox(width: 12),

              // Station name + total fee
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stationName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Total Fee: ₱$totalPrice",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),

              // Order number on the right
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    orderNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const Text(
                    "Order Number",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          const Divider(height: 20),

          // Items ordered...
          Column(
            children: items.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(color: Colors.grey.shade300, width: 0.8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Size: ${item['size']}",
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: Colors.black87,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 227, 237, 243),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        "Quantity: ${item['qty']}",
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                          color: Colors.blueAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

          const Divider(height: 20),

          // Timeline status...
          Column(
            children: List.generate(statusSteps.length, (index) {
              final isDone = index <= currentStep;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: isDone ? Colors.blue : Colors.grey.shade300,
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (index != statusSteps.length - 1)
                        Container(
                          width: 2,
                          height: 24,
                          color: isDone ? Colors.blue : Colors.grey.shade300,
                        ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        statusSteps[index],
                        style: TextStyle(
                          fontSize: 14,
                          color: isDone ? Colors.black : Colors.grey,
                          fontWeight: isDone
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
