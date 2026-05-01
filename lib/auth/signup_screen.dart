import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:location/location.dart';
import 'package:google_fonts/google_fonts.dart';

import '../doctor/doctor_home_page.dart';
import '../patent/patient_home_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database = FirebaseDatabase.instance.ref();

  final _formKey = GlobalKey<FormState>();

  // User fields
  String userType = 'Patient'; // default
  String email = '';
  String password = '';
  String phoneNumber = '';
  String firstName = '';
  String lastName = '';
  String city = 'Khulna';
  String profileImageUrl = '';
  String category = 'Dentist';
  String qualification = '';
  String yearsOfExperience = '';
  double latitude = 0.0;
  double longitude = 0.0;

  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  final Location _location = Location();
  bool _isLoading = false;
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Register',
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w500),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Profile Image Picker
                GestureDetector(
                  onTap: _pickImage,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: _imageFile != null
                        ? Image.file(
                      File(_imageFile!.path),
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                    )
                        : Container(
                      color: Color(0xffF0EFFF),
                      width: 100,
                      height: 100,
                      child: Center(
                        child: Icon(
                          Icons.add_a_photo,
                          color: Colors.grey.shade600,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // User Type ChoiceChip
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Select User Type',
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                  ),
                ),
                Wrap(
                  spacing: 8.0,
                  children: ['Patient', 'Doctor'].map((type) {
                    final isSelected = userType == type;
                    return ChoiceChip(
                      label: Text(type),
                      selected: isSelected,
                      selectedColor: Color(0xff0064FA),
                      backgroundColor: Color(0xffF0EFFF),
                      labelStyle: GoogleFonts.poppins(
                        color: isSelected ? Colors.white : Color(0xff0064FA),
                      ),
                      onSelected: (_) {
                        setState(() {
                          userType = type;
                        });
                      },
                    );
                  }).toList(),
                ),
                SizedBox(height: 16),

                // Email
                _buildTextField('Email', (val) => email = val, false, TextInputType.emailAddress),
                SizedBox(height: 10),

                // Password
                _buildTextField('Password', (val) => password = val, true, TextInputType.text),
                SizedBox(height: 10),

                // Phone Number
                _buildTextField('Phone Number', (val) => phoneNumber = val, false, TextInputType.phone),
                SizedBox(height: 10),

                // First Name
                _buildTextField('First Name', (val) => firstName = val, false, TextInputType.text),
                SizedBox(height: 10),

                // Last Name
                _buildTextField('Last Name', (val) => lastName = val, false, TextInputType.text),
                SizedBox(height: 10),

                // City Dropdown
                DropdownButtonFormField<String>(
                  value: city,
                  items: [
                    'Khulna', 'Dhaka', 'Chittagong', 'Sylhet', 'Barisal', 'Rangpur', 'Mymensingh',
                    'Guwahati', 'Faridpur', 'Gazipur', 'Gopalganj', 'Jamalpur', 'Kishoreganj',
                    'Madaripur', 'Manikganj', 'Munshiganj', 'Narayanganj', 'Narsingdi', 'Netrokona',
                    'Rajbari', 'Shariatpur', 'Sherpur', 'Tangail', 'Bogura', 'Joypurhat', 'Naogaon',
                    'Natore', 'Nawabganj', 'Pabna', 'Rajshahi', 'Sirajgonj', 'Dinajpur', 'Gaibandha',
                    'Kurigram', 'Lalmonirhat', 'Nilphamari', 'Panchagarh', 'Thakurgaon', 'Barguna',
                    'Barishal', 'Bhola', 'Jhalokati', 'Patuakhali', 'Pirojpur', 'Bandarban',
                    'Brahmanbaria', 'Chandpur', 'Chattogram', 'Cumilla', 'Cox\'s Bazar', 'Feni',
                    'Khagrachari', 'Lakshmipur', 'Noakhali', 'Rangamati', 'Habiganj', 'Maulvibazar',
                    'Sunamganj', 'Bagerhat', 'Chuadanga', 'Jashore', 'Jhenaidah', 'Kushtia',
                    'Magura', 'Meherpur', 'Narail', 'Satkhira'
                  ]
                      .map((city) => DropdownMenuItem(value: city, child: Text(city)))
                      .toList(),
                  onChanged: (val) => setState(() => city = val!),
                  decoration: InputDecoration(
                    labelText: 'City',
                    filled: true,
                    fillColor: Color(0xffF0EFFF),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  validator: (val) => val == null ? 'Select a city' : null,
                ),
                SizedBox(height: 10),

                // Doctor Fields
                if (userType == 'Doctor') ...[
                  _buildTextField('Qualification', (val) => qualification = val, false, TextInputType.text),
                  SizedBox(height: 10),

                  DropdownButtonFormField<String>(
                    value: category,
                    items: [
                      'Dentist',
                      'Cardiology',
                      'Oncology',
                      'Surgeon',
                      'Dermatology',
                      'Pediatrics',
                      'Gynecology',
                      'Orthopedics',
                      'Neurology',
                      'Ophthalmology',
                      'ENT',
                      'Psychiatry',
                      'Urology',
                      'Gastroenterology',
                      'Endocrinology',
                      'Pulmonology',
                      'Nephrology',
                      'Rheumatology',
                      'Hematology',
                      'Radiology'
                    ]
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (val) => setState(() => category = val!),
                    decoration: InputDecoration(
                      labelText: 'Category',
                      filled: true,
                      fillColor: Color(0xffF0EFFF),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  SizedBox(height: 10),

                  _buildTextField(
                    'Years of Experience',
                        (val) => yearsOfExperience = val,
                    false,
                    TextInputType.number,
                  ),
                  SizedBox(height: 10),
                ],

                // Location Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _getLocation,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xffFA9600),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Click to Get Current Location', style: GoogleFonts.poppins(color: Colors.white)),
                  ),
                ),
                if (latitude != 0.0 && longitude != 0.0)
                  Text('Location: ($latitude, $longitude)'),
                SizedBox(height: 10),

                // Register Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xff0064FA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Register', style: GoogleFonts.poppins(color: Colors.white)),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TextField builder
  Widget _buildTextField(String label, Function(String) onChanged, bool obscure, TextInputType type) {
    return SizedBox(
      height: 44,
      child: TextFormField(
        style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Color(0xffF0EFFF),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          suffixIcon: label == 'Password'
              ? IconButton(
            icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
            onPressed: () => setState(() => _obscureText = !_obscureText),
          )
              : null,
        ),
        obscureText: obscure ? _obscureText : false,
        keyboardType: type,
        onChanged: onChanged,
        validator: (val) {
          if (val == null || val.isEmpty) return 'Enter $label';
          if (label == 'Password' && val.length < 6) return 'Password must be at least 6 characters';
          return null;
        },
      ),
    );
  }

  // Pick Image
  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null && await File(pickedFile.path).exists()) {
        setState(() => _imageFile = pickedFile);
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  // Get Location
  Future<void> _getLocation() async {
    final locationData = await _location.getLocation();
    setState(() {
      latitude = locationData.latitude!;
      longitude = locationData.longitude!;
    });
  }

  // Register User
  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        // 1️⃣ Create Firebase user
        UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        User? user = userCredential.user;

        if (user != null) {
          String userTypePath = userType == 'Doctor' ? 'Doctors' : 'Patients';

          // 2️⃣ Prepare user data
          Map<String, dynamic> userData = {
            'uid': user.uid,
            'email': email,
            'phoneNumber': phoneNumber,
            'firstName': firstName,
            'lastName': lastName,
            'city': city,
            'profileImageUrl': '', // initially empty
            'latitude': latitude,
            'longitude': longitude,
          };

          if (userType == 'Doctor') {
            userData.addAll({
              'qualification': qualification,
              'category': category,
              'yearsOfExperience': yearsOfExperience,
              'totalReviews': 0,
              'averageRating': 0.0,
              'numberOfReviews': 0,
            });
          }

          // 3️⃣ Save basic user data first
          await _database.child(userTypePath).child(user.uid).set(userData);

          // 4️⃣ Upload profile image if selected
          if (_imageFile != null) {
            final file = File(_imageFile!.path);

            if (await file.exists()) { // ✅ Check if file exists
              Reference storageRef = FirebaseStorage.instance
                  .ref()
                  .child('$userTypePath/${user.uid}/profile.jpg');

              // Upload file
              TaskSnapshot snapshot = await storageRef.putFile(file);

              // Get download URL
              String downloadUrl = await snapshot.ref.getDownloadURL();

              // Update database with image URL
              await _database.child(userTypePath).child(user.uid).update({
                'profileImageUrl': downloadUrl,
              });
            } else {
              print("Error: selected image file does not exist.");
            }
          }

          // 5️⃣ Navigate to home page
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => userType == 'Doctor' ? DoctorHomePage() : PatientHomePage(),
            ),
          );
        }
      } catch (e) {
        _showErrorDialog(e.toString());
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('OK')),
        ],
      ),
    );
  }
}