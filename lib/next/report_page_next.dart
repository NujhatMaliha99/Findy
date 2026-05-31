
import 'package:flutter/material.dart';

class ReportPageNext extends StatelessWidget {
  const ReportPageNext({super.key});

  @override
  Widget build(BuildContext context) {
    final foundItems = const [
      ("https://picsum.photos/seed/wallet/800/420", "Wallet",
       "Black leather wallet with IDs", "2025-03-11", "Banani"),
      ("https://picsum.photos/seed/ring/800/420", "Ring",
       "Gold ring with small stone", "2025-03-07", "Dhanmondi"),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Report")),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (_, i) {
          final (img, title, desc, date, loc) = foundItems[i];
          return _ReportCard(
            imageUrl: img,
            title: title,
            description: desc,
            dateText: "Date Lost: $date",
            location: loc,
          );
        },
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemCount: foundItems.length,
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String imageUrl, title, description, dateText, location;
  const _ReportCard({
    required this.imageUrl,
    required this.title,
    required this.description,
    required this.dateText,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Material(
      elevation: 2,
      borderRadius: radius,
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(imageUrl, fit: BoxFit.cover),
            ),
            Container(
              color: Colors.grey.shade200,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text("Description: $description"),
                        Text(dateText),
                        Text("Location: $location"),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.deepPurple),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
