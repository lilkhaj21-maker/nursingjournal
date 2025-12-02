# my_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
import 'package:flutter/material.dart';

void main() {
runApp(StudentNurseApp());
}

class StudentNurseApp extends StatelessWidget {
@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Nurse Charting',
theme: ThemeData(primarySwatch: Colors.blue),
home: PatientListScreen(),
);
}
}

class Patient {
final String name;
final int age;
final String diagnosis;

Patient({required this.name, required this.age, required this.diagnosis});
}

class PatientListScreen extends StatefulWidget {
@override
_PatientListScreenState createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
List<Patient> patients = [];

void _addPatient() {
setState(() {
patients.add(Patient(name: "John Doe", age: 45, diagnosis: "Hypertension"));
});
}

void _openPatientDetail(Patient patient) {
Navigator.push(
context,
MaterialPageRoute(builder: (context) => PatientDetailScreen(patient: patient)),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text("Patient List")),
body: ListView.builder(
itemCount: patients.length,
itemBuilder: (context, index) {
final patient = patients[index];
return ListTile(
title: Text(patient.name),
subtitle: Text("Age: ${patient.age}, Dx: ${patient.diagnosis}"),
onTap: () => _openPatientDetail(patient),
);
},
),
floatingActionButton: FloatingActionButton(
onPressed: _addPatient,
child: Icon(Icons.add),
),
);
}
}

class PatientDetailScreen extends StatelessWidget {
final Patient patient;

PatientDetailScreen({required this.patient});

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text(patient.name)),
body: Padding(
padding: const EdgeInsets.all(16.0),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text("Age: ${patient.age}", style: TextStyle(fontSize: 18)),
Text("Diagnosis: ${patient.diagnosis}", style: TextStyle(fontSize: 18)),
SizedBox(height: 20),
ElevatedButton(
onPressed: () {},
child: Text("Add Vital Signs"),
),
ElevatedButton(
onPressed: () {},
child: Text("Add Medications"),
),
],
),
),
);
}
}
import 'package:flutter/material.dart';

void main() {
runApp(StudentNurseApp());
}

class StudentNurseApp extends StatelessWidget {
@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Nurse Charting',
theme: ThemeData(primarySwatch: Colors.blue),
home: PatientListScreen(),
);
}
}

// ------------------ MODELS ------------------
class Patient {
final String name;
final int age;
final String diagnosis;
List<VitalSign> vitals = [];
List<Medication> meds = [];

Patient({required this.name, required this.age, required this.diagnosis});
}

class VitalSign {
final String bp;
final int hr;
final int rr;
final double temp;
final int o2sat;
final DateTime time;

VitalSign({
required this.bp,
required this.hr,
required this.rr,
required this.temp,
required this.o2sat,
required this.time,
});
}

class Medication {
final String name;
final String dosage;
final String time;

Medication({required this.name, required this.dosage, required this.time});
}

// ------------------ PATIENT LIST ------------------
class PatientListScreen extends StatefulWidget {
@override
_PatientListScreenState createState() => _PatientListScreenState();
}

class _PatientListScreenState extends State<PatientListScreen> {
List<Patient> patients = [];

void _addPatient() {
setState(() {
patients.add(
Patient(name: "John Doe", age: 45, diagnosis: "Hypertension"),
);
});
}

void _openPatientDetail(Patient patient) {
Navigator.push(
context,
MaterialPageRoute(builder: (context) => PatientDetailScreen(patient: patient)),
);
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: Text("Patient List")),
body: ListView.builder(
itemCount: patients.length,
itemBuilder: (context, index) {
final patient = patients[index];
return ListTile(
title: Text(patient.name),
subtitle: Text("Age: ${patient.age}, Dx: ${patient.diagnosis}"),
onTap: () => _openPatientDetail(patient),
);
},
),
floatingActionButton: FloatingActionButton(
onPressed: _addPatient,
child: Icon(Icons.add),
),
);
}
}

// ------------------ PATIENT DETAIL ------------------
class PatientDetailScreen extends StatefulWidget {
final Patient patient;

PatientDetailScreen({required this.patient});

@override
_PatientDetailScreenState createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
void _addVitalSign() {
showDialog(
context: context,
builder: (context) {
final bpController = TextEditingController();
final hrController = TextEditingController();
final rrController = TextEditingController();
final tempController = TextEditingController();
final o2Controller = TextEditingController();

        return AlertDialog(
          title: Text("Add Vital Signs"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: bpController, decoration: InputDecoration(labelText: "BP (e.g., 120/80)")),
                TextField(controller: hrController, decoration: InputDecoration(labelText: "HR (bpm)"), keyboardType: TextInputType.number),
                TextField(controller: rrController, decoration: InputDecoration(labelText: "RR (breaths/min)"), keyboardType: TextInputType.number),
                TextField(controller: tempController, decoration: InputDecoration(labelText: "Temp (°C)"), keyboardType: TextInputType.number),
                TextField(controller: o2Controller, decoration: InputDecoration(labelText: "O2 Saturation (%)"), keyboardType: TextInputType.number),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  widget.patient.vitals.add(
                    VitalSign(
                      bp: bpController.text,
                      hr: int.tryParse(hrController.text) ?? 0,
                      rr: int.tryParse(rrController.text) ?? 0,
                      temp: double.tryParse(tempController.text) ?? 0.0,
                      o2sat: int.tryParse(o2Controller.text) ?? 0,
                      time: DateTime.now(),
                    ),
                  );
                });
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
}

void _addMedication() {
showDialog(
context: context,
builder: (context) {
final medNameController = TextEditingController();
final dosageController = TextEditingController();
final timeController = TextEditingController();

        return AlertDialog(
          title: Text("Add Medication"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(controller: medNameController, decoration: InputDecoration(labelText: "Medication Name")),
                TextField(controller: dosageController, decoration: InputDecoration(labelText: "Dosage")),
                TextField(controller: timeController, decoration: InputDecoration(labelText: "Time (e.g., 8:00 AM)")),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  widget.patient.meds.add(
                    Medication(
                      name: medNameController.text,
                      dosage: dosageController.text,
                      time: timeController.text,
                    ),
                  );
                });
                Navigator.pop(context);
              },
              child: Text("Save"),
            ),
          ],
        );
      },
    );
}

@override
Widget build(BuildContext context) {
final patient = widget.patient;

    return Scaffold(
      appBar: AppBar(title: Text(patient.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Age: ${patient.age}", style: TextStyle(fontSize: 18)),
              Text("Diagnosis: ${patient.diagnosis}", style: TextStyle(fontSize: 18)),
              SizedBox(height: 20),

              // VITAL SIGNS LIST
              Text("Vital Signs", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ...patient.vitals.map((v) => ListTile(
                    title: Text("BP: ${v.bp}, HR: ${v.hr}, RR: ${v.rr}"),
                    subtitle: Text("Temp: ${v.temp}°C, O2: ${v.o2sat}%, Time: ${v.time.hour}:${v.time.minute}"),
                  )),

              SizedBox(height: 20),

              // MEDICATIONS LIST
              Text("Medications", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ...patient.meds.map((m) => ListTile(
                    title: Text("${m.name} - ${m.dosage}"),
                    subtitle: Text("Time: ${m.time}"),
                  )),
            ],
          ),
        ),
      ),

      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "vitals",
            onPressed: _addVitalSign,
            child: Icon(Icons.favorite),
            tooltip: "Add Vital Signs",
          ),
          SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "meds",
            onPressed: _addMedication,
            child: Icon(Icons.medical_services),
            tooltip: "Add Medication",
          ),
        ],
      ),
    );
}
}
"# nursing-journal" 
