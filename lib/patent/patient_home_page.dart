import 'package:appointment_1/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../doctor/doctor_list_page.dart';
import 'chat_list_page.dart';

class PatientHomePage extends StatefulWidget {
  const PatientHomePage({super.key});

  @override
  State<PatientHomePage> createState() => _PatientHomePageState();
}

class _PatientHomePageState extends State<PatientHomePage> {

  int _selectedIndex = 0;

  final List<Widget> _children = [
    DoctorListPage(),
    ChatListPage(),
    ProfilePage(),
  ];
  //word a vul korsa video te
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

Future<bool> _onWillPop() async {
    return await showDialog(context: context,
      builder: (context) => AlertDialog(
        title: Text('Are you sure?'),
        content: Text('Do you want to exit the app?'),
        actions: <Widget>[
          TextButton(
            onPressed: () {
                 Navigator.of(context).pop(false);
        },
            child: Text('No'),
          ),
          TextButton(
            onPressed: () {
                  Navigator.of(context).pop(true);
                  SystemNavigator.pop();
                } ,
            child: Text('Yes'),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: _children.elementAt(_selectedIndex),
        bottomNavigationBar: BottomNavigationBar(items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(
                  Icons.home_filled
              ),
              label: 'Home'
            ),


          BottomNavigationBarItem(
              icon: Icon(
                  Icons.chat
              ),
              label: 'Chat'
          ),


          BottomNavigationBarItem(
              icon: Icon(
                  Icons.person
              ),
              label: 'Profile'
          ),
        ],
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blue,
          onTap: _onItemTapped,
        ),
      ),
    );
  }
}
