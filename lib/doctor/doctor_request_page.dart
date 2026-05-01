// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_database/firebase_database.dart';
// import 'package:flutter/material.dart';
//
// import 'model/booking.dart';
//
// class DoctorRequestPage extends StatefulWidget {
//   const DoctorRequestPage({super.key});
//
//   @override
//   State<DoctorRequestPage> createState() => _DoctorRequestPageState();
// }
//
// class _DoctorRequestPageState extends State<DoctorRequestPage> {
//
//
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final DatabaseReference _requestDatabase = FirebaseDatabase.instance
//       .ref()
//       .child('Requests');
//   List<Booking> _bookings = [];
//   bool _isLoading = true;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     _fetchBookings();
//   }
//
//   Future<void> _fetchBookings() async {
//     String? currentUserId = _auth.currentUser?.uid;
//     if (currentUserId != null) {
//       await _requestDatabase
//           .orderByChild('receiver')
//           .equalTo(currentUserId)
//           .once()
//           .then((DatabaseEvent event) {
//         if (event.snapshot.value != null) {
//           Map<dynamic, dynamic> bookingMap = event.snapshot.value as Map<
//               dynamic,
//               dynamic>;
//           bookingMap.forEach((key, value) {
//             _bookings.add(Booking.fromMap(Map<String, dynamic>.from(value)));
//           });
//         }
//         setState(() {
//           _isLoading = false;
//         });
//       });
//     }
//   }
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Doctor Requests'),
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : _bookings.isEmpty
//           ? Center(child: Text('No booking available'))
//           : ListView.builder(
//           itemCount: _bookings.length,
//           itemBuilder: (context, index) {
//             final booking = _bookings[index];
//             return ListTile(
//               title: Text(booking.description),
//               subtitle:
//               Text('Date: ${booking.date} Time: ${booking.time}'),
//               trailing: Text(booking.status),
//               onTap: () => _showStatusDialog(booking.id, booking.status),
//             );
//           }),
//
//     );
//   }
//
//
//   String selectedStatus = 'Pending';
//
//   void _showStatusDialog(String requestId, String requestStatus) {
//     List<String> status = ['Pending', 'Accepted', 'Rejected'];
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return AlertDialog(
//               title: Text('Update Request Status'),
//               content: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text('Please select the status for this request'),
//                   SizedBox(height: 16.0),
//                   Column(
//                     children: List.generate(status.length, (index) {
//                       return RadioListTile(
//                         title: Text(status[index]),
//                         value: status[index],
//                         groupValue: selectedStatus,
//                         onChanged: (value) {
//                           setState(() {
//                             selectedStatus = value.toString();
//                           });
//                         },
//                       );
//                     }),
//                   )
//                 ],
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   child: Text('Cancel'),
//                 ),
//                 TextButton(
//                   onPressed: () async {
//                     await _updateRequestStatus(requestId, selectedStatus);
//                     Navigator.pop(context);
//                   },
//                   child: Text('Update Status'),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Future<void> _updateRequestStatus(String requestId, String status) async {
//     await _requestDatabase.child(requestId).update({
//       'status': status,
//     });
//     await _fetchBookings();
//   }
//
//
//
// }

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import 'model/booking.dart';

class DoctorRequestPage extends StatefulWidget {
  const DoctorRequestPage({super.key});

  @override
  State<DoctorRequestPage> createState() => _DoctorRequestPageState();
}

class _DoctorRequestPageState extends State<DoctorRequestPage> {

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _requestDatabase =
  FirebaseDatabase.instance.ref().child('Requests');

  List<Booking> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchBookings();
  }

  // ✅ FETCH DATA (FIXED)
  Future<void> _fetchBookings() async {
    String? currentUserId = _auth.currentUser?.uid;

    if (currentUserId != null) {
      _bookings.clear(); // ✅ IMPORTANT

      final event = await _requestDatabase
          .orderByChild('receiver')
          .equalTo(currentUserId)
          .once();

      if (event.snapshot.value != null) {
        Map<dynamic, dynamic> bookingMap =
        event.snapshot.value as Map<dynamic, dynamic>;

        bookingMap.forEach((key, value) {
          Map<String, dynamic> data =
          Map<String, dynamic>.from(value);

          data['id'] = key; // ✅ VERY IMPORTANT

          _bookings.add(Booking.fromMap(data));
        });
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  // ✅ MAIN UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Requests'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
          ? const Center(child: Text('No booking available'))
          : ListView.builder(
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          final booking = _bookings[index];

          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(
                booking.description,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                  'Date: ${booking.date}\nTime: ${booking.time}'),
              trailing: Text(
                booking.status,
                style: TextStyle(
                  color: _getStatusColor(booking.status),
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () => _showStatusDialog(
                booking.id,
                booking.status,
              ),
            ),
          );
        },
      ),
    );
  }

  // ✅ STATUS COLOR
  Color _getStatusColor(String status) {
    switch (status) {
      case 'Accepted':
        return Colors.green;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  // ✅ DIALOG (FIXED)
  void _showStatusDialog(String requestId, String requestStatus) {
    String selectedStatus = requestStatus; // ✅ important

    List<String> statusList = ['Pending', 'Accepted', 'Rejected'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Update Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Select new status'),
                  const SizedBox(height: 10),

                  ...statusList.map((status) {
                    return RadioListTile(
                      title: Text(status),
                      value: status,
                      groupValue: selectedStatus,
                      onChanged: (value) {
                        setState(() {
                          selectedStatus = value.toString();
                        });
                      },
                    );
                  }).toList(),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    await _updateRequestStatus(requestId, selectedStatus);
                    Navigator.pop(context);
                  },
                  child: const Text("Update"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ✅ UPDATE FUNCTION (NO DUPLICATE)
  Future<void> _updateRequestStatus(
      String requestId, String status) async {

    await _requestDatabase.child(requestId).update({
      'status': status,
    });

    await _fetchBookings(); // refresh
  }
}