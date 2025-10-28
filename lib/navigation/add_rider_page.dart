// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:crypto/crypto.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aqual_fill/helper/snackbar_helper.dart';

class AddRiderPage extends StatefulWidget {
  final String ownerId; // the logged-in business owner's id

  const AddRiderPage({super.key, required this.ownerId});

  @override
  State<AddRiderPage> createState() => _AddRiderPageState();
}

class _AddRiderPageState extends State<AddRiderPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  File? _selectedImage;

  final supabase = Supabase.instance.client;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<String?> _uploadProfileImage(String riderId) async {
    if (_selectedImage == null) return null;

    final fileExt = _selectedImage!.path.split('.').last;
    final fileName = 'rider_${riderId}_profile.$fileExt';
    final filePath = 'riders/$fileName';

    try {
      await supabase.storage
          .from('rider-avatars')
          .upload(
            filePath,
            _selectedImage!,
            fileOptions: const FileOptions(upsert: true),
          );

      return supabase.storage.from('rider-avatars').getPublicUrl(filePath);
    } catch (e) {
      debugPrint("Image upload error: $e");
      return null;
    }
  }

  Future<void> _createRider() async {
    if (!_formKey.currentState!.validate()) return;

    EasyLoading.show(status: 'Creating rider...');

    try {
      // Hash password
      final passwordBytes = utf8.encode(_passwordController.text.trim());
      final hashedPassword = sha256.convert(passwordBytes).toString();

      // Get current owner's station
      final station = await supabase
          .from('water_stations')
          .select()
          .eq('owner_id', widget.ownerId)
          .maybeSingle();

      if (station == null) {
        EasyLoading.dismiss();
        SnackbarHelper.showFloatingSnackBar(
          context,
          "No water station found for this owner.",
          backgroundColor: Colors.redAccent,
        );
        return;
      }

      // Create new rider in 'users' (without email)
      final rider = await supabase
          .from('users')
          .insert({
            'first_name': _firstNameController.text.trim(),
            'last_name': _lastNameController.text.trim(),
            'username': _usernameController.text.trim(),
            'phone_number': _phoneController.text.trim(),
            'password': hashedPassword,
            'role': 'rider',
            'is_verified': true,
          })
          .select()
          .maybeSingle();

      if (rider == null) {
        EasyLoading.dismiss();
        SnackbarHelper.showFloatingSnackBar(
          context,
          "Failed to create rider account.",
          backgroundColor: Colors.redAccent,
        );
        return;
      }

      // Upload profile image (if any)
      final imageUrl = await _uploadProfileImage(rider['id']);
      if (imageUrl != null) {
        await supabase
            .from('users')
            .update({'profile_image': imageUrl})
            .eq('id', rider['id']);
      }

      // Link rider to station
      await supabase.from('station_riders').insert({
        'station_id': station['id'],
        'rider_id': rider['id'],
      });

      EasyLoading.dismiss();

      if (mounted) {
        SnackbarHelper.showFloatingSnackBar(
          context,
          "Rider account created successfully!",
          backgroundColor: Colors.green,
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      EasyLoading.dismiss();

      if (mounted) {
        if (e.toString().contains('users_username_key')) {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Username already exists",
            backgroundColor: Colors.redAccent,
          );
        } else {
          SnackbarHelper.showFloatingSnackBar(
            context,
            "Server Error: $e",
            backgroundColor: Colors.redAccent,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2.0),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6.0, top: 16.0),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Rider"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Profile Image Picker
                GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.blue.shade100,
                    backgroundImage: _selectedImage != null
                        ? FileImage(_selectedImage!)
                        : null,
                    child: _selectedImage == null
                        ? const Icon(
                            Icons.camera_alt,
                            size: 40,
                            color: Colors.blueAccent,
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Tap to upload profile image",
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),

                _buildLabel("First Name"),
                TextFormField(
                  controller: _firstNameController,
                  decoration: _inputDecoration("Enter first name"),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? "Enter first name" : null,
                ),
                _buildLabel("Last Name"),
                TextFormField(
                  controller: _lastNameController,
                  decoration: _inputDecoration("Enter last name"),
                ),
                _buildLabel("Username"),
                TextFormField(
                  controller: _usernameController,
                  decoration: _inputDecoration("Enter username"),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? "Enter username" : null,
                ),
                _buildLabel("Phone Number"),
                TextFormField(
                  controller: _phoneController,
                  decoration: _inputDecoration("Enter phone number"),
                ),
                _buildLabel("Password"),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    hintText: "********",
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
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Enter password";
                    if (v.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _createRider,
                  icon: const Icon(Icons.person_add),
                  label: const Text("Create Rider"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(2.0),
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
