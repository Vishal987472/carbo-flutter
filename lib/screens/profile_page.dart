import 'package:carbonfootprint/screens/about_app_page.dart';
import 'package:carbonfootprint/screens/notifications_page.dart';
import 'package:carbonfootprint/screens/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_profile_page.dart';


class UserProfile {
  String name;
  String email;
  String imagePath;

  UserProfile({
    required this.name,
    required this.email,
    required this.imagePath,
  });
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  UserProfile? user;

  @override
  void initState() {
    super.initState();
    _fetchUserFromFirebase();
  }

  /// ✅ Fetch user data from Firestore using Firebase Auth UID
  Future<void> _fetchUserFromFirebase() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw Exception("No user logged in");
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!doc.exists) {
        throw Exception("User data not found in Firestore");
      }

      final data = doc.data()!;
      setState(() {
        user = UserProfile(
          name: data['name'] ?? 'Unknown',
          email: data['email'] ?? currentUser.email ?? 'No Email',
          imagePath: (data['imagePath'] ?? '').isNotEmpty
              ? data['imagePath']
              : 'assets/IMG_1762.JPG',
        );
      });
    } catch (e) {
      debugPrint("Error fetching user data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading profile: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        backgroundColor: Colors.green,
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // ✅ Display either network or asset image
            CircleAvatar(
              radius: 55,
              backgroundImage: const AssetImage('assets/IMG_1762.JPG'),
            ),

            const SizedBox(height: 15),

            Text(
              user!.name.isEmpty ? "No Name" : user!.name,
              style: const TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              user!.email,
              style:
              const TextStyle(fontSize: 15, color: Colors.grey),
            ),

            const SizedBox(height: 30),

            _buildProfileTile(Icons.edit, "Edit Profile", () async {
              final updatedUser = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditProfilePage(user: user!),
                ),
              );

              if (updatedUser != null) {
                setState(() {
                  user = updatedUser;
                });

                final currentUser =
                    FirebaseAuth.instance.currentUser;
                if (currentUser != null) {
                  await currentUser.updateDisplayName(updatedUser.name);
                  await currentUser
                      .updatePhotoURL(updatedUser.imagePath);
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(currentUser.uid)
                      .set({
                    'name': updatedUser.name,
                    'email': updatedUser.email,
                    'imagePath': updatedUser.imagePath,
                  }, SetOptions(merge: true));
                }
              }
            }),

            _buildProfileTile(Icons.settings, "Settings", () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()));
            }),
            _buildProfileTile(Icons.notifications, "Notifications", () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage()));
            }),
            _buildProfileTile(Icons.info, "About App", () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutAppPage()));
            }),


            const Divider(height: 40),

            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout),
              label: const Text("Logout",
                  style: TextStyle(color: Colors.white)),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (_) => false);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileTile(IconData icon, String title, VoidCallback onTap) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }
}
