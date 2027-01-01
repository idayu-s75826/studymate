import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';
import 'subject_form_screen.dart';
import 'dashboard_screen.dart';
import 'assignment_screen.dart';
import 'profile_screen.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  int _currentIndex = 1;
  final List<Map<String, dynamic>> subjects = [];
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  Future<void> _loadSubjects() async {
    final user = _auth.currentUser;

    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('Subjects')
          .where('userId', isEqualTo: user.uid)
          .get();

      final loaded = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'id': doc.id,
          'code': data['subjectCode'] ?? data['code'] ?? '',
          'name': data['subjectName'] ?? data['name'] ?? '',
          'creditHours': data['creditHours'] ?? 0,
          'lecturer': data['lecturer'] ?? '',
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        subjects
          ..clear()
          ..addAll(loaded);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Unable to load subjects. Please try again.');
    }
  }

  Future<void> _addSubject() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const SubjectFormScreen(),
      ),
    );

    if (result == null) return;
    final user = _auth.currentUser;

    if (user == null) {
      _showMessage('Please log in again to save your subject.');
      return;
    }

    try {
      final doc = await _firestore.collection('Subjects').add({
        'userId': user.uid,
        'subjectCode': result['code'],
        'subjectName': result['name'],
        'creditHours': result['creditHours'],
        'lecturer': result['lecturer'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() => subjects.add({...result, 'id': doc.id}));
      _showMessage('Subject added and saved successfully.');
    } catch (e) {
      _showMessage('Unable to save subject. Please try again.');
    }
  }

  Future<void> _editSubject(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectFormScreen(
          subject: subjects[index],
        ),
      ),
    );

    if (result == null) return;
    final id = subjects[index]['id'];

    if (id == null) {
      _showMessage('This subject cannot be updated. Please reload.');
      return;
    }

    try {
      await _firestore.collection('Subjects').doc(id).update({
        'subjectCode': result['code'],
        'subjectName': result['name'],
        'creditHours': result['creditHours'],
        'lecturer': result['lecturer'],
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() => subjects[index] = {...result, 'id': id});
      _showMessage('Subject updated and saved successfully.');
    } catch (e) {
      _showMessage('Unable to update subject. Please try again.');
    }
  }

  Future<void> _deleteSubject(int index) async {
    final subject = subjects[index];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Delete Subject?'),
        content: Text(
          'Are you sure you want to delete ${subject['name']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    final id = subject['id'];

    if (id == null) {
      _showMessage('This subject cannot be deleted. Please reload.');
      return;
    }

    try {
      await _firestore.collection('Subjects').doc(id).delete();
      if (!mounted) return;
      setState(() => subjects.removeAt(index));
      _showMessage('Subject deleted successfully.');
    } catch (e) {
      _showMessage('Unable to delete subject. Please try again.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget _pageTitle() {
    return Row(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: const Color(0xFFEEE5FF),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.menu_book_rounded,
            color: Color(0xFF7542C5),
            size: 38,
          ),
        ),
        const SizedBox(width: 14),
        Container(
          width: 5,
          height: 82,
          decoration: BoxDecoration(
            color: const Color(0xFF7656D6),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 15),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'My Subjects',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF292342),
                  letterSpacing: -0.7,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Keep track of all your registered subjects.',
                style: TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Color(0xFF716B86),
                ),
              ),
              SizedBox(height: 10),
              SizedBox(
                width: 48,
                height: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFF7656D6),
                    borderRadius: BorderRadius.all(
                      Radius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0E8FF),
            Color(0xFFE6DAFA),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCCCF7)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFDCD0F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.layers_rounded,
              color: Color(0xFF7656D6),
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${subjects.length}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF292342),
                ),
              ),
              const Text(
                'Total Subjects',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF716B86),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const Spacer(),
          const Icon(
            Icons.auto_stories_outlined,
            color: Color(0xFF9A8AB8),
            size: 23,
          ),
        ],
      ),
    );
  }

  Widget _subjectCard(int index) {
    final subject = subjects[index];
    final lecturer = (subject['lecturer'] ?? '').toString();
    final credits = subject['creditHours'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(11, 10, 8, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECE7F5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF292342).withOpacity(0.035),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: const Color(0xFFEEE5FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Color(0xFF7542C5),
              size: 27,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        (subject['code'] ?? '').toString(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF292342),
                        ),
                      ),
                    ),
                    _cardActionButton(
                      icon: Icons.edit_rounded,
                      color: const Color(0xFF8550C9),
                      tooltip: 'Edit subject',
                      onPressed: () => _editSubject(index),
                    ),
                    _cardActionButton(
                      icon: Icons.delete_rounded,
                      color: Colors.redAccent,
                      tooltip: 'Delete subject',
                      onPressed: () => _deleteSubject(index),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  (subject['name'] ?? '').toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF292342),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: Color(0xFF827B96),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '$credits Credit Hours',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF77718D),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Container(
                      height: 16,
                      width: 1,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: const Color(0xFFD8D2E4),
                    ),
                    const Icon(
                      Icons.person_rounded,
                      size: 15,
                      color: Color(0xFF827B96),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        lecturer.isEmpty ? 'No lecturer' : lecturer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF77718D),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 29,
      height: 30,
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        visualDensity: VisualDensity.compact,
        tooltip: tooltip,
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: 19),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFECE7F5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7656D6).withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: const Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 45,
            color: Color(0xFFA18AF2),
          ),
          SizedBox(height: 12),
          Text(
            'No subjects yet',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF292342),
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Add your first subject to get started.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _addSubjectButton() {
    return Center(
      child: SizedBox(
        width: 250,
        height: 44,
        child: ElevatedButton.icon(
          onPressed: _addSubject,
          icon: const Icon(
            Icons.add_rounded,
            color: Colors.white,
            size: 19,
          ),
          label: const Text(
            'Add New Subject',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7656D6),
            foregroundColor: Colors.white,
            elevation: 1,
            shadowColor: const Color(0xFF7656D6).withOpacity(0.12),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
      ),
    );
  }

  void _navigateTo(int index) {
    if (index == 1 || index == 2) return;

    final Widget destination;

    switch (index) {
      case 0:
        destination = const DashboardScreen();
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
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 16,
          ),
          children: [
            Row(
              children: [
                const StudyMateLogo(size: 36),
                const SizedBox(width: 9),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StudyMate',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF292342),
                        ),
                      ),
                      Text(
                        'YOUR ACADEMIC COMPANION',
                        style: TextStyle(
                          fontSize: 9,
                          letterSpacing: 1.1,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF918AA8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 1,
              color: const Color(0xFFE6E0F1),
            ),
            const SizedBox(height: 22),
            _pageTitle(),
            const SizedBox(height: 24),
            _summaryCard(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subject List',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF292342),
                  ),
                ),
                Text(
                  '${subjects.length} subjects',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (subjects.isEmpty)
              _emptyState()
            else
              ...List.generate(
                subjects.length,
                    (index) => _subjectCard(index),
              ),
            const SizedBox(height: 10),
            _addSubjectButton(),
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: StudyMateBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _navigateTo,
      ),
    );
  }
}
