import 'package:cloud_firestore/cloud_firestore.dart';

class Medication {
  final String id;
  final String name;
  final String dosage;
  final DateTime time;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    required this.time,
  });

  factory Medication.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['time'];
    DateTime dt;
    if (ts is Timestamp) {
      dt = ts.toDate();
    } else if (ts is String) {
      dt = DateTime.parse(ts);
    } else {
      dt = DateTime.now();
    }
    return Medication(
      id: doc.id,
      name: d['name'] ?? '',
      dosage: d['dosage'] ?? '',
      time: dt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'time': Timestamp.fromDate(time),
    };
  }
}