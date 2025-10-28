// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:aqual_fill/helper/snackbar_helper.dart';

class AddProductPage extends StatefulWidget {
  final String ownerId;

  const AddProductPage({super.key, required this.ownerId});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _sizeController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  bool _hasSticker = false;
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

  Future<String?> _uploadProductImage(String productId) async {
    if (_selectedImage == null) return null;

    final fileExt = _selectedImage!.path.split('.').last;
    final fileName = 'product_${productId}_image.$fileExt';
    final filePath = 'products/$fileName';

    try {
      await supabase.storage
          .from('product_images')
          .upload(
            filePath,
            _selectedImage!,
            fileOptions: const FileOptions(upsert: true),
          );

      return supabase.storage.from('product_images').getPublicUrl(filePath);
    } catch (e) {
      debugPrint("Image upload error: $e");
      return null;
    }
  }

  Future<void> _createProduct() async {
    if (!_formKey.currentState!.validate()) return;
    EasyLoading.show(status: 'Adding product...');

    try {
      final station = await supabase
          .from('water_stations')
          .select()
          .eq('owner_id', widget.ownerId)
          .maybeSingle();

      if (station == null) {
        EasyLoading.dismiss();
        SnackbarHelper.showFloatingSnackBar(
          context,
          "No station found for this owner.",
          backgroundColor: Colors.redAccent,
        );
        return;
      }

      // Insert new product
      final inserted = await supabase
          .from('station_products')
          .insert({
            'station_id': station['id'],
            'type': _sizeController.text.trim(),
            'price': double.tryParse(_priceController.text.trim()) ?? 0,
            'stock': int.tryParse(_quantityController.text.trim()) ?? 0,
            'has_sticker_giveaway': _hasSticker,
          })
          .select()
          .maybeSingle();

      if (inserted == null) {
        EasyLoading.dismiss();
        SnackbarHelper.showFloatingSnackBar(
          context,
          "Failed to add product.",
          backgroundColor: Colors.redAccent,
        );
        return;
      }

      // Upload image
      final imageUrl = await _uploadProductImage(inserted['id']);
      if (imageUrl != null) {
        await supabase
            .from('station_products')
            .update({'size_image': imageUrl})
            .eq('id', inserted['id']);
      }

      EasyLoading.dismiss();
      SnackbarHelper.showFloatingSnackBar(
        context,
        "Product added successfully!",
        backgroundColor: Colors.green,
      );
      Navigator.pop(context, true);
    } catch (e) {
      EasyLoading.dismiss();
      SnackbarHelper.showFloatingSnackBar(
        context,
        "Error: $e",
        backgroundColor: Colors.redAccent,
      );
    }
  }

  @override
  void dispose() {
    _sizeController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Product"),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Image picker
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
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
                "Tap to upload product image",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 20),
              TextFormField(
                controller: _sizeController,
                decoration: const InputDecoration(
                  labelText: "Size (e.g. 7.5L, 18L)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? "Please enter size" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price (₱)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? "Please enter price" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantity in Stock",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? "Please enter quantity" : null,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text("Sticker giveaway for loyal customers"),
                value: _hasSticker,
                activeColor: Colors.blueAccent,
                onChanged: (value) {
                  setState(() {
                    _hasSticker = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _createProduct,
                icon: const Icon(Icons.add_box),
                label: const Text("Add Product"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
