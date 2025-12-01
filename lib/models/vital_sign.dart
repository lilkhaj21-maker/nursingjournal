import 'package:cloud_firestore/cloud_firestore.dart';

class VitalSign {
  final String id;
  final int pulseRate;
  final int systolicBP;
  final int diastolicBP;
  final int respiratoryRate;
  final double temperature;
  final double oxygenSaturation;
  final DateTime dateTime;

  VitalSign({
    required this.id,
    required this.pulseRate,
    required this.systolicBP,
    required this.diastolicBP,
    required this.respiratoryRate,
    required this.temperature,
    required this.oxygenSaturation,
    required this.dateTime,
  });

  factory VitalSign.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    final ts = d['dateTime'];
    DateTime dt;
    if (ts is Timestamp) {
      dt = ts.toDate();
    } else if (ts is String) {
      dt = DateTime.parse(ts);
    } else {
      dt = DateTime.now();
    }
    return VitalSign(
      id: doc.id,
      pulseRate: (d['pulseRate'] as num?)?.toInt() ?? 0,
      systolicBP: (d['systolicBP'] as num?)?.toInt() ?? 0,
      diastolicBP: (d['diastolicBP'] as num?)?.toInt() ?? 0,
      respiratoryRate: (d['respiratoryRate'] as num?)?.toInt() ?? 0,
      temperature: (d['temperature'] as num?)?.toDouble() ?? 0.0,
      oxygenSaturation: (d['oxygenSaturation'] as num?)?.toDouble() ?? 0,
      dateTime: dt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pulseRate': pulseRate,
      'systolicBP': systolicBP,
      'diastolicBP': diastolicBP,
      'respiratoryRate': respiratoryRate,
      'temperature': temperature,
      'oxygenSaturation': oxygenSaturation,
      'dateTime': Timestamp.fromDate(dateTime),
    };
  }
}
