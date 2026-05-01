import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../chat_screen.dart';
import 'model/doctor.dart';
import 'model/patient.dart';

class DoctorChatlistPage extends StatefulWidget {
  const DoctorChatlistPage({super.key});

  @override
  State<DoctorChatlistPage> createState() => _DoctorChatlistPageState();
}

class _DoctorChatlistPageState extends State<DoctorChatlistPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final DatabaseReference _chatListDatabase =
  FirebaseDatabase.instance.ref().child('ChatList');

  final DatabaseReference _patientsDatabase =
  FirebaseDatabase.instance.ref().child('Patients');

  List<Patient> _chatList = [];
  bool _isLoading = true;

  late String doctorId;

  @override
  void initState() {
    super.initState();
    doctorId = _auth.currentUser?.uid ?? '';
    _fetchChatList();
  }

  // ✅ FIXED FUNCTION
  Future<void> _fetchChatList() async {
    if (doctorId.isEmpty) return;

    try {
      final DatabaseEvent event =
      await _chatListDatabase.child(doctorId).once();

      DataSnapshot snapshot = event.snapshot;

      List<Patient> tempChatList = [];

      if (snapshot.value != null) {
        Map<dynamic, dynamic> values =
        snapshot.value as Map<dynamic, dynamic>;

        for (var userId in values.keys) {
          final DatabaseEvent patientEvent =
          await _patientsDatabase.child(userId).once();

          DataSnapshot patientSnapshot = patientEvent.snapshot;

          if (patientSnapshot.value != null) {
            Map<String, dynamic> patientMap =
            Map<String, dynamic>.from(
                patientSnapshot.value as Map);

            tempChatList.add(
              Patient.fromMap(patientMap),
            );
          }
        }
      }

      setState(() {
        _chatList = tempChatList;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _isLoading = false;
      });
      print("Error: $error");
    }
  }

  // ✅ UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with Patients'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _chatList.isEmpty
          ? const Center(child: Text('No chats available'))
          : ListView.builder(
        itemCount: _chatList.length,
        itemBuilder: (context, index) {
          final patient = _chatList[index];

          return Card(
            elevation: 2.0,
            margin: const EdgeInsets.symmetric(
                horizontal: 16.0, vertical: 8.0),
            child: ListTile(
              title: Text(
                '${patient.firstName} ${patient.lastName}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold),
              ),
              subtitle: const Text('Tap to chat'),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(
                      doctorId: doctorId,
                      patientId: patient.uid,
                      patientName:
                      '${patient.firstName} ${patient.lastName}',
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}