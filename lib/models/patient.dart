import 'package:cloud_firestore/cloud_firestore.dart';

class Patient {
  final String id;
  final String userId;
  final String name;
  final int age;
  final String gender;
  final String diagnosis;
  final String? notes;

  Patient({
    required this.id,
    required this.userId,
    required this.name,
    required this.age,
    required this.gender,
    required this.diagnosis,
    this.notes,
  });

  factory Patient.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Patient(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      gender: data['gender'] ?? 'Unknown',
      diagnosis: data['diagnosis'] ?? '',
      notes: data['notes'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'age': age,
      'gender': gender,
      'diagnosis': diagnosis,
      'notes': notes,
    };
  }
}
