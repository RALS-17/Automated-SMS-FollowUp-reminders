import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FollowUpFormScreen extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final String? docId;

  const FollowUpFormScreen({super.key, this.initialData, this.docId});

  @override
  State<FollowUpFormScreen> createState() => _FollowUpFormScreenState();
}

class _FollowUpFormScreenState extends State<FollowUpFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientName = TextEditingController();
  final _phone = TextEditingController();
  final _doctor = TextEditingController();
  final _time = TextEditingController();
  final _roomNumber = TextEditingController();

  DateTime? selectedDate;
  bool isLoading = false;
  bool isEditMode = false;

  @override
  void initState() {
    super.initState();

    _patientName.addListener(_updateLive);
    _phone.addListener(_updateLive);
    _doctor.addListener(_updateLive);
    _time.addListener(_updateLive);
    _roomNumber.addListener(_updateLive);

    if (widget.initialData != null) {
      isEditMode = true;
      _patientName.text = widget.initialData!['patientName'] ?? '';
      _phone.text = widget.initialData!['phone'] ?? '';
      _doctor.text = widget.initialData!['doctor'] ?? '';
      _time.text = widget.initialData!['followupTime'] ?? '';
      _roomNumber.text = widget.initialData!['roomNumber'] ?? '';

      if (widget.initialData!['followupDate'] != null) {
        selectedDate = DateTime.parse(widget.initialData!['followupDate']);
      }
    }
  }

  void _updateLive() => setState(() {});

  @override
  void dispose() {
    _patientName.removeListener(_updateLive);
    _phone.removeListener(_updateLive);
    _doctor.removeListener(_updateLive);
    _time.removeListener(_updateLive);
    _roomNumber.removeListener(_updateLive);
    super.dispose();
  }

  Future<void> _saveFollowUp() async {
    if (_formKey.currentState!.validate() && selectedDate != null) {
      setState(() => isLoading = true);
      try {
        final data = {
          'patientName': _patientName.text.trim(),
          'phone': _phone.text.trim(),
          'doctor': _doctor.text.trim(),
          'roomNumber': _roomNumber.text.trim(),
          'followupDate': DateFormat('yyyy-MM-dd').format(selectedDate!),
          'followupTime': _time.text.trim(),
          'status': 'scheduled',
          'updatedAt': FieldValue.serverTimestamp(),
        };

        if (isEditMode && widget.docId != null) {
          await FirebaseFirestore.instance.collection('followups').doc(widget.docId).update(data);
        } else {
          await FirebaseFirestore.instance.collection('followups').add({...data, 'reminderSent': false, 'createdAt': FieldValue.serverTimestamp()});
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Saved successfully!'), backgroundColor: Color(0xFF42D900)),
        );

        if (!isEditMode) _clearForm();
        if (isEditMode && mounted) Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red));
      } finally {
        setState(() => isLoading = false);
      }
    }
  }

  void _clearForm() {
    _patientName.clear();
    _phone.clear();
    _doctor.clear();
    _time.clear();
    _roomNumber.clear();
    setState(() => selectedDate = null);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Left Fields
            Expanded(
              flex: 6,
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildTextField(_patientName, "Patient Name", Icons.person),
                        const SizedBox(height: 12),
                        _buildTextField(_phone, "Phone Number", Icons.phone),
                        const SizedBox(height: 12),
                        _buildTextField(_roomNumber, "Room Number", Icons.location_on),
                        const SizedBox(height: 12),
                        _buildTextField(_doctor, "Doctor's Name", Icons.medical_services),
                        const SizedBox(height: 12),
                        _buildTextField(_time, "Time (e.g. 10:00 AM)", Icons.access_time),
                        const SizedBox(height: 20),

                        InkWell(
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: selectedDate ?? DateTime.now().add(const Duration(days: 1)),
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (picked != null) setState(() => selectedDate = picked);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: const Color(0xFF023DE9)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, color: Color(0xFF023DE9)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    selectedDate == null ? "Select Follow-up Date" : DateFormat('MMMM dd, yyyy').format(selectedDate!),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Right: Enhanced Summary
            Expanded(
              flex: 5,
              child: Card(
                elevation: 2,
                child: Column(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const Divider(height: 20),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    _summaryRow(Icons.person, "Patient", _patientName.text),
                                    _summaryRow(Icons.phone, "Phone", _phone.text),
                                    _summaryRow(Icons.location_on, "Room", _roomNumber.text),
                                    _summaryRow(Icons.medical_services, "Doctor", _doctor.text),
                                    _summaryRow(Icons.calendar_today, "Date", 
                                        selectedDate != null ? DateFormat('MMMM dd, yyyy').format(selectedDate!) : '—'),
                                    _summaryRow(Icons.access_time, "Time", _time.text),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _saveFollowUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF42D900),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : const Text("SUBMIT", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF023DE9)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (v) => v!.isEmpty ? "Required" : null,
    );
  }

  Widget _summaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF023DE9)),
          const SizedBox(width: 12),
          SizedBox(
            width: 80,
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          const Text(":  "),
          Expanded(
            child: Text(
              value.isEmpty ? '—' : value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}