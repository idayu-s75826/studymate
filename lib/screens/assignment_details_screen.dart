
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';
import 'assignment_form_screen.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> assignment;

  const AssignmentDetailsScreen({
    super.key,
    required this.assignment,
  });

  @override
  State<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState
    extends State<AssignmentDetailsScreen> {
  late Map<String, dynamic> assignment;

  @override
  void initState() {
    super.initState();
    assignment = Map<String, dynamic>.from(widget.assignment);
  }

  // Edit assignment
  Future<void> _editAssignment() async {
    final updatedAssignment =
    await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentFormScreen(
          assignment: assignment,
        ),
      ),
    );

    if (updatedAssignment != null) {
      setState(() {
        assignment = updatedAssignment;
      });

      // Return updated information to Assignment List
      Navigator.pop(context, updatedAssignment);
    }
  }

  // Delete assignment
  Future<void> _deleteAssignment() async {
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text(
            'Delete Assignment?',
            style: TextStyle(
              color: Color(0xFF292642),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Are you sure you want to delete '
                '"${assignment['title']}"?',
            style: const TextStyle(
              color: Color(0xFF292642),
            ),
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
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );

    if (confirmDelete == true && mounted) {
      // Tell Assignment List that this assignment was deleted
      Navigator.pop(context, {'_deleted': true});
    }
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
    final dueDate = assignment['dueDate'] as DateTime;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FF),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Color(0xFF292642),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assignment Details',
          style: TextStyle(
            color: Color(0xFF292642),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 15,
          ),
          children: [
            const Center(
              child: StudyMateLogo(size: 65),
            ),

            const SizedBox(height: 22),

            // Assignment title
            Text(
              assignment['title'] ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292642),
              ),
            ),

            const SizedBox(height: 12),

            // Subject code
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDEAFF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  assignment['subject'] ?? '',
                  style: const TextStyle(
                    color: Color(0xFF7667D8),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            // Status and priority
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assignment Status',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF292642),
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoTag(
                          'Priority',
                          assignment['priority'] ?? 'Medium',
                          _getPriorityColor(
                            assignment['priority'] ?? 'Medium',
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _buildInfoTag(
                          'Status',
                          assignment['status'] ?? 'Pending',
                          _getStatusColor(
                            assignment['status'] ?? 'Pending',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // Due date
            _buildDetailCard(
              icon: Icons.calendar_month_rounded,
              title: 'Due Date',
              value: _formatDate(dueDate),
            ),

            const SizedBox(height: 14),

            // Description
            _buildDetailCard(
              icon: Icons.description_outlined,
              title: 'Description',
              value: (assignment['description'] ?? '').isEmpty
                  ? 'No description provided.'
                  : assignment['description'],
            ),

            const SizedBox(height: 30),

            // Edit button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _editAssignment,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: Colors.white,
                ),
                label: const Text(
                  'Edit Assignment',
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

            const SizedBox(height: 12),

            // Delete button
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _deleteAssignment,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                ),
                label: const Text(
                  'Delete Assignment',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(
                    color: Colors.redAccent,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  // Priority and status information tag
  Widget _buildInfoTag(
      String label,
      String value,
      Color color,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 8),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // Detail information card
  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EDFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF7667D8),
              size: 22,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF292642),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
