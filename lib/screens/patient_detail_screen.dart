import 'package:flutter/material.dart';
import '../services/patient_service.dart';
import '../models/patient.dart';
import '../models/vital_sign.dart';
import '../models/medication.dart';
import 'add_vital_screen.dart';
import 'add_medication_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  PatientDetailScreen({super.key, required this.patientId});
  final PatientService _service = PatientService();

  Future<Patient?> _fetchPatient() async {
    final doc = await FirebaseFirestore.instance.collection('patients').doc(patientId).get();
    if (!doc.exists) return null;
    return Patient.fromDoc(doc as DocumentSnapshot<Map<String,dynamic>>);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Patient?>(
      future: _fetchPatient(),
      builder: (context, snapshot) {
        final patient = snapshot.data;
        return Scaffold(
          appBar: AppBar(title: Text(patient?.name ?? 'Patient')),
          body: Column(
            children: [
              if (patient != null)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(patient.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text('Age: ${patient.age} • ${patient.gender}'),
                      if (patient.diagnosis != null) Text('Diagnosis: ${patient.diagnosis}'),
                    ],
                  ),
                ),
              Expanded(
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      const TabBar(tabs: [Tab(text: 'Vitals'), Tab(text: 'Medications')]),
                      Expanded(
                        child: TabBarView(children: [
                          // Vitals tab
                          StreamBuilder<List<VitalSign>>(
                            stream: _service.streamVitals(patientId),
                            builder: (context, snap) {
                              final vitals = snap.data ?? [];
                              if (snap.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              if (vitals.isEmpty) return const Center(child: Text('No vitals recorded'));
                              return ListView.builder(
                                itemCount: vitals.length,
                                itemBuilder: (ctx, i) {
                                  final v = vitals[i];
                                  return ListTile(
                                    title: Text('PR ${v.pulseRate} bpm • ${v.temperature}°C'),
                                    subtitle: Text('${v.systolicBP}/${v.diastolicBP} mmHg • O₂ ${v.oxygenSaturation}%\n${v.dateTime}'),
                                    isThreeLine: true,
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => _service.deleteVital(patientId, v.id),
                                    ),
                                  );
                                },
                              );
                            },
                          ),

                          // Meds tab
                          StreamBuilder<List<Medication>>(
                            stream: _service.streamMedications(patientId),
                            builder: (context, snap) {
                              final meds = snap.data ?? [];
                              if (snap.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              if (meds.isEmpty) return const Center(child: Text('No medications recorded'));
                              return ListView.builder(
                                itemCount: meds.length,
                                itemBuilder: (ctx, i) {
                                  final m = meds[i];
                                  return ListTile(
                                    title: Text(m.name),
                                    subtitle: Text('${m.dosage}\n${m.time}'),
                                    isThreeLine: true,
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete),
                                      onPressed: () => _service.deleteMedication(patientId, m.id),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ]),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Add'),
            onPressed: () async {
              final choice = await showModalBottomSheet<String>(
                context: context,
                builder: (ctx) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.favorite),
                      title: const Text('Add Vitals'),
                      onTap: () => Navigator.pop(ctx, 'vital'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.medication),
                      title: const Text('Add Medication'),
                      onTap: () => Navigator.pop(ctx, 'med'),
                    ),
                  ],
                ),
              );
              if (choice == 'vital') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => AddVitalScreen(patientId: patientId)));
              } else if (choice == 'med') {
                Navigator.push(context, MaterialPageRoute(builder: (_) => AddMedicationScreen(patientId: patientId)));
              }
            },
          ),
        );
      },
    );
  }
}