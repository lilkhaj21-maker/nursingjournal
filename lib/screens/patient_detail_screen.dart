import 'package:flutter/material.dart';
import '../services/patient_service.dart';
import '../models/patient.dart';
import '../models/vital_sign.dart';
import '../models/medication.dart';
import 'add_vital_screen.dart';
import 'add_medication_screen.dart';
import 'add_patient_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  final PatientService _service = PatientService();

  PatientDetailScreen({super.key, required this.patientId});

  Future<Patient?> _fetchPatient() async {
    final doc =
        await FirebaseFirestore.instance.collection('patients').doc(patientId).get();
    if (!doc.exists) return null;
    return Patient.fromDoc(doc);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Patient?>(
      future: _fetchPatient(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final patient = snapshot.data;
        if (patient == null) {
          return const Scaffold(
            body: Center(child: Text('Patient not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(patient.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddPatientScreen(
                        patientId: patient.id,
                        existingData: {
                          "name": patient.name,
                          "age": patient.age,
                          "gender": patient.gender,
                          "diagnosis": patient.diagnosis,
                          "notes": patient.notes,
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(patient.name,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('Age: ${patient.age} • ${patient.gender}'),
                    const SizedBox(height: 10),
                    Text('Diagnosis:',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(patient.diagnosis ?? "None",
                        style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 10),
                    Text('Notes:',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(patient.notes ?? "No notes added",
                        style: const TextStyle(fontSize: 15)),
                  ],
                ),
              ),
              Expanded(
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [Tab(text: 'Vitals'), Tab(text: 'Medications')],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // Vitals tab
                            StreamBuilder<List<VitalSign>>(
                              stream: _service.streamVitals(patientId),
                              builder: (context, snap) {
                                if (snap.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                                final vitals = snap.data ?? [];
                                if (vitals.isEmpty) {
                                  return const Center(
                                      child: Text('No vitals recorded'));
                                }
                                return ListView.builder(
                                  itemCount: vitals.length,
                                  itemBuilder: (ctx, i) {
                                    final v = vitals[i];
                                    return ListTile(
                                      title: Text(
                                          'PR ${v.pulseRate} bpm • ${v.temperature}°C'),
                                      subtitle: Text(
                                          '${v.systolicBP}/${v.diastolicBP} mmHg • O₂ ${v.oxygenSaturation}%\n${v.dateTime}'),
                                      isThreeLine: true,
                                      trailing: IconButton(
                                        icon: const Icon(Icons.delete),
                                        onPressed: () =>
                                            _service.deleteVital(patientId, v.id),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),

                            // Medications tab
                            StreamBuilder<List<Medication>>(
                              stream: _service.streamMedications(patientId),
                              builder: (context, snap) {
                                if (snap.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Center(
                                      child: CircularProgressIndicator());
                                }
                                final meds = snap.data ?? [];
                                if (meds.isEmpty) {
                                  return const Center(
                                      child: Text('No medications recorded'));
                                }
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
                                        onPressed: () => _service.deleteMedication(
                                            patientId, m.id),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AddVitalScreen(patientId: patientId)),
                );
              } else if (choice == 'med') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AddMedicationScreen(patientId: patientId)),
                );
              }
            },
          ),
        );
      },
    );
  }
}