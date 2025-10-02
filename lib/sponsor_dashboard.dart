import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SponsorDashboard extends StatelessWidget {
  final String uid;
  SponsorDashboard({required this.uid});

  final rewardController = TextEditingController();

  Future<void> addReward(String title) async {
    await FirebaseFirestore.instance.collection("sponsor_rewards").add({
      "title": title,
      "status": "active",
      "created_at": FieldValue.serverTimestamp()
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Sponsor Dashboard")),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(controller: rewardController, decoration: InputDecoration(labelText: "New Reward")),
        ),
        ElevatedButton(
          onPressed: () => addReward(rewardController.text),
          child: Text("Add Reward"),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection("sponsor_rewards").snapshots(),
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
