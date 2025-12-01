import 'package:flutter/material.dart';
import '../models/vital_sign.dart';
import '../services/patient_service.dart';
import 'package:uuid/uuid.dart';

class AddVitalScreen extends StatefulWidget {
  final String patientId;
  const AddVitalScreen({super.key, required this.patientId});

  @override
  State<AddVitalScreen> createState() => _AddVitalScreenState();
}

class _AddVitalScreenState extends State<AddVitalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pr = TextEditingController();
  final _sbp = TextEditingController();
  final _dbp = TextEditingController();
  final _rr = TextEditingController();
  final _temp = TextEditingController();
  final _o2 = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  DateTime? _selectedDateTime;
  final PatientService _service = PatientService();


  @override
  void dispose() {
    _pr.dispose();
    _sbp.dispose();
    _dbp.dispose();
    _rr.dispose();
    _temp.dispose();
    _o2.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null) {
      if (_selectedDateTime != null) {
        _selectedDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          _selectedDateTime?.hour ?? 0,
          _selectedDateTime?.minute ?? 0,
        );
      } else {
      _selectedDateTime = date;
      }
      _dateController.text = "${date.year}-${date.month}-${date.day}";
    }
  }

  Future<void> _pickTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (time != null) {
      if (_selectedDateTime != null) {
      _selectedDateTime = DateTime(
        _selectedDateTime?.year ?? DateTime.now().year,
        _selectedDateTime?.month ?? DateTime.now().month,
        _selectedDateTime?.day ?? DateTime.now().day,
        time.hour,
        time.minute,
      );
      } else {
        final now = DateTime.now();
        _selectedDateTime = DateTime(
          now.year,
          now.month,
          now.day,
          time.hour,
          time.minute,
        );
      }
      _timeController.text = time.format(context);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final v = VitalSign(
      id: const Uuid().v4(),
      pulseRate: int.tryParse(_pr.text.trim()) ?? 0,
      systolicBP: int.tryParse(_sbp.text.trim()) ?? 0,
      diastolicBP: int.tryParse(_dbp.text.trim()) ?? 0,
      respiratoryRate: int.tryParse(_rr.text.trim()) ?? 0,
      temperature: double.tryParse(_temp.text.trim()) ?? 0.0,
      oxygenSaturation: double.tryParse(_o2.text.trim()) ?? 0.0,
      dateTime: _selectedDateTime ?? DateTime.now(),
    );
    await _service.addVital(widget.patientId, v);
    if (mounted) Navigator.pop(context);
  }

  Widget _numField(String label, TextEditingController c, {String? suffix}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextFormField(
        controller: c,
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label, suffixText: suffix),
        validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
      ),
    );
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Vital Signs')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(labelText: 'Date'),
                  readOnly: true,
                  onTap: _pickDate,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _timeController,
                  decoration: const InputDecoration(labelText: 'Time'),
                  readOnly: true,
                  onTap: _pickTime,
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _numField('Pulse Rate (bpm)', _pr),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _numField('Systolic BP', _sbp)),
                    const SizedBox(width: 8),
                    Expanded(child: _numField('Diastolic BP', _dbp)),
                  ],
                ),
                const SizedBox(height: 8),
                _numField('Respiratory Rate (/min)', _rr),
                _numField('Temperature (°C)', _temp),
                _numField('Oxygen Saturation (%)', _o2),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: _save, child: const Text('Save')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
