
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/req_model.dart';
import '../services/req_service.dart';

class ReqScreen extends StatefulWidget {
const ReqScreen({super.key});

@override
State<ReqScreen> createState() => _ReqScreenState();
}

class _ReqScreenState extends State<ReqScreen> {
final _formKey = GlobalKey<FormState>();
final ReqService _service = ReqService();

final patient = TextEditingController();
final units = TextEditingController();
final hospital = TextEditingController();
final city = TextEditingController();
final phone = TextEditingController();
final details = TextEditingController();

String bloodGroup = 'A+';
String urgency = 'Normal';
bool loading = false;

final Color primary = const Color(0xFFD62839);

Future<void> submitReq() async {
if (!_formKey.currentState!.validate()) return;

final user = FirebaseAuth.instance.currentUser;

if (user == null) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Please login first')),
);
return;
}

setState(() => loading = true);

try {
final req = ReqModel(
userId: user.uid,
patient: patient.text.trim(),
bloodGroup: bloodGroup,
units: units.text.trim(),
hospital: hospital.text.trim(),
city: city.text.trim(),
phone: phone.text.trim(),
urgency: urgency,
details: details.text.trim(),
);

await _service.addReq(req);

if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text('Blood request submitted successfully'),
),
);

Navigator.pop(context);
} catch (e) {
if (!mounted) return;

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Error: $e')),
);
} finally {
if (mounted) {
setState(() => loading = false);
}
}
}

Widget inputField(
String label,
TextEditingController controller, {
TextInputType type = TextInputType.text,
int lines = 1,
}) {
return Padding(
padding: const EdgeInsets.only(bottom: 15),
child: TextFormField(
controller: controller,
keyboardType: type,
maxLines: lines,
validator: (value) {
if (value == null || value.trim().isEmpty) {
return 'Please enter $label';
}
return null;
},
decoration: InputDecoration(
labelText: label,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(12),
),
),
),
);
}

@override
void dispose() {
patient.dispose();
units.dispose();
hospital.dispose();
city.dispose();
phone.dispose();
details.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text('Blood Request'),
backgroundColor: primary,
foregroundColor: Colors.white,
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
const Text(
'Request Blood',
style: TextStyle(
fontSize: 24,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 20),

inputField('Patient Name', patient),

DropdownButtonFormField<String>(
initialValue: bloodGroup,
decoration: const InputDecoration(
labelText: 'Blood Group',
border: OutlineInputBorder(),
),
items: [
'A+', 'A-', 'B+', 'B-',
'AB+', 'AB-', 'O+', 'O-',
].map((group) {
return DropdownMenuItem(
value: group,
child: Text(group),
);
}).toList(),
onChanged: (value) {
if (value != null) {
setState(() => bloodGroup = value);
}
},
),

const SizedBox(height: 15),

inputField(
'Required Units',
units,
type: TextInputType.number,
),

inputField('Hospital Name', hospital),
inputField('City', city),

inputField(
'Contact Number',
phone,
type: TextInputType.phone,
),

DropdownButtonFormField<String>(
initialValue: urgency,
decoration: const InputDecoration(
labelText: 'Emergency Level',
border: OutlineInputBorder(),
),
items: ['Normal', 'Urgent', 'Critical'].map((level) {
return DropdownMenuItem(
value: level,
child: Text(level),
);
}).toList(),
onChanged: (value) {
if (value != null) {
setState(() => urgency = value);
}
},
),

const SizedBox(height: 15),

inputField(
'Additional Details',
details,
lines: 3,
),

const SizedBox(height: 10),

ElevatedButton(
onPressed: loading ? null : submitReq,
style: ElevatedButton.styleFrom(
backgroundColor: primary,
foregroundColor: Colors.white,
padding: const EdgeInsets.all(16),
),
child: loading
? const CircularProgressIndicator(
color: Colors.white,
)
    : const Text('Submit Request'),
),
],
),
),
),
);
}
}
