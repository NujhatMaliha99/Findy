import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:find_ruhi/appbar/Profile.dart';
import 'package:find_ruhi/login_register.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:find_ruhi/reportScreen/reportScreen.dart';

class AnimatedDrawer extends StatefulWidget {
  const AnimatedDrawer({Key? key}) : super(key: key);

  @override
  State<AnimatedDrawer> createState() => _AnimatedDrawerState();
}

class _AnimatedDrawerState extends State<AnimatedDrawer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  Map<String, dynamic> _userData = {};
  bool _loadingUser = true;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _animationController.forward();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .get();
      setState(() {
        _userData = doc.data() ?? {};
        _loadingUser = false;
      });
    } else {
      setState(() => _loadingUser = false);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _closeDrawer() async {
    await _animationController.reverse();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _closeDrawer,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            // Animated overlay
            FadeTransition(
              opacity: _fadeAnimation,
              child: Container(color: Colors.black.withOpacity(0.5)),
            ),
            // Drawer content
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: SlideTransition(
                position: _slideAnimation,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.75,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(-2, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Header
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue[400]!, Colors.purple[400]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(20),
                            ),
                          ),
                          child: SafeArea(
                            bottom: false,
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 25,
                                  backgroundColor: Colors.white,
                                  backgroundImage:
                                      _userData['imageUrl'] != null &&
                                              _userData['imageUrl'].isNotEmpty
                                          ? NetworkImage(_userData['imageUrl'])
                                          : null,
                                  child: _userData['imageUrl'] == null ||
                                          _userData['imageUrl'].isEmpty
                                      ? const Icon(Iconsax.user,
                                          color: Colors.blue)
                                      : null,
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: _loadingUser
                                      ? const LinearProgressIndicator(
                                          color: Colors.white)
                                      : Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Hello, ${_userData['username'] ?? 'Guest'}!',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              _userData['email'] ?? '',
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                ),
                                IconButton(
                                  onPressed: _closeDrawer,
                                  icon: const Icon(
                                    Iconsax.close_square,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Menu items
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            children: [
                              _buildMenuItem(
                                icon: Iconsax.profile_circle,
                                title: 'Profile',
                                onTap: () {
                                  _animationController.reverse();
                                  Future.delayed(
                                      const Duration(milliseconds: 300), () {
                                    if (mounted) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const ProfileScreen()),
                                      );
                                    }
                                  });
                                },
                              ),
                              _buildMenuItem(
                                icon: Iconsax.document_text,
                                title: 'Lost Post',
                                onTap: () => _closeDrawer(),
                              ),
                              _buildMenuItem(
                                icon: Iconsax.flag,
                                title: 'Report Post',
                                onTap: () async {
                                  await _closeDrawer();
                                  if (mounted) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => ReportItemScreen()),
                                    );
                                  }
                                },
                              ),
                              _buildMenuItem(
                                icon: Iconsax.setting_2,
                                title: 'Settings',
                                onTap: () => _closeDrawer(),
                              ),
                              const Divider(thickness: 1),
                              _buildMenuItem(
                                icon: Iconsax.logout,
                                title: 'Logout',
                                isLogout: true,
                                onTap: () async {
                                  await FirebaseAuth.instance.signOut();
                                  _closeDrawer();
                                  if (mounted) {
                                    Navigator.pushReplacement(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const LoginRegisterPage()),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        // Live Total Active Users
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('users')
                              .snapshots(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              final totalUsers = snapshot.data!.size;
                              return Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Text(
                                  "Total Users: $totalUsers",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
                              );
                            } else {
                              return const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: LinearProgressIndicator(),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isLogout = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLogout
                ? Colors.red.withOpacity(0.1)
                : Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isLogout ? Colors.red[600] : Colors.blue[600],
            size: 22,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isLogout ? Colors.red[600] : Colors.grey[800],
          ),
        ),
        trailing: Icon(
          Iconsax.arrow_right_3,
          color: Colors.grey[400],
          size: 18,
        ),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        hoverColor: isLogout
            ? Colors.red.withOpacity(0.05)
            : Colors.blue.withOpacity(0.05),
      ),
    );
  }
}
