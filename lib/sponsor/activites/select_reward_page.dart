import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'add_questions_page.dart';

class SelectRewardPage extends StatefulWidget {
  final String title;
  final String description;
  final String type;
  final int minAge;
  final int maxAge;
  final String sponsorId;
  final int attemptsAllowed; // NEW

  const SelectRewardPage({
    super.key,
    required this.title,
    required this.description,
    required this.type,
    required this.minAge,
    required this.maxAge,
    required this.sponsorId,
    required this.attemptsAllowed, // pass attempts
  });

  @override
  State<SelectRewardPage> createState() => _SelectRewardPageState();
}

class _SelectRewardPageState extends State<SelectRewardPage> {
  String? selectedRewardId;
  int allocatedQty = 0;
  Map<String, dynamic>? selectedReward;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Step 2: Select Reward")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sponsor_rewards')
            .where('sponsor_id', isEqualTo: widget.sponsorId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No rewards available"));

          final rewards = snapshot.data!.docs;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: rewards.length,
                  itemBuilder: (context, index) {
                    final data = rewards[index].data() as Map<String, dynamic>;
                    final availableStock = data['stock'] ?? 0;
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: RadioListTile<String>(
                        title: Text("${data['title']} (${data['type']})"),
                        subtitle: Text("Available Stock: $availableStock"),
                        value: rewards[index].id,
                        groupValue: selectedRewardId,
                        onChanged: availableStock > 0
                            ? (val) {
                          setState(() {
                            selectedRewardId = val;
                            selectedReward = data;
                            allocatedQty = 1; // default 1
                          });
                        }
                            : null,
                      ),
                    );
                  },
                ),
              ),
              if (selectedReward != null) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Selected Reward: ${selectedReward!['title']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      TextField(
                        decoration: InputDecoration(
                          labelText: "Allocate Quantity (max ${selectedReward!['stock']})",
                          border: const OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (val) {
                          final qty = int.tryParse(val) ?? 0;
                          if (qty <= (selectedReward!['stock'] ?? 0)) {
                            allocatedQty = qty;
                          } else {
                            allocatedQty = selectedReward!['stock'] ?? 0;
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: allocatedQty <= 0 || allocatedQty > (selectedReward!['stock'] ?? 0)
                              ? null
                              : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddQuestionsPage(
                                  title: widget.title,
                                  description: widget.description,
                                  type: widget.type,
                                  minAge: widget.minAge,
                                  maxAge: widget.maxAge,
                                  sponsorId: widget.sponsorId,
                                  rewardId: selectedRewardId!,
                                  allocatedQty: allocatedQty,
                                  attemptsAllowed: widget.attemptsAllowed, // pass attempts
                                ),
                              ),
                            );
                          },
                          child: const Text("Next: Add Questions"),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
