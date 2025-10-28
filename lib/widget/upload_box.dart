import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';

class UploadBox extends StatelessWidget {
  final String label;
  final File? file;
  final VoidCallback onTap;
  final String? description; // For permit or custom text

  const UploadBox({
    super.key,
    required this.label,
    required this.file,
    required this.onTap,
    this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label above the box
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),

        GestureDetector(
          onTap: onTap,
          child: DottedBorder(
            options: RoundedRectDottedBorderOptions(
              radius: Radius.circular(12),
              dashPattern: [6, 3],
              strokeWidth: 1,
              color: Colors.grey,
              strokeCap: StrokeCap.round,
              padding: EdgeInsets.all(16),
            ),
            child: Container(
              width: double.infinity,
              height: 200,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(16),
              child: file != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(file!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // 👇 Replace with your asset icon
                        Image.asset(
                          "assets/icons/upload.png",
                          height: 60,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),

                        // Upload button with icon
                        ElevatedButton.icon(
                          onPressed: onTap,
                          icon: const Icon(Icons.upload, size: 18),
                          label: const Text("Upload"),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Description text
                        Text(
                          description ??
                              "Choose ${label.toLowerCase()} or drag & drop\n"
                                  "JPG, JPEG, PNG, WEBP. Max 20 MB",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }
}
