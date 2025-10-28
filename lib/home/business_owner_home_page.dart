// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:aqual_fill/navigation/add_rider_page.dart';
import 'package:aqual_fill/pages/add_product_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BusinessOwnerHomePage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const BusinessOwnerHomePage({super.key, required this.userData});

  @override
  State<BusinessOwnerHomePage> createState() => _BusinessOwnerHomePageState();
}

class _BusinessOwnerHomePageState extends State<BusinessOwnerHomePage> {
  Map<String, dynamic> station = {};
  final supabase = Supabase.instance.client;
  int _currentIndex = 0;

  // Asset paths
  final String profileImagePath = 'assets/icons/profile_placeholder.png';
  final String businessBannerPath = 'assets/icons/banner_placeholder.png';

  // Manage items data
  final List<Map<String, dynamic>> manageItems = [
    {
      'name': 'Orders',
      'icon': 'assets/icons/orders_icon.png',
      'color': Colors.blue,
      'route': 'orders',
    },
    {
      'name': 'Delivered',
      'icon': 'assets/icons/delivered_icon.png',
      'color': Colors.green,
      'route': 'delivered',
    },
    {
      'name': 'Coupon',
      'icon': 'assets/icons/coupon_icon.png',
      'color': Colors.orange,
      'route': 'coupon',
    },
    {
      'name': 'Rider',
      'icon': 'assets/icons/rider_icon.png',
      'color': Colors.purple,
      'route': 'rider',
    },
    {
      'name': 'Product',
      'icon': 'assets/icons/product_icon.png',
      'color': Colors.teal,
      'route': 'product',
    },
    {
      'name': 'Product',
      'icon': 'assets/icons/transaction_icon.png',
      'color': Colors.red,
      'route': 'product',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadBusinessData();
  }

  Future<void> _loadBusinessData() async {
    EasyLoading.show(status: 'Loading...');
    try {
      final response = await supabase
          .from('water_stations')
          .select()
          .eq('owner_id', widget.userData['id'])
          .maybeSingle();

      if (response != null) {
        setState(() {
          station = response;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to load data: $e')));
      }
    } finally {
      EasyLoading.dismiss();
    }
  }

  Future<void> _refreshData() async {
    await _loadBusinessData();
  }

  void _navigateToManageItem(String route) {
    // Handle navigation for each manage item
    switch (route) {
      case 'orders':
        // Navigate to orders page
        break;
      case 'delivered':
        // Navigate to delivered orders page
        break;
      case 'coupon':
        // Navigate to coupon management page
        break;
      case 'rider':
        // Navigate to rider management page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AddRiderPage(ownerId: widget.userData['id']),
          ),
        );
        break;
      case 'product':
        // Navigate to product management page
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AddProductPage(ownerId: widget.userData['id']),
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileImage = widget.userData['profile_image'];
    final businessBanner = station['banner'];
    final businessName = station['name'] ?? "Your Business";
    final businessDetails =
        station['business_details'] ?? "Find services, food, & places";

    return Scaffold(
      backgroundColor: Colors.grey[200],
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          child: CustomScrollView(
            slivers: [
              // Header Section
              SliverAppBar(
                expandedHeight: 200,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    children: [
                      // Banner Image or Gradient Background
                      businessBanner != null
                          ? Image.network(businessBanner, fit: BoxFit.cover)
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.blue[800]!,
                                    Colors.blue[600]!,
                                  ],
                                ),
                              ),
                            ),
                      // Dark overlay for better text readability
                      Container(color: Colors.black.withOpacity(0.3)),
                      // Content
                      Positioned(
                        top: 20,
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  businessName,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  businessDetails,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            CircleAvatar(
                              radius: 35,
                              backgroundColor: Colors.white,
                              child: ClipOval(
                                child: profileImage != null
                                    ? Image.network(
                                        profileImage,
                                        fit: BoxFit.fitHeight,
                                        width: 45,
                                        height: 45,
                                      )
                                    : Image.asset(
                                        profileImagePath,
                                        fit: BoxFit.fitHeight,
                                        width: 45,
                                        height: 45,
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Income Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Income',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          '₱ 1430.67',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Manage Grid
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manage',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 16),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.9,
                        ),
                        itemCount: manageItems.length,
                        itemBuilder: (context, index) {
                          final item = manageItems[index];
                          return GestureDetector(
                            onTap: () => _navigateToManageItem(item['route']),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 8,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 70,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      color: item['color'].withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Center(
                                      child: Image.asset(
                                        item['icon'],
                                        width: 40,
                                        height: 40,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    item['name'],
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 8),
                    ],
                  ),
                ),
              ),

              // Quick Actions Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick Actions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final added = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddProductPage(
                                        ownerId: widget.userData['id'],
                                      ),
                                    ),
                                  );

                                  if (added == true) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Product added successfully!',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: Icon(Icons.add, size: 24),
                                label: Text(
                                  "Add Product",
                                  style: TextStyle(fontSize: 16),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blueAccent,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 16,
                                    horizontal: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () async {
                                  final created = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddRiderPage(
                                        ownerId: widget.userData['id'],
                                      ),
                                    ),
                                  );

                                  if (created == true) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Rider added successfully!',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                icon: Icon(Icons.person_add, size: 24),
                                label: Text(
                                  "Add Rider",
                                  style: TextStyle(fontSize: 16),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 16,
                                    horizontal: 8,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomAppBar(
          height: 70,
          padding: EdgeInsets.symmetric(horizontal: 8),
          color: Colors.white,
          shape: CircularNotchedRectangle(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Home
              IconButton(
                icon: Icon(
                  Icons.home,
                  size: 28,
                  color: _currentIndex == 0 ? Colors.blueAccent : Colors.grey,
                ),
                onPressed: () {
                  setState(() {
                    _currentIndex = 0;
                  });
                },
              ),
              // Shop
              IconButton(
                icon: Icon(
                  Icons.shopping_cart,
                  size: 28,
                  color: _currentIndex == 1 ? Colors.blueAccent : Colors.grey,
                ),
                onPressed: () {},
              ),
              // Spacer for the center button
              SizedBox(width: 40),
              // Chats
              IconButton(
                icon: Icon(
                  Icons.chat,
                  size: 28,
                  color: _currentIndex == 2 ? Colors.blueAccent : Colors.grey,
                ),
                onPressed: () {},
              ),
              // Profile
              IconButton(
                icon: Icon(
                  Icons.person,
                  size: 28,
                  color: _currentIndex == 3 ? Colors.blueAccent : Colors.grey,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final added = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddProductPage(ownerId: widget.userData['id']),
            ),
          );

          if (added == true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Product added successfully!')),
            );
          }
        },
        backgroundColor: Colors.blueAccent,
        elevation: 4,
        shape: CircleBorder(),
        child: Icon(Icons.add, size: 32, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
