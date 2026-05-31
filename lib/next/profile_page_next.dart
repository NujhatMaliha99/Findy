import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfilePageNext extends StatelessWidget {
  const ProfilePageNext({super.key});

  @override
  Widget build(BuildContext context) {
    final docRef =
    FirebaseFirestore.instance.collection('profiles').doc('demo_user');

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: docRef.snapshots(),
        builder: (context, snap) {
          Map<String, dynamic> data = {};

          // Firestore ডেটা থাকলে নাও, না থাকলে fallback
          if (snap.hasData && snap.data != null && snap.data!.exists) {
            data = snap.data!.data() ?? {};
          } else {
            data = {
              'name': 'Guest User',
              'about': 'Create your profile to let others know about you.',
              'imageUrl': '',
            };
          }

          final name = _firstString(data, ['name', 'displayName'], 'Guest User');
          final about =
          _firstString(data, ['about', 'bio', 'description'], '');
          final imageUrl = _firstString(data, ['imageUrl', 'photoUrl', 'avatar'], '');

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundImage:
                  imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                  child: imageUrl.isEmpty
                      ? const Icon(Icons.person, size: 50)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                if (about.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('About',
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(about),
                  ),
                ],

                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text('My Items',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),

                // My Items: ownerId == 'demo_user' থাকলে দেখাই, না থাকলে প্লেসহোল্ডার
                _MyItemsGrid(ownerId: 'demo_user'),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// data থেকে প্রথম যে key মিলে string ভ্যালু পাওয়া যায় সেটাই রিটার্ন
String _firstString(Map<String, dynamic> data, List<String> keys, String def) {
  for (final k in keys) {
    final v = data[k];
    if (v is String && v.trim().isNotEmpty) return v.trim();
  }
  return def;
}

class _MyItemsGrid extends StatelessWidget {
  final String ownerId;
  const _MyItemsGrid({required this.ownerId});

  @override
  Widget build(BuildContext context) {
    final q = FirebaseFirestore.instance
        .collection('found_items')
        .where('ownerId', isEqualTo: ownerId)
        .orderBy('createdAt', descending: true)
        .limit(12);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: q.snapshots(),
      builder: (context, snap) {
        // ডেটা নাই/কালেকশন নেই—প্লেসহোল্ডার কার্ড দেখাই
        if (!snap.hasData || (snap.data?.docs.isEmpty ?? true)) {
          return GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            children: List.generate(
              3,
                  (i) => Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Icon(Icons.image_not_supported)),
              ),
            ),
          );
        }

        final docs = snap.data!.docs;
        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: docs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemBuilder: (_, i) {
            final d = docs[i].data();
            final img = (d['imageUrl'] ?? d['photoUrl'] ?? d['image'] ?? '').toString();
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: img.isNotEmpty
                  ? Image.network(img, fit: BoxFit.cover)
                  : Container(
                color: Colors.grey.shade200,
                child: const Center(child: Icon(Icons.image)),
              ),
            );
          },
        );
      },
    );
  }
}