

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shop_cart/models/user.dart';
import 'package:shop_cart/screens/vendor_profile/vendor_profile_screen.dart';

class EditUserProfileScreen extends StatefulWidget {
  final User user;
  
final ProfileType profileType;
  
  const EditUserProfileScreen({Key? key, required this.user, this.profileType = ProfileType.vendor,}) : super(key: key);

  @override
  _EditUserProfileScreenState createState() => _EditUserProfileScreenState();
}

class _EditUserProfileScreenState extends State<EditUserProfileScreen> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _pinCodeController;
  
  String? _profileImagePath;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.user.firstName);
    _lastNameController = TextEditingController(text: widget.user.lastName);
    _phoneController = TextEditingController(text: widget.user.phone);
    _emailController = TextEditingController(text: widget.user.email);
    _addressController = TextEditingController(text: widget.user.address);
    _cityController = TextEditingController(text: widget.user.city);
    _stateController = TextEditingController(text: widget.user.state);
    _pinCodeController = TextEditingController(text: widget.user.pinCode);
    _profileImagePath = widget.user.profileImage;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  String _getInitials(String? firstName, String? lastName, String? email) {
    if (firstName != null && lastName != null) {
      return '${firstName.isNotEmpty ? firstName[0] : ''}'
             '${lastName.isNotEmpty ? lastName[0] : ''}'
             .toUpperCase();
    } else if (email != null && email.length >= 2) {
      return email.substring(0, 2).toUpperCase();
    }
    return 'US';
  }
  
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final choice = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.camera_alt),
                title: Text('Take Photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: Icon(Icons.photo_library),
                title: Text('Choose from Gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              ListTile(
                leading: Icon(Icons.cancel),
                title: Text('Cancel'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );

    if (choice == null) return;

    try {
      final XFile? pickedFile = await picker.pickImage(
        source: choice,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _profileImagePath = pickedFile.path;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to pick image: ${e.toString()}'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }
  
  ImageProvider _getImageProvider(String imagePath) {
  if (imagePath.startsWith('http')) {
    return NetworkImage(imagePath);
  } else if (imagePath.startsWith('file://')) {
    return FileImage(File(imagePath.substring(7))); // Remove 'file://' prefix
  } else if (imagePath.startsWith('/')) {
    return FileImage(File(imagePath));
  }
  return NetworkImage(imagePath); // Fallback (though this might fail)
}
  
  ImageProvider? _getProfileImage() {
    if (_profileImagePath == null) return null;
    return _getImageProvider(_profileImagePath!);
  }
  
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Edit Profile",
          style: TextStyle(color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () {
              final updatedUser = widget.user.copyWith(
                firstName: _firstNameController.text,
                lastName: _lastNameController.text,
                phone: _phoneController.text,
                email: _emailController.text,
                address: _addressController.text,
                city: _cityController.text,
                state: _stateController.text,
                pinCode: _pinCodeController.text,
                profileImage: _profileImagePath,
              );
              Navigator.pop(context, updatedUser);
            },
            child: Text(
              "Save",
              style: TextStyle(color: Colors.blue, fontSize: 16),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _getProfileImage(),
                      child: _profileImagePath == null
                          ? Text(
                              _getInitials(
                                widget.user.firstName,
                                widget.user.lastName,
                                widget.user.email,
                              ),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            )
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.edit,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24),
            _buildTextField(
              label: "First Name",
              hint: "Enter first name",
              controller: _firstNameController,
            ),
            SizedBox(height: 16),
            _buildTextField(
              label: "Last Name",
              hint: "Enter last name",
              controller: _lastNameController,
            ),
            SizedBox(height: 16),
            _buildTextField(
              label: "Phone Number",
              hint: "Enter phone number",
              controller: _phoneController,
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 16),
            _buildTextField(
              label: "Email Address",
              hint: "Enter email",
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 16),
           Text(
          "Shipping Address",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
               SizedBox(height: 8),
            _buildTextField(
              label: "PIN Code",
              hint: "Enter PIN code",
              controller: _pinCodeController,
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    label: "City",
                    hint: "Enter city",
                    controller: _cityController,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    label: "State",
                    hint: "Enter state",
                    controller: _stateController,
                  ),
                ),
              ],
            ),
           
               SizedBox(height: 16),
              _buildTextField(
              label: "Address",
              hint: "Enter your address",
              controller: _addressController,
              maxLines: 3,
            ),
            SizedBox(height: 24),
            // Social Accounts Section
            if(widget.profileType!=ProfileType.customer)
            _buildSocialAccountsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[600],
          ),
        ),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
          
      ],
    );
  }

 Widget _buildSocialAccountsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Connect social accounts',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      
    SizedBox(height: 12),
    _buildSocialAccountRow(
      imageAsset: 'assets/images/youtube.png',
      label: 'YouTube',
    ),

      SizedBox(height: 16),
        _buildSocialAccountRow(
      imageAsset: 'assets/images/facebook.png',
      label: 'Facebook',
    ),
    SizedBox(height: 12),
    _buildSocialAccountRow(
      imageAsset: 'assets/images/instagram.jpeg',
      label: 'Instagram',
    ),
      ],
    );
  }

Widget _buildSocialAccountRow({required String imageAsset, required String label}) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Image.asset(
        imageAsset,
        width: 24, // Adjust size as needed
        height: 24,
      ),
      SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 16)),
            SizedBox(height: 2),
            TextButton(
              onPressed: () {},
              child: Text('link'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: Alignment.centerLeft,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

}