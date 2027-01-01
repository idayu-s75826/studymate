
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';
import '../services/auth_service.dart';

import 'dashboard_screen.dart';
import 'subject_screen.dart';
import 'assignment_screen.dart';
import 'welcome_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color primaryColor = Color(0xFF7656D6);
  static const Color backgroundColor = Color(0xFFF8F6FF);
  static const Color textColor = Color(0xFF292342);

  int _currentIndex = 4;
  final AuthService _authService = AuthService();

  bool _isLoggingOut = false;

  String studentName = 'Loading...';
  String studentEmail = 'Loading...';
  String studentId = 'Loading...';
  String university = 'Loading...';
  String faculty = 'Loading...';
  String programme = 'Loading...';
  String profileImageUrl = '';

  @override
  void initState() {
    super.initState();
    _loadStudentProfile();
  }

  Future<void> _loadStudentProfile() async {
    var user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      setState(() {
        studentName = 'Not available';
        studentEmail = 'Not available';
        studentId = 'Not available';
        university = 'Not available';
        faculty = 'Not available';
        programme = 'Not available';
        profileImageUrl = '';
      });
      return;
    }

    try {
      await user.reload();
      user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user.uid)
          .get();

      final data = doc.data() ?? {};
      final email = user.email ?? '';

      if (email.isNotEmpty && data['email'] != email) {
        await FirebaseFirestore.instance
            .collection('Users')
            .doc(user.uid)
            .update({'email': email});
      }

      if (!mounted) return;
      setState(() {
        studentName = (data['name'] as String?)?.trim().isNotEmpty == true
            ? (data['name'] as String).trim()
            : 'Not provided';
        studentEmail = email.isNotEmpty ? email : 'Not provided';
        studentId = (data['matricNumber'] as String?)?.trim().isNotEmpty == true
            ? (data['matricNumber'] as String).trim()
            : 'Not provided';
        university = (data['university'] as String?)?.trim().isNotEmpty == true
            ? (data['university'] as String).trim()
            : 'Not provided';
        faculty = (data['faculty'] as String?)?.trim().isNotEmpty == true
            ? (data['faculty'] as String).trim()
            : 'Not provided';
        programme = (data['programme'] as String?)?.trim().isNotEmpty == true
            ? (data['programme'] as String).trim()
            : 'Not provided';
        profileImageUrl = (data['profileImageUrl'] as String?) ?? '';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        studentName = user?.displayName ?? 'Unable to load';
        studentEmail = user?.email ?? 'Unable to load';
        studentId = 'Unable to load';
        university = 'Unable to load';
        faculty = 'Unable to load';
        programme = 'Unable to load';
        profileImageUrl = '';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load student information.'),
        ),
      );
    }
  }

  Future<void> _editProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfileScreen(
          currentName: studentName,
          currentEmail: studentEmail,
        ),
      ),
    );

    if (result == true) await _loadStudentProfile();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Logout',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _isLoggingOut = true);

    try {
      await _authService.logout();
      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const WelcomeScreen(),
        ),
            (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to log out. Please try again.'),
        ),
      );
    }
  }

  Widget _buildProfileImage() {
    return CircleAvatar(
      radius: 35,
      backgroundColor: Colors.white,
      child: ClipOval(
        child: SizedBox(
          width: 70,
          height: 70,
          child: profileImageUrl.isNotEmpty
              ? Image.network(
            profileImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.person_rounded,
              size: 40,
              color: primaryColor,
            ),
          )
              : const Icon(
            Icons.person_rounded,
            size: 40,
            color: primaryColor,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: primaryColor, size: 19),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          children: [
            Row(
              children: [
                const StudyMateLogo(size: 38),
                const SizedBox(width: 11),
                const Text(
                  'My Profile',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(height: 1, color: const Color(0xFFE6E0F1)),
            const SizedBox(height: 17),

            // Profile identity card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF292342), primaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(19),
                boxShadow: [
                  BoxShadow(
                    color: primaryColor.withOpacity(0.14),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.75),
                        width: 2,
                      ),
                    ),
                    child: _buildProfileImage(),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          studentName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          studentEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFE8E0FF),
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 9),
                        SizedBox(
                          height: 31,
                          child: OutlinedButton.icon(
                            onPressed: _editProfile,
                            icon: const Icon(Icons.edit_rounded, size: 13),
                            label: const Text(
                              'Edit Profile',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.75),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'Student Information',
              style: TextStyle(
                color: textColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            // Combined student information card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFEEE9FF)),
              ),
              child: Column(
                children: [
                  _buildInfoRow(
                    Icons.badge_outlined,
                    'Student ID',
                    studentId,
                  ),
                  const Divider(height: 1, color: Color(0xFFF0ECF7)),
                  _buildInfoRow(
                    Icons.account_balance_outlined,
                    'University',
                    university,
                  ),
                  const Divider(height: 1, color: Color(0xFFF0ECF7)),
                  _buildInfoRow(
                    Icons.apartment_rounded,
                    'Faculty',
                    faculty,
                  ),
                  const Divider(height: 1, color: Color(0xFFF0ECF7)),
                  _buildInfoRow(
                    Icons.school_outlined,
                    'Programme',
                    programme,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 13),

            // App information
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEEE9FF)),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.auto_stories_rounded,
                    color: primaryColor,
                    size: 22,
                  ),
                  SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      'StudyMate',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Logout button
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton.icon(
                onPressed: _isLoggingOut ? null : _logout,
                icon: _isLoggingOut
                    ? const SizedBox(
                  width: 17,
                  height: 17,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.redAccent,
                  ),
                )
                    : const Icon(Icons.logout_rounded),
                label: Text(
                  _isLoggingOut ? 'Logging out...' : 'Logout',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            const Center(
              child: Text(
                'Study smarter, achieve more.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),

      bottomNavigationBar: StudyMateBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (index == _currentIndex || index == 2) return;

          Widget destination;
          switch (index) {
            case 0:
              destination = const DashboardScreen();
              break;
            case 1:
              destination = const SubjectScreen();
              break;
            case 3:
              destination = const AssignmentScreen();
              break;
            case 4:
              destination = const ProfileScreen();
              break;
            default:
              return;
          }

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => destination),
          );
        },
      ),
    );
  }
}
