import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CreateRewardsTab extends StatefulWidget {
  const CreateRewardsTab({super.key});

  @override
  _CreateRewardsTabState createState() => _CreateRewardsTabState();
}

class _CreateRewardsTabState extends State<CreateRewardsTab> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController costController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController customTypeController = TextEditingController();

  bool loading = false;
  String? sponsorId;

  String selectedType = "points";
  final List<String> rewardTypes = ["points", "coins", "vouchers", "products", "others"];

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

  Future<void> createReward() async {
    if (sponsorId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sponsor ID not found")),
      );
      return;
    }

    String typeToSave =
    selectedType == "others" ? customTypeController.text.trim() : selectedType;

    if (titleController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        typeToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all required fields")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      // Generate a unique rewardId that will be the same in both collections
      final rewardDocRef =
      FirebaseFirestore.instance.collection('sponsor_rewards').doc();
      final rewardId = rewardDocRef.id;

      final rewardData = {
        "reward_id": rewardId,
        "title": titleController.text,
        "description": descriptionController.text,
        "cost_points": int.tryParse(costController.text) ?? 0,
        "stock": int.tryParse(stockController.text) ?? 0,
        "type": typeToSave,
        "status": "active",
        "sponsor_id": sponsorId,
        "created_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
        "expiry_date": DateTime.now().add(const Duration(days: 30)),
      };

      // 1️⃣ Save in sponsor_rewards collection with SAME rewardId
      await rewardDocRef.set(rewardData);

      // 2️⃣ Also save under sponsor subcollection with SAME rewardId
      await FirebaseFirestore.instance
          .collection('sponsors')
          .doc(sponsorId)
          .collection('rewards')
          .doc(rewardId)
          .set(rewardData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Reward created successfully")),
      );

      // Clear fields
      titleController.clear();
      descriptionController.clear();
      costController.clear();
      stockController.clear();
      customTypeController.clear();
      setState(() {
        selectedType = "points";
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
                labelText: "Title", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: descriptionController,
            decoration: const InputDecoration(
                labelText: "Description", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: costController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: "Cost Points", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: stockController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: "Stock", border: OutlineInputBorder()),
          ),
          const SizedBox(height: 10),

          // Dropdown for reward type
          DropdownButtonFormField<String>(
            value: selectedType,
            items: rewardTypes
                .map((type) => DropdownMenuItem(
              value: type,
              child:
              Text(type[0].toUpperCase() + type.substring(1)),
            ))
                .toList(),
            onChanged: (val) {
              setState(() {
                selectedType = val!;
              });
            },
            decoration: const InputDecoration(
                labelText: "Reward Type", border: OutlineInputBorder()),
          ),

          if (selectedType == "others") ...[
            const SizedBox(height: 10),
            TextField(
              controller: customTypeController,
              decoration: const InputDecoration(
                  labelText: "Custom Type", border: OutlineInputBorder()),
            ),
          ],

          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: loading ? null : createReward,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Create Reward"),
            ),
          ),
        ],
      ),
    );
  }
}
