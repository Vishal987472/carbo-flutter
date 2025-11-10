import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  final _goalController = TextEditingController();
  DateTime? _selectedDate;
  final _formKey = GlobalKey<FormState>();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// ✅ Pick a target date using date picker
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: Colors.green),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) setState(() => _selectedDate = picked);
  }

  /// ✅ Save goal to Firestore under the current user
  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate() || _selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    final user = _auth.currentUser;
    if (user == null) return;

    await _db
        .collection('goals')
        .doc(user.uid)
        .collection('items')
        .add({
      'goal': _goalController.text.trim(),
      'targetDate': _selectedDate!.toIso8601String(),
      'createdAt': DateTime.now(),
      'completed': false,
    });

    _goalController.clear();
    setState(() => _selectedDate = null);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Goal added successfully!")),
    );
  }

  /// ✅ Delete a goal
  Future<void> _deleteGoal(String docId) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db.collection('goals').doc(user.uid).collection('items').doc(docId).delete();
  }

  /// ✅ Mark a goal as complete/incomplete
  Future<void> _toggleComplete(String docId, bool value) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db
        .collection('goals')
        .doc(user.uid)
        .collection('items')
        .doc(docId)
        .update({'completed': value});
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("My Goals"),
        backgroundColor: Colors.green,
        centerTitle: true,
      ),
      body: user == null
          ? const Center(
        child: Text(
          "Please log in to view your goals.",
          style: TextStyle(color: Colors.white),
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🧩 Goal Input Card
            Card(
              color: const Color(0xFF161B22),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        "Set a New Goal",
                        style: TextStyle(
                            color: Colors.green,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _goalController,
                        validator: (val) => val!.isEmpty ? 'Enter goal' : null,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Goal Description",
                          labelStyle: TextStyle(color: Colors.white70),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.white24),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: _pickDate,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: "Target Date",
                            labelStyle: TextStyle(color: Colors.white70),
                            enabledBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.white24),
                            ),
                          ),
                          child: Text(
                            _selectedDate == null
                                ? "Select date"
                                : "${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}",
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _saveGoal,
                        icon: const Icon(Icons.check_circle_outline),
                        label: const Text("Save Goal"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),

            // 🧩 Goals List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _db
                    .collection('goals')
                    .doc(user.uid)
                    .collection('items')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return const Center(
                        child: Text("No goals yet!",
                            style: TextStyle(color: Colors.white54)));
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;

                      final targetDate = DateTime.tryParse(data['targetDate'] ?? '');
                      final formattedDate = targetDate != null
                          ? "${targetDate.year}-${targetDate.month}-${targetDate.day}"
                          : "Unknown";

                      return Card(
                        color: const Color(0xFF161B22),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: Icon(
                            data['completed']
                                ? Icons.check_circle
                                : Icons.flag,
                            color: data['completed']
                                ? Colors.green
                                : Colors.white70,
                          ),
                          title: Text(
                            data['goal'],
                            style: TextStyle(
                              color: data['completed']
                                  ? Colors.green
                                  : Colors.white,
                              decoration: data['completed']
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text(
                            "Target: $formattedDate",
                            style: const TextStyle(color: Colors.white70),
                          ),
                          trailing: Wrap(
                            spacing: 10,
                            children: [
                              Checkbox(
                                value: data['completed'] ?? false,
                                onChanged: (value) =>
                                    _toggleComplete(doc.id, value!),
                                activeColor: Colors.green,
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteGoal(doc.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
