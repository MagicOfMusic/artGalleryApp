import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/userProvider.dart';
import '../providers/galleryProvider.dart';
import 'home.dart';
import 'add.dart';
import 'login.dart';
import '../widgets/customNavBar.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111621),
      body: SafeArea(
        child: Consumer<UserProvider>(
          builder: (context, userProvider, _) {
            return Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 48),
                      const Text(
                        'Profile',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // Profile Info
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // Profile Picture
                      Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[700],
                          image: DecorationImage(
                            image: NetworkImage(
                              userProvider.avatarUrl ?? 'https://i.pravatar.cc/300',
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),


                      // Email
                      Text(
                        userProvider.email ?? 'guest@email.com',
                        style: TextStyle(
                          color: userProvider.email != null
                              ? Colors.white
                              : Colors.grey[500],
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),

                // Menu Items
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[800]?.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [

                        // Divider
                        Padding(
                          padding: const EdgeInsets.only(left: 72),
                          child: Container(
                            height: 1,
                            color: Colors.grey[700],
                          ),
                        ),

                        // Change Password
                        InkWell(
                          onTap: userProvider.isLoggedIn ? () {
                            // TODO: Відкрити екран зміни пароля
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Change password feature coming soon!'),
                              ),
                            );
                          } : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.lock_outline,
                                    color: userProvider.isLoggedIn
                                        ? const Color(0xFF008080)
                                        : Colors.grey[600],
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    'Change Password',
                                    style: TextStyle(
                                      color: userProvider.isLoggedIn
                                          ? Colors.white
                                          : Colors.grey[600],
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  color: userProvider.isLoggedIn
                                      ? Colors.grey[500]
                                      : Colors.grey[700],
                                  size: 28,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Divider
                        Padding(
                          padding: const EdgeInsets.only(left: 72),
                          child: Container(
                            height: 1,
                            color: Colors.grey[700],
                          ),
                        ),

                        // Log Out
                        InkWell(
                          onTap: userProvider.isLoggedIn ? () {
                            // Показуємо діалог підтвердження
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  backgroundColor: const Color(0xFF1c1f26),
                                  title: const Text(
                                    'Log Out',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  content: const Text(
                                    'Are you sure you want to log out?',
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      child: const Text(
                                        'Cancel',
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        // Виходимо з Firebase Auth
                                        await FirebaseAuth.instance.signOut();
                                        // Очищаємо Provider
                                        context.read<UserProvider>().logout();
                                        context.read<GalleryProvider>().clearGallery();

                                        if (!context.mounted) return;
                                        Navigator.pop(context); // Закриваємо діалог
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => const LoginScreen(),
                                          ),
                                        );
                                      },
                                      child: const Text(
                                        'Log Out',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          } : () {
                            // Якщо не залогінений, перехід на логін
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  alignment: Alignment.center,
                                  child: Icon(
                                    userProvider.isLoggedIn
                                        ? Icons.logout
                                        : Icons.login,
                                    color: Colors.red,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    userProvider.isLoggedIn ? 'Log Out' : 'Log In',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const GalleryHomeScreen(),
              ),
            );
          } else if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddArtworkScreen(),
              ),
            );
          }
        },
      ),
    );
  }
}