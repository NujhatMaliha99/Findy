import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ItemsPageNext extends StatelessWidget {
  const ItemsPageNext({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Items'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Found'), Tab(text: 'Lost')],
          ),
        ),
        body: const TabBarView(
          children: [
            _ItemsList(collection: 'found_items'),
            _ItemsList(collection: 'lost_items'),
          ],
        ),
      ),
    );
  }
}

class _ItemsList extends StatelessWidget {
  final String collection;
  const _ItemsList({required this.collection});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection(collection)
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) return Center(child: Text('No ${collection.replaceAll('_', ' ')}'));

        return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            separatorBuilder: (_ , __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
        final data = docs[i].data();

        // ---- Flexible field mapping (যেটা আছে সেটা নাও) ----
        final title = (data['title'] ??
        data['name'] ??
        data['itemName'] ??
        'Untitled')
            .toString();

        final desc = (data['description'] ??
        data['details'] ??
        data['about'] ??
        '')
            .toString();

        final location =
        (data['location'] ?? data['area'] ?? data['place'] ?? '')
            .toString();

        final img = (data['imageUrl'] ??
        data['photoUrl'] ??
        data['image'] ??
        '')
            .toString();

        String dateStr = '';
        final createdAt = data['createdAt'];
        if (createdAt is Timestamp) {
        dateStr = createdAt.toDate().toString();
        } else if (createdAt != null) {
        dateStr = createdAt.toString();
        }
        // -----------------------------------------------------

        return Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        if (img.isNotEmpty)
        AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.network(img, fit: BoxFit.cover),
        ),
        Container(
        color: Colors.grey.shade200,
        padding: const EdgeInsets.all(12),
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Expanded(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Text(title,
        style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 16)),
        if (desc.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(desc),
        ],
        if (location.isNotEmpty) Text('Location: $location'),
        if (dateStr.isNotEmpty) Text('Date: $dateStr'),
        ],
        ),
        ),
        const Icon(Icons.chevron_right,
        color: Colors.deepPurple),
        ],
        ),
        ),
        ],
        ),
        ),
        );
        },
        );
      },
    );
  }
}