import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'select_reward_page.dart';

class CreateActivityPage extends StatefulWidget {
  const CreateActivityPage({super.key});

  @override
  State<CreateActivityPage> createState() => _CreateActivityPageState();
}

class _CreateActivityPageState extends State<CreateActivityPage> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController minAgeController = TextEditingController(text: "18");
  final TextEditingController maxAgeController = TextEditingController(text: "60");
  final TextEditingController attemptsController = TextEditingController(text: "1"); // NEW

  String selectedType = "quiz";
  final List<String> activityTypes = ["quiz", "poll", "survey", "game", "others"];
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

  void goToRewardSelection() {
    if (titleController.text.isEmpty || descriptionController.text.isEmpty || attemptsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please fill all required fields")));
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SelectRewardPage(
          title: titleController.text.trim(),
          description: descriptionController.text.trim(),
          type: selectedType,
          minAge: int.tryParse(minAgeController.text) ?? 18,
          maxAge: int.tryParse(maxAgeController.text) ?? 60,
          sponsorId: sponsorId!,
          attemptsAllowed: int.tryParse(attemptsController.text) ?? 1, // pass attempts
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Step 1: Activity Info")),
      body: sponsorId == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: "Title")),
            const SizedBox(height: 10),
            TextField(controller: descriptionController, decoration: const InputDecoration(labelText: "Description")),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedType,
              items: activityTypes.map((type) => DropdownMenuItem(value: type, child: Text(type))).toList(),
              onChanged: (val) => setState(() => selectedType = val!),
              decoration: const InputDecoration(labelText: "Activity Type", border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: TextField(
                      controller: minAgeController,
                      decoration: const InputDecoration(labelText: "Min Age"),
                      keyboardType: TextInputType.number,
                    )),
                const SizedBox(width: 10),
                Expanded(
                    child: TextField(
                      controller: maxAgeController,
                      decoration: const InputDecoration(labelText: "Max Age"),
                      keyboardType: TextInputType.number,
                    )),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: attemptsController,
              decoration: const InputDecoration(labelText: "Attempts Allowed"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: goToRewardSelection,
                child: const Text("Next: Select Reward"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
