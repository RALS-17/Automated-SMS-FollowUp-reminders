import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('followups')
          .orderBy('followupDate')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final followups = snapshot.data!.docs;

        if (followups.isEmpty) {
          return const Center(
            child: Text(
              "No follow-up schedules yet.\nAdd some from the Add Schedule tab.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "All Follow-up Schedules (${followups.length})",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Table Header
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(flex: 3, child: Text("Patient", style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text("Room", style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text("Date", style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text("Time", style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 2, child: Text("Doctor", style: TextStyle(fontWeight: FontWeight.bold))),
                    Expanded(flex: 1, child: Text("Status", style: TextStyle(fontWeight: FontWeight.bold))),
                    SizedBox(width: 50), // Action menu
                  ],
                ),
              ),

              // Table Rows
              Expanded(
                child: ListView.builder(
                  itemCount: followups.length,
                  itemBuilder: (context, index) {
                    final doc = followups[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final reminded = data['reminderSent'] ?? false;
                    final docId = doc.id;

                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              data['patientName'] ?? '',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(data['roomNumber'] ?? '-'),
                          ),
                          Expanded(flex: 2, child: Text(data['followupDate'] ?? '')),
                          Expanded(flex: 2, child: Text(data['followupTime'] ?? '')),
                          Expanded(
                            flex: 2,
                            child: Text("Dr. ${data['doctor'] ?? ''}"),
                          ),
                          Expanded(
                            flex: 1,
                            child: Chip(
                              label: Text(reminded ? "Reminded" : "Pending"),
                              backgroundColor: reminded ? Colors.green[100] : Colors.orange[100],
                              labelStyle: TextStyle(
                                color: reminded ? Colors.green[900] : Colors.orange[900],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) async {
                              if (value == 'edit') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => FollowUpFormScreen(
                                      initialData: data,
                                      docId: docId,
                                    ),
                                  ),
                                );
                              } else if (value == 'delete') {
                                bool confirm = await showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Delete Schedule?"),
                                    content: const Text("This action cannot be undone."),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, false),
                                        child: const Text("Cancel"),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(context, true),
                                        child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                      ),
                                    ],
                                  ),
                                ) ?? false;

                                if (confirm) {
                                  await FirebaseFirestore.instance
                                      .collection('followups')
                                      .doc(docId)
                                      .delete();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Schedule deleted")),
                                  );
                                }
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'edit', child: Text("Edit")),
                              const PopupMenuItem(value: 'delete', child: Text("Delete")),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}