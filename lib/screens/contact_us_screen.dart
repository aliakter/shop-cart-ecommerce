import 'package:flutter/material.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text("Contact Us"),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 650,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Contact Us Info
                  Container(
                    padding: EdgeInsets.all(16),
                    width: double.infinity,
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Contact Us",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                  const Text("24/7 live chat: www.example.com"),
                      ],
                    ),
                  ),
                  
             const SizedBox(height: 8),
                  // Company Information
                  Container(
                      padding: EdgeInsets.all(16),
                    width: double.infinity,
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Company Information",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                          const SizedBox(height: 4),
                  const Text("My Company Pvt Ltd"),
                  const Text("Karachi, Sindh"), // City, State
                  const Text("74000"), // Pin Code
                  const Text("123 Street Name, Area Name"), // Address
                  const Text("Email - info@mycompany.com"),
                  const Text("Phone Number - +923001234567"),
                      ],
                    ),
                  ),
                
             const SizedBox(height: 8),
                  // Send Message Form
                  Container(
                     padding: EdgeInsets.all(16),
                    width: double.infinity,
                    color: Colors.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Send Message",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                         // First Name
                  _buildTextField(
                    label: 'First Name',
                    hint: "First Name",
                    controller: firstNameController,
                  ),
                  const SizedBox(height: 16),
            
                  // Last Name
                  _buildTextField(
                      label: 'Last Name',
                    hint: "Last Name",
                    controller: lastNameController,
                  ),
                  const SizedBox(height: 16),
            
                  // Phone Number with Country Code
                     _buildTextField(
                        label: 'Phone Number',
                       hint: "Phone Number",
                       controller: phoneController,
                       keyboardType: TextInputType.phone,
                       prefix: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           Image.asset(
                             'assets/images/india.png',
                             height: 20,
                             width: 20,
                           ),
                           const SizedBox(width: 4),
                           const Text("+91", style: TextStyle(fontSize: 16)),
                           const SizedBox(width: 8),
                         ],
                       ),
                     ),
                   
                  const SizedBox(height: 16),
            
                  // Email Address
                  _buildTextField(
                      label: 'Email Address',
                    hint: "Email Address",
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
            
                  // Message
                  _buildTextField(
                      label: 'Message',
                    hint: "Message",
                    controller: messageController,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
            
                 
            
                  // Submit Button
                ],
              ),
            ),
          ),
          Container(
            
                padding: EdgeInsets.all(16),
                    width: double.infinity,
                    color: Colors.white,
              child: Column(
                children: [
                  SizedBox(
                    height: 50,
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      onPressed: () {
                        // Handle submit action
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Message sent successfully!")),
                        );
                      },
                      child: const Text(
                        "Submit",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  SizedBox(height: 30),
               Align(
  alignment: Alignment.center,
  child: Container(
    height: 6, // thickness of divider
    width: 160, // custom width
    decoration: BoxDecoration(
      
      color: Colors.black, // color
      borderRadius: BorderRadius.circular(3), // rounded corners
    ),
  ),
)
                ],
              ),
            ),
         
        ],
      ),
    );
  }

 Widget _buildTextField({
  required String label,
  required String hint,
  required TextEditingController controller,
  TextInputType keyboardType = TextInputType.text,
  int maxLines = 1,
  Widget? prefix,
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
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: prefix != null
              ? Padding(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  child: prefix,
                )
              : null,
          prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.grey),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.grey),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Colors.grey, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    ],
  );
}
}
