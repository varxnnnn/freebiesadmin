import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'edit_reward_page.dart';

class ManageRewardsTab extends StatefulWidget {
  const ManageRewardsTab({super.key});

  @override
  _ManageRewardsTabState createState() => _ManageRewardsTabState();
}

class _ManageRewardsTabState extends State<ManageRewardsTab> {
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
          .collection('sponsor_rewards')
          .where('sponsor_id', isEqualTo: sponsorId)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No rewards created yet."));
        }

        final rewards = snapshot.data!.docs;

        return ListView.builder(
          itemCount: rewards.length,
          itemBuilder: (context, index) {
            final data = rewards[index].data() as Map<String, dynamic>;
            final status = data['status'] ?? 'inactive';
            final statusColor = status == 'active' ? Colors.green : Colors.red;

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(data['title'] ?? ""),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Points: ${data['cost_points']} | Stock: ${data['stock']}"),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Text("Status: "),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            status.toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () async {
                    bool confirm = await showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text("Delete Reward"),
                        content: const Text("Are you sure you want to delete this reward?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text("Cancel"),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text("Delete"),
                          ),
                        ],
                      ),
                    );

                    if (confirm) {
                      await FirebaseFirestore.instance
                          .collection('sponsor_rewards')
                          .doc(rewards[index].id)
                          .delete();

                      // Optionally delete from sponsor's subcollection
                      final subCollectionQuery = await FirebaseFirestore.instance
                          .collection('sponsors')
                          .doc(sponsorId)
                          .collection('rewards')
                          .where('title', isEqualTo: data['title'])
                          .get();

                      for (var doc in subCollectionQuery.docs) {
                        await doc.reference.delete();
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Reward deleted successfully")),
                      );
                    }
                  },
                ),
                onTap: () {
                  // Navigate to edit reward page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditRewardPage(
                        rewardId: rewards[index].id,
                        sponsorId: sponsorId!,
                        rewardData: data,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
