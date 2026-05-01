import 'package:appointment_1/auth/login_page.dart';
import 'package:appointment_1/doctor/doctor_home_page.dart';
import 'package:appointment_1/patent/patient_home_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {


  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {


  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseReference _database=  FirebaseDatabase.instance.ref();


  @override
  void initState() {
    super.initState();
    _checkAuthUser();
  }

  Future<void> _checkAuthUser() async {
    User? user = _auth.currentUser;

    if (user == null) {
     await Future.delayed(Duration(seconds: 3));
     _navigateToLogin();


    } else {
      DatabaseReference userRef = _database.child('Doctor').child(user.uid);
      DataSnapshot snapshot = await userRef.get();

      if (snapshot.exists){
        await Future.delayed(Duration(seconds: 3));
        _navigateToDoctorHomePage();
      }else{
        userRef = _database.child('Patient').child(user.uid);
        snapshot = await userRef.get();

        if (snapshot.exists){
          await Future.delayed(Duration(seconds: 3));
          _navigateToPatientHomePage();
        }else{
          await Future.delayed(Duration(seconds: 3));
          _navigateToLogin();
      }
    }
    }
  }






  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
         width: MediaQuery.of(context).size.width,
          // height: MediaQuery.of(context).size.height,
           color: Color(0xff0064FA),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
              children: [

                Padding(
                  padding: const EdgeInsets.only(top: 20.0,right: 10.0),
                  child: Text('D+', style: GoogleFonts.poppins(fontSize: 48, color:Colors.white,fontWeight: FontWeight.bold),),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: Text(
                    textAlign: TextAlign.end,
                    'Transforming\nHealthcare',
                    style: GoogleFonts.poppins(fontSize: 28, color:Colors.white),),
                ),

                   SizedBox(height: 20),
                Image.asset('assets/images/dna_image.png',)


              ],
          ),
        ),
      )
    );



  }

  void _navigateToLogin() {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => LoginPage()));
  }

  void _navigateToDoctorHomePage() {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => DoctorHomePage()));
  }

  void _navigateToPatientHomePage() {
    Navigator.of(context).push(MaterialPageRoute(builder: (context) => PatientHomePage()));
  }
}

