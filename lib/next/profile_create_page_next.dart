import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfileCreatePageNext extends StatefulWidget {
  const ProfileCreatePageNext({super.key});

  @override
  State<ProfileCreatePageNext> createState() => _ProfileCreatePageNextState();
}

class _ProfileCreatePageNextState extends State<ProfileCreatePageNext> {
  final nameCtrl = TextEditingController();
  final aboutCtrl = TextEditingController();
  final imageCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create / Update Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: aboutCtrl, decoration: const InputDecoration(labelText: "About")),
            TextField(controller: imageCtrl, decoration: const InputDecoration(labelText: "Image URL")),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('profiles').doc('demo_user').set({
                  'name': nameCtrl.text,
                  'about': aboutCtrl.text,
                  'imageUrl': imageCtrl.text,
                  'updatedAt': FieldValue.serverTimestamp(),
                });
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text("Save"),
            )
          ],
        ),
      ),
    );
  }
}
