import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatelessWidget {
  final String uid;
  AdminDashboard({required this.uid});

  final activityController = TextEditingController();

  Future<void> addActivity(String title) async {
    await FirebaseFirestore.instance.collection("sponsor_activities").add({
      "title": title,
      "status": "active",
      "created_at": FieldValue.serverTimestamp()
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Admin Dashboard")),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(controller: activityController, decoration: InputDecoration(labelText: "New Activity")),
        ),
        ElevatedButton(
          onPressed: () => addActivity(activityController.text),
          child: Text("Add Activity"),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection("sponsor_activities").snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
              var docs = snapshot.data!.docs;
              return ListView.builder(
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  var data = docs[index].data() as Map<String, dynamic>;
                  return ListTile(
                    title: Text(data["title"] ?? "No Title"),
                    subtitle: Text("Status: ${data["status"]}"),
                  );
                },
              );
            },
          ),
        )
      ]),
    );
  }
}
