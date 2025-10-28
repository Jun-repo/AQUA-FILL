import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

class DetailStationPage extends StatefulWidget {
  final String name;
  final String address;

  const DetailStationPage({
    super.key,
    required this.name,
    required this.address,
  });

  @override
  State<DetailStationPage> createState() => _DetailStationPageState();
}

class _DetailStationPageState extends State<DetailStationPage> {
  final PageController _pageController = PageController();

  final List<Map<String, dynamic>> jugOptions = [
    {
      "size": "7.5 L",
      "price": 25,
      "images": ["assets/images/jug_7.png", "assets/images/jug_7.png"],
    },
    {
      "size": "18 L",
      "price": 40,
      "images": [
        "assets/images/jug_18.png",
        "assets/images/jug_18.png",
        "assets/images/jug_18.png",
      ],
    },
    {
      "size": "23 L",
      "price": 55,
      "images": ["assets/images/jug_23.png", "assets/images/jug_23.png"],
    },
  ];

  late List<int> quantities;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    quantities = List<int>.filled(jugOptions.length, 0);
  }

  int get totalPrice {
    int total = 0;
    for (int i = 0; i < jugOptions.length; i++) {
      total += (jugOptions[i]["price"] as int) * quantities[i];
    }
    return total;
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri callUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(callUri)) {
      await launchUrl(callUri);
    } else {
      throw 'Could not launch $callUri';
    }
  }

  Future<void> _sendSMS(String phoneNumber) async {
    final Uri smsUri = Uri(scheme: 'sms', path: phoneNumber);
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      throw 'Could not launch $smsUri';
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentImages = List<String>.from(
      jugOptions[selectedIndex]["images"],
    );

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Image carousel as sliver
            SliverToBoxAdapter(
              child: SizedBox(
                height: 400,
                width: double.infinity,
                child: Stack(
                  children: [
                    // Grey background
                    Container(
                      color: Colors.grey.shade300,
                      width: double.infinity,
                      height: double.infinity,
                    ),

                    // PageView images
                    PageView.builder(
                      controller: _pageController,
                      itemCount: currentImages.length,
                      itemBuilder: (context, index) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(0),
                          child: Image.asset(
                            currentImages[index],
                            fit: BoxFit.scaleDown,
                            width: double.infinity,
                          ),
                        );
                      },
                    ),

                    // Smooth page indicator
                    if (currentImages.length > 1)
                      Positioned(
                        bottom: 16,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: SmoothPageIndicator(
                            controller: _pageController,
                            count: currentImages.length,
                            effect: CustomizableEffect(
                              spacing: 6.0,
                              activeDotDecoration: DotDecoration(
                                width: 10,
                                height: 10,
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(5),
                                dotBorder: DotBorder(
                                  width: 1,
                                  color: Colors.black,
                                ),
                              ),
                              dotDecoration: DotDecoration(
                                width: 10,
                                height: 10,
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(5),
                                dotBorder: DotBorder(
                                  width: 1,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Floating Back Button
                    Positioned(
                      top: 16,
                      left: 16,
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
                  ],
                ),
              ),
            ),

            // Station info + sizes
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Profile + station
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundImage: AssetImage(
                          "assets/images/station_profile.jpg",
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: Colors.red,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    widget.address,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Price at the right
                      Text(
                        "₱${jugOptions[selectedIndex]["price"]}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Details
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          "Details\nPurified water available in different jug sizes. "
                          "Delivery service also provided within the nearby area.",
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              _sendSMS(
                                "+639123456789",
                              ); // replace with station's number
                            },
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.blue.shade100,
                              child: Image.asset(
                                "assets/icons/message.png",
                                height: 22,
                                width: 22,
                                color: const Color.fromARGB(255, 36, 36, 36),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: () {
                              _makePhoneCall(
                                "+639123456789",
                              ); // replace with station's number
                            },
                            child: CircleAvatar(
                              radius: 22,
                              backgroundColor: Colors.blue.shade100,
                              child: Image.asset(
                                "assets/icons/call.png",
                                height: 22,
                                width: 22,
                                color: const Color.fromARGB(255, 36, 36, 36),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Sizes
                  const Text(
                    "Select Sizes & Quantity",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  Column(
                    children: List.generate(jugOptions.length, (index) {
                      final jug = jugOptions[index];
                      final qty = quantities[index];
                      final isSelected = index == selectedIndex;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                            _pageController.jumpToPage(0);
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.blue.shade50
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.blue
                                  : Colors.grey.shade300,
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${jug["size"]}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.normal,
                                  color: isSelected
                                      ? Colors.blue
                                      : Colors.black,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      if (qty > 0) {
                                        setState(() {
                                          quantities[index]--;
                                        });
                                      }
                                    },
                                    icon: const Icon(
                                      Icons.remove_circle_outline_rounded,
                                    ),
                                  ),
                                  Text(
                                    "$qty",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.normal,
                                      color: isSelected
                                          ? Colors.blue
                                          : Colors.black,
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        quantities[index]++;
                                      });
                                    },
                                    icon: const Icon(
                                      Icons.add_circle_outline_rounded,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),

      // Fixed bottom bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade300, width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Total: ₱$totalPrice",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton(
              onPressed: () {
                // Place order logic
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              child: const Text(
                "Place Order",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
