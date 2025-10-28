// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'business_pending_approval_page.dart';

class BusinessInfoFormPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const BusinessInfoFormPage({super.key, required this.userData});

  @override
  State<BusinessInfoFormPage> createState() => _BusinessInfoFormPageState();
}

class _BusinessInfoFormPageState extends State<BusinessInfoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();
  final _detailsController = TextEditingController();

  File? _logoFile;
  File? _permitFile;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(bool isLogo) async {
    final XFile? picked = await showModalBottomSheet<XFile>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                final file = await _picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );
                Navigator.pop(context, file);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () async {
                final file = await _picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 80,
                );
                Navigator.pop(context, file);
              },
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      setState(() {
        if (isLogo) {
          _logoFile = File(picked.path);
        } else {
          _permitFile = File(picked.path);
        }
      });
    }
  }

  Future<String?> _uploadImageToSupabase(File file, String bucket) async {
    final supabase = Supabase.instance.client;
    final fileName =
        "${widget.userData['id']}_${DateTime.now().millisecondsSinceEpoch}.jpg";

    final path = "uploads/$fileName";

    try {
      await supabase.storage.from(bucket).upload(path, file);
      final publicUrl = supabase.storage.from(bucket).getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      debugPrint('Upload failed: $e');
      return null;
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_logoFile == null || _permitFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please upload logo and permit image")),
      );
      return;
    }

    EasyLoading.show(status: 'Submitting...');
    final supabase = Supabase.instance.client;

    try {
      final logoUrl = await _uploadImageToSupabase(
        _logoFile!,
        'business_logos',
      );
      final permitUrl = await _uploadImageToSupabase(
        _permitFile!,
        'business_permits',
      );

      if (logoUrl == null || permitUrl == null) {
        EasyLoading.dismiss();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Image upload failed")));
        return;
      }

      final response = await supabase
          .from('water_stations')
          .insert({
            'owner_id': widget.userData['id'],
            'name': _nameController.text.trim(),
            'address': _addressController.text.trim(),
            'owner_name':
                '${widget.userData['first_name']} ${widget.userData['last_name']}',
            'owner_contact': _contactController.text.trim(),
            'business_details': _detailsController.text.trim(),
            'profile_image': logoUrl,
            'permit_url': permitUrl,
            'is_approved': false,
          })
          .select()
          .maybeSingle();

      EasyLoading.dismiss();

      if (response != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                BusinessPendingApprovalPage(stationData: response),
          ),
        );
      }
    } catch (e) {
      EasyLoading.dismiss();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error submitting form: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Business Registration"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Business Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Business Name"),
                validator: (v) =>
                    v!.isEmpty ? "Please enter business name" : null,
              ),
              const SizedBox(height: 12),

              // Address
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: "Address"),
                validator: (v) => v!.isEmpty ? "Please enter address" : null,
              ),
              const SizedBox(height: 12),

              // Contact Number
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(labelText: "Contact Number"),
                validator: (v) =>
                    v!.isEmpty ? "Please enter contact number" : null,
              ),
              const SizedBox(height: 12),

              // Business Details
              TextFormField(
                controller: _detailsController,
                decoration: const InputDecoration(
                  labelText: "Business Details",
                ),
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: 20),

              // Upload Logo
              const Text(
                "Upload Business Logo",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => _pickImage(true),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _logoFile == null
                      ? const Center(child: Icon(Icons.add_a_photo, size: 40))
                      : Image.file(_logoFile!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 20),

              // Upload Permit
              const Text(
                "Upload Business Permit",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: () => _pickImage(false),
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: _permitFile == null
                      ? const Center(child: Icon(Icons.upload_file, size: 40))
                      : Image.file(_permitFile!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: const Text(
                  "Submit for Approval",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
