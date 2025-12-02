import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/patient.dart';
import '../models/vital_sign.dart';
import '../models/medication.dart';

class PatientService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final User? currentUser = FirebaseAuth.instance.currentUser;

  CollectionReference get patients => _db.collection('patients');

  Stream<List<Patient>> streamPatients() {
    final userId = currentUser?.uid ?? '';
    return patients
        .withConverter<Patient>(
          fromFirestore: (snapshot, _) => Patient.fromDoc(snapshot),
          toFirestore: (patient, _) => patient.toMap(),
        )
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((e) => e.data()).toList());
  }

  Stream<Patient?> streamPatient(String id) {
    return patients
      .doc(id)
      .withConverter<Patient>(
        fromFirestore: (snapshot, _) => Patient.fromDoc(snapshot),
        toFirestore: (patient, _) => patient.toMap(),
      )
      .snapshots()
      .map((doc) => doc.data());
  }

  Future<void> addPatient(Patient patient) async {
    final userId = currentUser?.uid ?? '';
    await patients.add({
      ...patient.toMap(),
      'userId': userId,
    });
  }

  Future<void> updatePatient(Patient patient) async {
    await patients.doc(patient.id).update(patient.toMap());
  }

  Future<void> deletePatient(String id) async {
    await FirebaseFirestore.instance.collection('patients').doc(id).delete();
  }

  Future<void> addMedication(String patientId, Medication med) async {
    await patients
        .doc(patientId)
        .collection('medications')
        .doc(med.id)
        .set(med.toMap());
  }

  Future<void> deleteMedication(String patientId, String medId) async {
    await patients.doc(patientId).collection('medications').doc(medId).delete();
  }

  Stream<List<Medication>> streamMedications(String patientId) {
    return patients
        .doc(patientId)
        .collection('medications')
        .withConverter<Medication>(
          fromFirestore: (snapshot, _) => Medication.fromDoc(snapshot),
          toFirestore: (med, _) => med.toMap(),
        )
        .snapshots()
        .map((snapshot) => snapshot.docs.map((e) => e.data()).toList());
  }

  Future<void> addVital(String patientId, VitalSign vital) async {
    final docRef = vital.id.isEmpty
        ? patients.doc(patientId).collection('vitals').doc()
        : patients.doc(patientId).collection('vitals').doc(vital.id);

    await docRef.set(vital.toMap());
  }

  Future<void> deleteVital(String patientId, String vitalId) async {
    await patients.doc(patientId).collection('vitals').doc(vitalId).delete();
  }

  Stream<List<VitalSign>> streamVitals(String patientId) {
    return patients
        .doc(patientId)
        .collection('vitals')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => VitalSign.fromDoc(doc)).toList());
  }
  
}
