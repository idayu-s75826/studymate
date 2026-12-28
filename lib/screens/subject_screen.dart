
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';
import 'subject_form_screen.dart';

class SubjectScreen extends StatefulWidget {
  const SubjectScreen({super.key});

  @override
  State<SubjectScreen> createState() => _SubjectScreenState();
}

class _SubjectScreenState extends State<SubjectScreen> {
  int _currentIndex = 1;

  final List<Map<String, dynamic>> subjects = [
    {
      'code': 'CSM3114',
      'name': 'Framework Based Mobile Application Development',
      'creditHours': 3,
      'lecturer': 'Dr. Amir Idzham',
    },
    {
      'code': 'CSM3103',
      'name': 'Front-End Development',
      'creditHours': 3,
      'lecturer': 'Lecturer Name',
    },
    {
      'code': 'CSF3253',
      'name': 'Intelligent Systems',
      'creditHours': 3,
      'lecturer': 'Lecturer Name',
    },
    {
      'code': 'CSM3226',
      'name': 'Mobile Application Development',
      'creditHours': 3,
      'lecturer': 'Lecturer Name',
    },
  ];

  // Add a new subject
  Future<void> _addSubject() async {
    final newSubject = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const SubjectFormScreen(),
      ),
    );

    if (newSubject != null) {
      setState(() {
        subjects.add(newSubject);
      });

      _showMessage('Subject added successfully.');
    }
  }

  // Edit an existing subject
  Future<void> _editSubject(int index) async {
    final updatedSubject = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => SubjectFormScreen(
          subject: subjects[index],
        ),
      ),
    );

    if (updatedSubject != null) {
      setState(() {
        subjects[index] = updatedSubject;
      });

      _showMessage('Subject updated successfully.');
    }
  }

  // Delete a subject after confirmation
  Future<void> _deleteSubject(int index) async {
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Delete Subject?'),
          content: Text(
            'Are you sure you want to delete '
                '${subjects[index]['name']}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmDelete == true) {
      setState(() {
        subjects.removeAt(index);
      });

      _showMessage('Subject deleted successfully.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 20,
          ),
          children: [
            // Header
            Row(
              children: [
                const StudyMateLogo(size: 48),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StudyMate',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF292642),
                        ),
                      ),
                      Text(
                        'Manage your subjects',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Page title
            const Text(
              'My Subjects',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292642),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Keep track of all your registered subjects.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 22),

            // Subject count card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF9A8CEB),
                    Color(0xFF7667D8),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${subjects.length}',
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const Text(
                        'Total Subjects',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // Subject list heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subject List',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF292642),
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

            // Subject cards
            if (subjects.isEmpty)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 45,
                      color: Color(0xFF9A8CEB),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No subjects yet',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292642),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Add your first subject to get started.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(subjects.length, (index) {
                final subject = subjects[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(17),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF7667D8)
                            .withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0EDFF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.book_rounded,
                              color: Color(0xFF7667D8),
                              size: 22,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              subject['code'],
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF7667D8),
                              ),
                            ),
                          ),

                          // Edit button
                          IconButton(
                            onPressed: () => _editSubject(index),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF7667D8),
                              size: 20,
                            ),
                            tooltip: 'Edit subject',
                          ),

                          // Delete button
                          IconButton(
                            onPressed: () => _deleteSubject(index),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                              size: 21,
                            ),
                            tooltip: 'Delete subject',
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        subject['name'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF292642),
                        ),
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            size: 15,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            '${subject['creditHours']} Credit Hours',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 15,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              subject['lecturer'].isEmpty
                                  ? 'No lecturer added'
                                  : subject['lecturer'],
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 10),

            // Add subject button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _addSubject,
                icon: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                ),
                label: const Text(
                  'Add New Subject',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7667D8),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      // Bottom navigation
      bottomNavigationBar: StudyMateBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
