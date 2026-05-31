import 'package:find_ruhi/Home/contactTile.dart';
import 'package:find_ruhi/Home/models/foundItem.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class ContactFinder extends StatelessWidget {
  final FoundItem item;

  const ContactFinder(this.item, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            height: 4,
            width: 40,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Header
          Text(
            'Contact Finder',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),

          // Contact options
          ContactTile(
            Iconsax.profile_circle,
            'Name',
            item.finderName,
            Colors.blue,
          ),
          const SizedBox(height: 12),
          ContactTile(
            Iconsax.call,
            'Phone',
            item.finderPhone,
            Colors.green,
            onTap: () {},
          ),
          const SizedBox(height: 12),
          ContactTile(
            Iconsax.sms,
            'Email',
            item.finderEmail,
            Colors.orange,
            onTap: () {},
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: Colors.grey[300]!),
              ),
              child: const Text('Close'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}


