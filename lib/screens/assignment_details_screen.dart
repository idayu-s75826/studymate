import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';
import 'assignment_form_screen.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  @override
  State<AssignmentDetailsScreen> createState() => _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  late Map<String, dynamic> assignment;

  @override
  void initState() {
    super.initState();
    assignment = Map<String, dynamic>.from(widget.assignment);
  }

  Future<void> _editAssignment() async {
    final updatedAssignment = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentFormScreen(assignment: assignment),
      ),
    );

    if (updatedAssignment != null) {
      setState(() => assignment = updatedAssignment);
      Navigator.pop(context, updatedAssignment);
    }
  }

  Future<void> _deleteAssignment() async {
    final confirmDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Delete Assignment?',
          style: TextStyle(color: Color(0xFF292342), fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete "${assignment['title']}"?',
          style: const TextStyle(color: Color(0xFF292342)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (confirmDelete == true && mounted) {
      Navigator.pop(context, {'_deleted': true});
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_monthName(date.month)} ${date.year}';

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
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
        return const Color(0xFF7656D6);
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dueDate = assignment['dueDate'] as DateTime;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F6FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF292342)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Assignment Details',
          style: TextStyle(color: Color(0xFF292342), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          children: [
            const Center(child: StudyMateLogo(size: 58)),
            const SizedBox(height: 16),

            Text(
              assignment['title'] ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF292342)),
            ),
            const SizedBox(height: 10),

            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEE9FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  assignment['subject'] ?? '',
                  style: const TextStyle(color: Color(0xFF7656D6), fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
            const SizedBox(height: 19),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assignment Status',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF292342)),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoTag(
                          'Priority',
                          assignment['priority'] ?? 'Medium',
                          _getPriorityColor(assignment['priority'] ?? 'Medium'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInfoTag(
                          'Status',
                          assignment['status'] ?? 'Pending',
                          _getStatusColor(assignment['status'] ?? 'Pending'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            _buildDetailCard(
              icon: Icons.calendar_month_rounded,
              title: 'Due Date',
              value: _formatDate(dueDate),
            ),
            const SizedBox(height: 11),

            _buildDetailCard(
              icon: Icons.description_outlined,
              title: 'Description',
              value: (assignment['description'] ?? '').isEmpty
                  ? 'No description provided.'
                  : assignment['description'],
            ),
            const SizedBox(height: 22),

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _editAssignment,
                icon: const Icon(Icons.edit_outlined, color: Colors.white),
                label: const Text(
                  'Edit Assignment',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7656D6),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _deleteAssignment,
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                label: const Text(
                  'Delete Assignment',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTag(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: const Color(0xFFEEE9FF),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, color: const Color(0xFF7656D6), size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF292342)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}