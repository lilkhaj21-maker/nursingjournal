import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/patient.dart';
import '../services/patient_service.dart';

class AddPatientScreen extends StatefulWidget {
  final String? patientId;
  final Map<String, dynamic>? existingData;

  const AddPatientScreen({
    super.key,
    this.patientId,
    this.existingData,
  });

  @override
  State<AddPatientScreen> createState() => _AddPatientScreenState();
}

class _AddPatientScreenState extends State<AddPatientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _genderCtrl = ValueNotifier<String>('Male');
  final _diagCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final PatientService _service = PatientService();

  bool get isEditing => widget.patientId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final data = widget.existingData!;
      _nameCtrl.text = data["name"] ?? "";
      _ageCtrl.text = "${data["age"] ?? ""}";
      _genderCtrl.value = data["gender"] ?? "Male";
      _diagCtrl.text = data["diagnosis"] ?? "";
      _notesCtrl.text = data["notes"] ?? "";
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _genderCtrl.dispose();
    _diagCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _savePatient() async {
    if (!_formKey.currentState!.validate()) return;

    final patient = Patient(
      id: isEditing ? widget.patientId! : "",
      userId: FirebaseAuth.instance.currentUser!.uid,
      name: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? 0,
      gender: _genderCtrl.value,
      diagnosis: _diagCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );

    if (isEditing) {
      await _service.updatePatient(patient);
    } else {
    await _service.addPatient(patient);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Patient' : 'Add Patient'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _ageCtrl,
                decoration: const InputDecoration(labelText: 'Age'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              ValueListenableBuilder<String>(
                valueListenable: _genderCtrl,
                builder: (context, value, _) {
                  return DropdownButtonFormField<String>(
                    value: value,
                    items: ['Male', 'Female']
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                    onChanged: (val) => _genderCtrl.value = val!,
                    decoration: const InputDecoration(labelText: 'Gender'),
                  );
                },
              ),
              TextFormField(
                controller: _diagCtrl,
                decoration: const InputDecoration(labelText: 'Diagnosis'),
              ),
              TextFormField(
                controller: _notesCtrl,
                decoration: const InputDecoration(labelText: 'Notes'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _savePatient,
                child: const Text('Save Patient'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
