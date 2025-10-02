import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupPage extends StatefulWidget {
  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _auth = FirebaseAuth.instance;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();

  // Sponsor-only fields
  final contactPersonController = TextEditingController();
  final addressController = TextEditingController();

  String role = "admin"; // default role
  final _formKey = GlobalKey<FormState>();

  Future<void> _signup() async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      String uid = userCred.user!.uid;

      if (role == "admin") {
        await FirebaseFirestore.instance.collection("admins").doc(uid).set({
          "name": nameController.text,
          "email": emailController.text,
          "phone": phoneController.text,
          "role": "superadmin",
          "created_at": FieldValue.serverTimestamp(),
          "updated_at": FieldValue.serverTimestamp(),
        });
      } else if (role == "sponsor") {
        await FirebaseFirestore.instance.collection("sponsors").doc(uid).set({
          "name": nameController.text,
          "contact_person": contactPersonController.text,
          "email": emailController.text,
          "phone": phoneController.text,
          "address": addressController.text,
          "status": "active",
          "created_at": FieldValue.serverTimestamp(),
          "updated_at": FieldValue.serverTimestamp(),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Signup Successful!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Signup")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Role selector
              DropdownButtonFormField<String>(
                value: role,
                decoration: InputDecoration(labelText: "Select Role"),
                items: ["admin", "sponsor"]
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    role = val!;
                  });
                },
              ),

              // Common fields
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: "Name"),
              ),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(labelText: "Email"),
              ),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: "Password"),
              ),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "Phone"),
              ),

              // Sponsor-only fields
              if (role == "sponsor") ...[
                TextFormField(
                  controller: contactPersonController,
                  decoration: InputDecoration(labelText: "Contact Person"),
                ),
                TextFormField(
                  controller: addressController,
                  decoration: InputDecoration(labelText: "Address"),
                ),
              ],

              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _signup,
                child: Text("Sign Up"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
