import 'package:flutter/material.dart';

import 'package:find_ruhi/next/profile_page_next.dart';
import 'package:find_ruhi/next/profile_create_page_next.dart';
import 'package:find_ruhi/next/items_page_next.dart';
import 'package:find_ruhi/next/notifications_page_next.dart';
import 'package:find_ruhi/next/inbox_page_firestore_next.dart';

import 'Home.dart';

class Homepage extends StatefulWidget {
  const Homepage({Key? key}) : super(key: key);

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int selectedindex = 0;

  static const List<Widget> _pages = <Widget>[
    Home(),
    Home(), // place holder; notifications/items/messages push করা হবে
    Home(),
  ];

  void _openAfterDrawerClose(Widget page) {
    Navigator.of(context).pop();
    Future.delayed(const Duration(milliseconds: 180), () {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(selectedindex),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Hello, Ruhi!'),
              accountEmail: Text(''),
              currentAccountPicture: CircleAvatar(child: Icon(Icons.person)),
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Profile'),
              onTap: () => _openAfterDrawerClose(const ProfilePageNext()),
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Create/Update Profile'),
              onTap: () => _openAfterDrawerClose(const ProfileCreatePageNext()),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        currentIndex: selectedindex,
        selectedItemColor: Colors.black87,
        iconSize: 20,
        elevation: 5,
        onTap: (i) {
          if (i == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsPageNext()),
            );
            return;
          }
          if (i == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ItemsPageNext()),
            );
            return;
          }
          if (i == 3) {
            // ✅ Minimal change only here: use named route so currentAlias is injected by main.dart
            Navigator.pushNamed(context, '/inbox');
            return;
          }
          setState(() => selectedindex = i);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifications'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Items'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Messages'),
        ],
      ),
    );
  }
}
