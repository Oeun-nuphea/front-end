import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:another_flushbar/flushbar.dart';

// 1. Corrected Imports
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import '../providers/auth_provider.dart';
import '../providers/favorite_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Listen to AuthProvider for name/email changes
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F5),
      appBar: AppBar(
        title: const Text(
          'Account',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 30),
            _buildProfileHeader(auth),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "ACCOUNT SETTINGS",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF64748B),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildMenuTile(
                    icon: Icons.person_outline_rounded,
                    title: "Edit Profile",
                    onTap: () => _showEditNameDialog(context, auth),
                  ),
                  _buildMenuTile(
                    icon: Icons.logout_rounded,
                    title: "Logout",
                    textColor: Colors.redAccent,
                    iconColor: Colors.redAccent,
                    onTap: () => _handleLogout(context, auth),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(AuthProvider auth) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 55,
            backgroundColor: const Color(0xFFF2F2F2),
            // Handled the NetworkImage exception with a fallback
            backgroundImage: const NetworkImage("https://i.pravatar.cc/150"),
            onBackgroundImageError: (exception, stackTrace) {
              debugPrint("Profile image load failed: $exception");
            },
            child: const Icon(
              Icons.person_rounded,
              size: 55,
              color: Color(0xFF0F172A),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          auth.name ?? auth.email?.split('@')[0] ?? "User",
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          auth.email ?? "user@example.com",
          style: const TextStyle(fontSize: 15, color: Color(0xFF64748B)),
        ),
        const SizedBox(height: 12),
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF4F425), // Your Neon Yellow
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Text(
            "PREMIUM MEMBER",
            style: TextStyle(
              color: Colors.black,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        leading: Icon(icon, color: iconColor ?? const Color(0xFF0F172A)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: textColor ?? const Color(0xFF0F172A),
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, size: 22, color: Color(0xFF94A3B8)),
        onTap: onTap,
      ),
    );
  }

  // --- BUSINESS LOGIC ---

  void _handleLogout(BuildContext context, AuthProvider authProvider) async {
    // 1. Log out from Firebase session
    await authProvider.logout();

    if (context.mounted) {
      // 2. Clear local Favorites list to prevent data leak
      Provider.of<FavoriteProvider>(context, listen: false).clearFavorites();

      // 3. Clear navigation stack and go to Login
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );

      // 4. Feedback
      Flushbar(
        message: "Logged out successfully!",
        duration: const Duration(seconds: 2),
        flushbarPosition: FlushbarPosition.TOP,
        margin: const EdgeInsets.all(20),
        borderRadius: BorderRadius.circular(16),
        backgroundColor: const Color(0xFF0F172A),
      ).show(context);
    }
  }

  void _showEditNameDialog(BuildContext context, AuthProvider authProvider) {
    final controller = TextEditingController(text: authProvider.name ?? "");

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF8F8F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Edit Name", style: TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: "Full Name",
            labelStyle: const TextStyle(color: Color(0xFF64748B)),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                await authProvider.updateName(newName);
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF4F425),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Save", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}