// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class RiderHomePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const RiderHomePage({super.key, required this.userData});

  @override
  State<RiderHomePage> createState() => _RiderHomePageState();
}

class _RiderHomePageState extends State<RiderHomePage>
    with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final Location _location = Location();
  final supabase = Supabase.instance.client;

  LatLng? _currentLocation;
  bool _loading = true;
  bool _permissionDenied = false;

  File? _selectedImage;
  String? _profileImageUrl;

  bool _expandedPanel = false;
  List<dynamic> _orders = [];

  final String _mapboxToken =
      "pk.eyJ1IjoiYWl6YWRheWFuIiwiYSI6ImNtZ24zNHNhdzA5OWkybXBrMWc1emtwNjIifQ.N25-OonCfB4c_ltd-b04rw";

  @override
  void initState() {
    super.initState();
    _profileImageUrl = widget.userData['profile_image'];
    _requestLocationPermission();
    _loadOrders();
  }

  Future<void> _requestLocationPermission() async {
    bool serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        setState(() => _permissionDenied = true);
        return;
      }
    }

    PermissionStatus permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        setState(() => _permissionDenied = true);
        return;
      }
    }

    final locData = await _location.getLocation();
    setState(() {
      _currentLocation = LatLng(locData.latitude!, locData.longitude!);
      _loading = false;
      _permissionDenied = false;
    });
  }

  // 🧭 Smooth recenter map animation
  Future<void> _recenterMap() async {
    final locData = await _location.getLocation();
    if (locData.latitude == null || locData.longitude == null) return;
    final newCenter = LatLng(locData.latitude!, locData.longitude!);
    final oldCenter = _mapController.camera.center;

    final controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    final latTween = Tween(begin: oldCenter.latitude, end: newCenter.latitude);
    final lngTween = Tween(
      begin: oldCenter.longitude,
      end: newCenter.longitude,
    );
    final zoomTween = Tween(begin: _mapController.camera.zoom, end: 17.0);

    controller.addListener(() {
      _mapController.move(
        LatLng(latTween.evaluate(controller), lngTween.evaluate(controller)),
        zoomTween.evaluate(controller),
      );
    });
    controller.forward();
    setState(() => _currentLocation = newCenter);
  }

  // 📸 Upload profile photo
  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _selectedImage = File(picked.path));
    EasyLoading.show(status: 'Uploading...');

    try {
      final riderId = widget.userData['id'];
      final fileExt = picked.path.split('.').last;
      final fileName = 'rider_${riderId}_profile.$fileExt';
      final filePath = 'riders/$fileName';

      await supabase.storage
          .from('rider-avatars')
          .upload(
            filePath,
            _selectedImage!,
            fileOptions: const FileOptions(upsert: true),
          );

      final publicUrl = supabase.storage
          .from('rider-avatars')
          .getPublicUrl(filePath);

      await supabase
          .from('users')
          .update({'profile_image': publicUrl})
          .eq('id', riderId);

      setState(() => _profileImageUrl = publicUrl);
      EasyLoading.dismiss();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile image updated successfully!")),
      );
    } catch (e) {
      EasyLoading.dismiss();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Image upload failed: $e")));
    }
  }

  Future<void> _loadOrders() async {
    EasyLoading.show(status: 'Loading orders...');
    try {
      final response = await supabase
          .from('station_orders')
          .select(
            'id, status, total_price, address, quantity, water_stations(name), users!station_orders_consumer_id_fkey(first_name, last_name)',
          )
          .eq('rider_id', widget.userData['id'])
          .order('created_at', ascending: false);

      EasyLoading.dismiss();
      setState(() => _orders = response as List<dynamic>);
    } catch (e) {
      EasyLoading.dismiss();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to load orders: $e")));
    }
  }

  void _toggleExpandPanel() {
    setState(() => _expandedPanel = !_expandedPanel);
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionDenied) {
      return const Scaffold(
        body: Center(child: Text("Location permission required.")),
      );
    }

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    double panelHeight = _expandedPanel
        ? MediaQuery.of(context).size.height * 0.85
        : 250;
    double mapBottomPadding = _expandedPanel
        ? MediaQuery.of(context).size.height * 0.85
        : 250;

    return Scaffold(
      body: Stack(
        children: [
          // 🗺 MAP that visually "moves up" when panel expands
          AnimatedPadding(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            padding: EdgeInsets.only(bottom: mapBottomPadding - 250),
            child: FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _currentLocation ?? LatLng(14.5995, 120.9842),
                initialZoom: 15.0,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://api.mapbox.com/styles/v1/mapbox/streets-v12/tiles/{z}/{x}/{y}@2x?access_token={accessToken}",
                  additionalOptions: {'accessToken': _mapboxToken},
                ),
                if (_currentLocation != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: _currentLocation!,
                        width: 60,
                        height: 60,
                        child: const Icon(
                          Icons.location_pin,
                          color: Colors.red,
                          size: 40,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // 👤 Profile avatar overlay
          Positioned(
            top: 30,
            right: 20,
            child: GestureDetector(
              onTap: _pickAndUploadImage,
              child: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 22,
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!)
                      : (_profileImageUrl != null &&
                            _profileImageUrl!.isNotEmpty)
                      ? NetworkImage(_profileImageUrl!)
                      : const AssetImage('assets/icons/profile_placeholder.png')
                            as ImageProvider,
                ),
              ),
            ),
          ),

          // 📍 Small circular recenter button on top-right of panel
          if (!_expandedPanel)
            Positioned(
              bottom: panelHeight + 10,
              right: 20,
              child: GestureDetector(
                onTap: _recenterMap,
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.my_location, color: Colors.orange),
                ),
              ),
            ),

          // 🧾 Orders Panel (always visible)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut,
            bottom: 0,
            left: 0,
            right: 0,
            height: panelHeight,
            child: Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Your Orders",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        InkWell(
                          onTap: _toggleExpandPanel,
                          borderRadius: BorderRadius.circular(30),
                          child: Row(
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 100),
                                child: _expandedPanel
                                    ? const CircleAvatar(
                                        key: ValueKey('close_icon'),
                                        radius: 16,
                                        backgroundColor: Colors.redAccent,
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      )
                                    : Row(
                                        key: const ValueKey('see_all_text'),
                                        children: [
                                          const Text(
                                            "See All",
                                            style: TextStyle(
                                              color: Colors.blueAccent,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(width: 5),
                                          Icon(
                                            Icons.arrow_forward_ios,
                                            size: 16,
                                            color: Colors.blueAccent,
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // 🧩 Orders list
                  Expanded(
                    child: _orders.isEmpty
                        ? const Center(child: Text("No active orders."))
                        : _expandedPanel
                        ? ListView.builder(
                            itemCount: _orders.length,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (_, i) {
                              final o = _orders[i];
                              final c = o['users'] ?? {};
                              final s = o['water_stations'] ?? {};
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.water_drop_rounded,
                                    color: Colors.blueAccent,
                                  ),
                                  title: Text(s['name'] ?? 'Unknown Station'),
                                  subtitle: Text(
                                    "${c['first_name'] ?? ''} ${c['last_name'] ?? ''}\n${o['address'] ?? ''}",
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Chip(
                                        label: Text(o['status'] ?? 'Pending'),
                                        backgroundColor:
                                            o['status'] == 'Delivered'
                                            ? Colors.green
                                            : Colors.orange,
                                        labelStyle: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      Text(
                                        "₱${o['total_price'] ?? '0'}",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          )
                        : ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _orders.length,
                            itemBuilder: (_, i) {
                              final o = _orders[i];
                              final c = o['users'] ?? {};
                              final s = o['water_stations'] ?? {};
                              return Container(
                                width: 220,
                                margin: const EdgeInsets.only(right: 12),
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          s['name'] ?? 'Unknown Station',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          "${c['first_name'] ?? ''} ${c['last_name'] ?? ''}",
                                          style: const TextStyle(
                                            color: Colors.black54,
                                          ),
                                        ),
                                        const Spacer(),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Chip(
                                              label: Text(
                                                o['status'] ?? 'Pending',
                                              ),
                                              backgroundColor:
                                                  o['status'] == 'Delivered'
                                                  ? Colors.green
                                                  : Colors.orange,
                                              labelStyle: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                            Text(
                                              "₱${o['total_price'] ?? '0'}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
