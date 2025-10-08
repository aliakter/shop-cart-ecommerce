import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shop_cart/models/product.dart';

Future<void> showAddProductOptionsSheet(
  BuildContext context, {
  Product? existingProduct,
  required Function(File?) onImageSelected,
  Function(String path, String name)? onDocumentSelected,
}) async {
  final imagePicker = ImagePicker();
  
  await showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (context) => Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            onDocumentSelected != null
                ? (existingProduct != null ? 'Update Product or Attach' : 'Add Photo or Document')
                : (existingProduct != null ? 'Update Product Image' : 'Add Product'),
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
          _buildOptionButton(
            context,
            icon: Icons.camera_alt,
            label: 'Take Photo',
            onTap: () async {
              final image = await imagePicker.pickImage(source: ImageSource.camera);
              if (image != null) {
                Navigator.pop(context);
                onImageSelected(File(image.path));
              }
            },
          ),
          SizedBox(height: 15),
          _buildOptionButton(
            context,
            icon: Icons.photo_library,
            label: 'Choose Photo',
            onTap: () async {
              final image = await imagePicker.pickImage(source: ImageSource.gallery);
              if (image != null) {
                Navigator.pop(context);
                onImageSelected(File(image.path));
              }
            },
          ),
          if (onDocumentSelected != null) ...[
            SizedBox(height: 15),
            _buildOptionButton(
              context,
              icon: Icons.attach_file,
              label: 'Upload Document',
              onTap: () async {
                final result = await FilePicker.platform.pickFiles(allowMultiple: false);
                if (result != null && result.files.isNotEmpty) {
                  final f = result.files.first;
                  final path = f.path;
                  if (path != null) {
                    Navigator.pop(context);
                    onDocumentSelected(path, f.name);
                  }
                }
              },
            ),
          ],
          SizedBox(height: 10),
        ],
      ),
    ),
  );
}

Widget _buildOptionButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
  return InkWell(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.black, size: 24),
          SizedBox(width: 15),
          Text(label, style: TextStyle(fontSize: 16)),
        ],
      ),
    ),
  );
}
// (Removed unused _handleImageSelection helper)