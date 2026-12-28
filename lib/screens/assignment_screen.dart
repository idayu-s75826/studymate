
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';
import 'assignment_form_screen.dart';
import 'assignment_details_screen.dart';

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});

  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  int _currentIndex = 3;

  String selectedFilter = 'All';

  final List<Map<String, dynamic>> assignments = [
    {
      'title': 'Mobile App Development Project',
      'description': 'Complete the mobile application project.',
      'subject': 'CSM3226',
      'dueDate': DateTime(2026, 12, 30),
      'priority': 'High',
      'status': 'In Progress',
    },
    {
      'title': 'Database Assignment',
      'description': 'Complete the database exercises.',
      'subject': 'CSM3114',
      'dueDate': DateTime(2026, 12, 29),
      'priority': 'Medium',
      'status': 'Pending',
    },
    {
      'title': 'UI Design Report',
      'description': 'Prepare the UI design report.',
      'subject': 'CSM3103',
      'dueDate': DateTime(2026, 12, 24),
      'priority': 'High',
      'status': 'Pending',
    },
    {
      'title': 'Neural Network Exercise',
      'description': 'Complete the neural network exercise.',
      'subject': 'CSF3253',
      'dueDate': DateTime(2026, 12, 20),
      'priority': 'Low',
      'status': 'Completed',
    },
  ];

  List<Map<String, dynamic>> get filteredAssignments {
    if (selectedFilter == 'All') {
      return assignments;
    }

    return assignments
        .where((assignment) =>
    assignment['status'] == selectedFilter)
        .toList();
  }

  // Add assignment
  Future<void> _addAssignment() async {
    final newAssignment =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => const AssignmentFormScreen(),
      ),
    );

    if (newAssignment != null) {
      setState(() {
        assignments.add(newAssignment);
      });

      _showMessage('Assignment added successfully.');
    }
  }

  // Edit assignment
  Future<void> _editAssignment(
      int index,
      ) async {
    final updatedAssignment =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentFormScreen(
          assignment: assignments[index],
        ),
      ),
    );

    if (updatedAssignment != null) {
      setState(() {
        assignments[index] = updatedAssignment;
      });

      _showMessage('Assignment updated successfully.');
    }
  }

  // View assignment details
  Future<void> _viewAssignment(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentDetailsScreen(
          assignment: assignments[index],
        ),
      ),
    );

    if (!mounted || result == null) return;

    if (result['_deleted'] == true) {
      setState(() {
        assignments.removeAt(index);
      });

      _showMessage('Assignment deleted successfully.');
    } else {
      setState(() {
        assignments[index] = result;
      });

      _showMessage('Assignment updated successfully.');
    }
  }

  // Delete assignment
  Future<void> _deleteAssignment(
      int index,
      ) async {
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Delete Assignment?'),
          content: Text(
            'Are you sure you want to delete '
                '${assignments[index]['title']}?',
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
        assignments.removeAt(index);
      });

      _showMessage('Assignment deleted successfully.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')} '
        '${_monthName(date.month)} ${date.year}';
  }

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April',
      'May', 'June', 'July', 'August',
      'September', 'October', 'November', 'December',
    ];

    return months[month - 1];
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.redAccent;
      case 'Medium':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Completed':
        return Colors.green;
      case 'In Progress':
        return const Color(0xFF7667D8);
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = assignments
        .where((a) => a['status'] == 'Pending')
        .length;

    final inProgressCount = assignments
        .where((a) => a['status'] == 'In Progress')
        .length;

    final completedCount = assignments
        .where((a) => a['status'] == 'Completed')
        .length;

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
                const Column(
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
                      'Manage your assignments',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 28),

            const Text(
              'My Assignments',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292642),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Stay organised and keep track of your tasks.',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 22),

            // Assignment overview
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF9A8CEB),
                    Color(0xFF7667D8),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assignment Overview',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _buildSummaryItem(
                        'Total',
                        assignments.length,
                        Icons.assignment_rounded,
                      ),
                      _buildSummaryItem(
                        'Pending',
                        pendingCount,
                        Icons.pending_actions_rounded,
                      ),
                      _buildSummaryItem(
                        'In Progress',
                        inProgressCount,
                        Icons.autorenew_rounded,
                      ),
                      _buildSummaryItem(
                        'Completed',
                        completedCount,
                        Icons.check_circle_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const Text(
              'Your Tasks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292642),
              ),
            ),

            const SizedBox(height: 14),

            // Status filters
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  'All',
                  'Pending',
                  'In Progress',
                  'Completed',
                ].map((filter) {
                  final isSelected = selectedFilter == filter;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      selectedColor: const Color(0xFF7667D8),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF292642),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // Assignment cards
            if (filteredAssignments.isEmpty)
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.assignment_outlined,
                      size: 45,
                      color: Color(0xFF9A8CEB),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No assignments found',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292642),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'There are no assignments in this category.',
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
              ...filteredAssignments.map((assignment) {
                final index = assignments.indexOf(assignment);
                final dueDate = assignment['dueDate'] as DateTime;

                return InkWell(
                    onTap: () => _viewAssignment(index),
                    borderRadius: BorderRadius.circular(17),
                    child: Container(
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
                          Expanded(
                            child: Text(
                              assignment['subject'],
                              style: const TextStyle(
                                color: Color(0xFF7667D8),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          IconButton(
                            onPressed: () =>
                                _editAssignment(index),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Color(0xFF7667D8),
                              size: 20,
                            ),
                            tooltip: 'Edit assignment',
                          ),

                          IconButton(
                            onPressed: () =>
                                _deleteAssignment(index),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                              size: 21,
                            ),
                            tooltip: 'Delete assignment',
                          ),
                        ],
                      ),

                      Row(
                        children: [
                          _buildTag(
                            assignment['priority'],
                            _getPriorityColor(
                              assignment['priority'],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildTag(
                            assignment['status'],
                            _getStatusColor(
                              assignment['status'],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        assignment['title'],
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF292642),
                        ),
                      ),

                      const SizedBox(height: 13),

                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 15,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Due: ${_formatDate(dueDate)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                    ),
                );
              }),

            const SizedBox(height: 10),

            // Add assignment button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _addAssignment,
                icon: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                ),
                label: const Text(
                  'Add New Assignment',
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

  Widget _buildSummaryItem(
      String label,
      int count,
      IconData icon,
      ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 7),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
