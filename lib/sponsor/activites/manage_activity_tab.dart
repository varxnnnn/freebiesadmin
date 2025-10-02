import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ManageActivityTab extends StatefulWidget {
  const ManageActivityTab({super.key});

  @override
  State<ManageActivityTab> createState() => _ManageActivityTabState();
}

class _ManageActivityTabState extends State<ManageActivityTab> {
  String? sponsorId;

  @override
  void initState() {
    super.initState();
    loadSponsorId();
  }

  Future<void> loadSponsorId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      sponsorId = prefs.getString('sponsorId');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (sponsorId == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("activities")
          .where("sponsor_id", isEqualTo: sponsorId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No activities created yet."));
        }

        final activities = snapshot.data!.docs;

        return ListView.builder(
          itemCount: activities.length,
          itemBuilder: (context, index) {
            final doc = activities[index];
            final data = doc.data() as Map<String, dynamic>;

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(data['title'] ?? ""),
                subtitle: Text("${data['description'] ?? ""}\nPoints: ${data['points']}"),
                trailing: Text(data['status'] ?? ""),
                onTap: () {
                  // later: Navigate to edit/update activity page
                },
              ),
            );
          },
        );
      },
    );
  }
}
