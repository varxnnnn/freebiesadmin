import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_dashboard.dart';
import 'sponsor_dashboard.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool loading = false;

  Future<void> login() async {
    try {
      setState(() => loading = true);

      // 1. Firebase Auth login
      UserCredential userCred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCred.user!.uid;

      // 2. Check Firestore role
      DocumentSnapshot adminDoc = await FirebaseFirestore.instance.collection("admins").doc(uid).get();
      if (adminDoc.exists) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => AdminDashboard(uid: uid)));
        return;
      }

      DocumentSnapshot sponsorDoc = await FirebaseFirestore.instance.collection("sponsors").doc(uid).get();
      if (sponsorDoc.exists) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => SponsorDashboard(uid: uid)));
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No role found for this user")));

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Login failed: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(children: [
          TextField(controller: emailController, decoration: InputDecoration(labelText: "Email")),
          TextField(controller: passwordController, decoration: InputDecoration(labelText: "Password"), obscureText: true),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: loading ? null : login,
            child: loading ? CircularProgressIndicator() : Text("Login"),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => SignupPage()));
            },
            child: Text("Signup Here"),
          )
        ]),
      ),
    );
  }
}
