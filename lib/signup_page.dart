import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController contactPersonController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  bool loading = false;
  String role = "admin"; // default role

  Future<void> signup() async {
    if (nameController.text.isEmpty || emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final now = Timestamp.now();
      final db = FirebaseFirestore.instance;
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String docId = "";

      if (role == "admin") {
        // Create Admin document with auto-generated ID
        DocumentReference docRef = db.collection("admins").doc();
        await docRef.set({
          "name": nameController.text.trim(),
          "email": emailController.text.trim(),
          "phone": phoneController.text.trim(),
          "role": "superadmin",
          "created_at": now,
          "updated_at": now,
        });
        docId = docRef.id;
        await prefs.setString('adminId', docId); // save admin ID
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Admin created successfully!")),
        );
      } else if (role == "sponsor") {
        // Create Sponsor document
        DocumentReference docRef = db.collection("sponsors").doc();
        await docRef.set({
          "name": nameController.text.trim(),
          "contact_person": contactPersonController.text.trim(),
          "email": emailController.text.trim(),
          "phone": phoneController.text.trim(),
          "address": addressController.text.trim(),
          "status": "active",
          "created_at": now,
          "updated_at": now,
        });
        docId = docRef.id;
        await prefs.setString('sponsorId', docId); // save sponsor ID
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sponsor created successfully!")),
        );
      }

      // Optionally: clear fields
      nameController.clear();
      emailController.clear();
      phoneController.clear();
      contactPersonController.clear();
      addressController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error creating account: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Signup")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text("Create Account", style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 10),
              const Text("Sign up to get started", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 30),
              // Role Selector
              DropdownButtonFormField<String>(
                value: role,
                items: const [
                  DropdownMenuItem(value: "admin", child: Text("Admin")),
                  DropdownMenuItem(value: "sponsor", child: Text("Sponsor")),
                ],
                onChanged: (val) => setState(() => role = val!),
                decoration: const InputDecoration(labelText: "Role", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: "Phone", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 20),
              // Conditional fields for Sponsor
              if (role == "sponsor") ...[
                TextField(
                  controller: contactPersonController,
                  decoration: const InputDecoration(labelText: "Contact Person", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: "Address", border: OutlineInputBorder()),
                ),
                const SizedBox(height: 20),
              ],
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: loading ? null : signup,
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Sign Up"),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Already have an account? Login"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
