import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

// Doctor model
class Doctor {
  final String uid;
  final String category;
  final String city;
  final String email;
  final String firstName;
  final String lastName;
  final String profileImageUrl;
  final String qualification;
  final String phoneNumber;
  final String yearsOfExperience;
  final double latitude;
  final double longitude;
  final int numberOfReviews;
  final int totalReviews;

  Doctor({
    required this.uid,
    required this.category,
    required this.city,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.profileImageUrl,
    required this.qualification,
    required this.phoneNumber,
    required this.yearsOfExperience,
    required this.latitude,
    required this.longitude,
    required this.numberOfReviews,
    required this.totalReviews,
  });

  factory Doctor.fromMap(Map<dynamic, dynamic> map, String uid) {
    return Doctor(
      uid: uid,
      category: map['category'] ?? '',
      city: map['city'] ?? '',
      email: map['email'] ?? '',
      firstName: map['firstName'] ?? '',
      lastName: map['lastName'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      qualification: map['qualification']?.toString() ?? '',
      phoneNumber: map['phoneNumber']?.toString() ?? '',
      yearsOfExperience: map['yearsOfExperience']?.toString() ??
          map['yearOfExperience']?.toString() ??
          '',
      latitude: (map['latitude'] ?? 0).toDouble(),
      longitude: (map['longitude'] ?? 0).toDouble(),
      numberOfReviews: (map['numberOfReviews'] ?? 0),
      totalReviews: (map['totalReviews'] ?? 0),
    );
  }

  String get fullName => '$firstName $lastName';
}

class DoctorProfile extends StatefulWidget {
  const DoctorProfile({super.key});

  @override
  State<DoctorProfile> createState() => _DoctorProfileState();
}

class _DoctorProfileState extends State<DoctorProfile> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _doctorRef =
  FirebaseDatabase.instance.ref().child('Doctors');

  bool _isLoading = true;
  Doctor? doctor;

  @override
  void initState() {
    super.initState();
    _fetchDoctor();
  }

  Future<void> _fetchDoctor() async {
    final doctorId = _auth.currentUser?.uid ?? '';
    if (doctorId.isEmpty) return;

    try {
      final snapshot = await _doctorRef.child(doctorId).get();

      if (snapshot.exists) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        setState(() {
          doctor = Doctor.fromMap(data, doctorId);
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        print("Doctor not found in database");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print("Error fetching doctor data: $e");
    }
  }

  Widget _buildInfoCard(IconData icon, String title, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value.isNotEmpty ? value : '-'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Profile'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : doctor == null
          ? const Center(child: Text('Doctor data not found'))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Profile Image (robust handling)
            ClipRRect(
              borderRadius: BorderRadius.circular(60),
              child: doctor!.profileImageUrl.isNotEmpty
                  ? Image.network(
                doctor!.profileImageUrl,
                width: 120,
                height: 120,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.person,
                    size: 60, color: Colors.grey),
              )
                  : const Icon(Icons.person,
                  size: 60, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Full Name
            _buildInfoCard(Icons.person, 'Full Name', doctor!.fullName),

            // Email
            _buildInfoCard(Icons.email, 'Email', doctor!.email),

            // Phone Number
            _buildInfoCard(Icons.phone, 'Phone', doctor!.phoneNumber),

            // City
            _buildInfoCard(Icons.location_city, 'City', doctor!.city),

            // Qualification
            _buildInfoCard(Icons.school, 'Qualification', doctor!.qualification),

            // Category
            _buildInfoCard(Icons.category, 'Category', doctor!.category),

            // Years of Experience
            _buildInfoCard(Icons.work, 'Years of Experience', doctor!.yearsOfExperience),

            // Reviews
            _buildInfoCard(Icons.star, 'Number of Reviews', doctor!.numberOfReviews.toString()),
            _buildInfoCard(Icons.rate_review, 'Total Reviews', doctor!.totalReviews.toString()),

            // Optional: Location
            _buildInfoCard(Icons.location_on, 'Latitude', doctor!.latitude.toString()),
            _buildInfoCard(Icons.location_on, 'Longitude', doctor!.longitude.toString()),
          ],
        ),
      ),
    );
  }
}