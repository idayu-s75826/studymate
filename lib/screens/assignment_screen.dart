import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';
import 'dashboard_screen.dart';
import 'subject_screen.dart';
import 'profile_screen.dart';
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
  final List<Map<String, dynamic>> assignments = [];
  bool _isLoading = true;

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  List<Map<String, dynamic>> get filteredAssignments {
    if (selectedFilter == 'All') return assignments;
    return assignments.where((a) => a['status'] == selectedFilter).toList();
  }

  Future<void> _loadAssignments() async {
    final user = _auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('Assignments')
          .where('userId', isEqualTo: user.uid)
          .get();

      final loaded = snapshot.docs.map((doc) {
        final data = doc.data();
        final rawDate = data['dueDate'];
        final dueDate = rawDate is Timestamp
            ? rawDate.toDate()
            : rawDate is DateTime
            ? rawDate
            : DateTime.now();

        return <String, dynamic>{
          ...data,
          'id': doc.id,
          'dueDate': dueDate,
          'subject': data['subject'] ?? data['subjectCode'] ?? '',
          'title': data['title'] ?? '',
          'description': data['description'] ?? '',
          'priority': data['priority'] ?? 'Medium',
          'status': data['status'] ?? 'Pending',
        };
      }).toList();

      if (!mounted) return;
      setState(() {
        assignments
          ..clear()
          ..addAll(loaded);
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Unable to load assignments. Please try again.');
    }
  }

  Future<void> _addAssignment() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const AssignmentFormScreen()),
    );
    if (result == null) return;

    final user = _auth.currentUser;
    if (user == null) {
      _showMessage('Please log in again to save your assignment.');
      return;
    }

    try {
      final doc = await _firestore.collection('Assignments').add({
        'userId': user.uid,
        'title': result['title'],
        'description': result['description'],
        'subject': result['subject'],
        'subjectCode': result['subject'],
        'dueDate': Timestamp.fromDate(result['dueDate'] as DateTime),
        'priority': result['priority'],
        'status': result['status'],
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      setState(() => assignments.add({...result, 'id': doc.id}));
      _showMessage('Assignment added and saved successfully.');
    } catch (_) {
      _showMessage('Unable to save assignment. Please try again.');
    }
  }

  Future<void> _editAssignment(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => AssignmentFormScreen(assignment: assignments[index]),
      ),
    );
    if (result == null) return;

    final id = assignments[index]['id'];
    if (id == null) {
      _showMessage('This assignment cannot be updated. Please reload.');
      return;
    }

    try {
      await _saveAssignment(id, result);
      if (!mounted) return;
      setState(() => assignments[index] = {...result, 'id': id});
      _showMessage('Assignment updated and saved successfully.');
    } catch (_) {
      _showMessage('Unable to update assignment. Please try again.');
    }
  }

  Future<void> _viewAssignment(int index) async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AssignmentDetailsScreen(assignment: assignments[index]),
      ),
    );
    if (!mounted || result == null) return;

    final id = assignments[index]['id'];
    if (id == null) {
      _showMessage('This assignment cannot be changed. Please reload.');
      return;
    }

    try {
      if (result['_deleted'] == true) {
        await _firestore.collection('Assignments').doc(id).delete();
        if (!mounted) return;
        setState(() => assignments.removeAt(index));
        _showMessage('Assignment deleted successfully.');
      } else {
        await _saveAssignment(id, result);
        if (!mounted) return;
        setState(() => assignments[index] = {...result, 'id': id});
        _showMessage('Assignment updated and saved successfully.');
      }
    } catch (_) {
      _showMessage('Unable to save the assignment changes. Please try again.');
    }
  }

  Future<void> _saveAssignment(
      String id,
      Map<String, dynamic> data,
      ) async {
    await _firestore.collection('Assignments').doc(id).update({
      'title': data['title'],
      'description': data['description'],
      'subject': data['subject'],
      'subjectCode': data['subject'],
      'dueDate': Timestamp.fromDate(data['dueDate'] as DateTime),
      'priority': data['priority'],
      'status': data['status'],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _deleteAssignment(int index) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Delete Assignment?'),
        content: Text(
          'Are you sure you want to delete ${assignments[index]['title']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    final id = assignments[index]['id'];
    if (id == null) {
      _showMessage('This assignment cannot be deleted. Please reload.');
      return;
    }

    try {
      await _firestore.collection('Assignments').doc(id).delete();
      if (!mounted) return;
      setState(() => assignments.removeAt(index));
      _showMessage('Assignment deleted successfully.');
    } catch (_) {
      _showMessage('Unable to delete assignment. Please try again.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')} ${_monthName(date.month)} ${date.year}';

  String _monthName(int month) => const [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ][month - 1];

  Color _priorityColor(String value) => switch (value) {
    'High' => Colors.redAccent,
    'Medium' => Colors.orange,
    _ => Colors.green,
  };

  Color _statusColor(String value) => switch (value) {
    'Completed' => Colors.green,
    'In Progress' => const Color(0xFFA56BCB),
    _ => Colors.orange,
  };

  @override
  Widget build(BuildContext context) {
    final pending = assignments.where((a) => a['status'] == 'Pending').length;
    final inProgress =
        assignments.where((a) => a['status'] == 'In Progress').length;
    final completed =
        assignments.where((a) => a['status'] == 'Completed').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
        child: ListView(
          padding:
          const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          children: [
            // StudyMate header — kept consistent with SubjectScreen.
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
            Container(height: 1, color: const Color(0xFFE6E0F1)),
            const SizedBox(height: 16),

            // Page title uses the same layout as SubjectScreen.
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEE5FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.assignment_rounded,
                    color: Color(0xFF7542C5),
                    size: 38,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 5,
                        height: 67,
                        margin: const EdgeInsets.only(right: 11, top: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7656D6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Assignments',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF292342),
                                letterSpacing: -0.7,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Keep track of all your assignments.',
                              style: TextStyle(
                                fontSize: 12,
                                height: 1.3,
                                color: Color(0xFF716B86),
                              ),
                            ),
                            SizedBox(height: 9),
                            SizedBox(
                              width: 48,
                              height: 4,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xFF9658D5),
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
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Compact lavender-purple overview, matching SubjectScreen.
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF0E8FF), Color(0xFFE6DAFA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFDCCCF7)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCD0F1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.assignment_turned_in_rounded,
                          color: Color(0xFF7656D6),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${assignments.length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF292342),
                            ),
                          ),
                          const Text(
                            'Total Assignments',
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
                        Icons.checklist_rounded,
                        color: Color(0xFF9A91AD),
                        size: 23,
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 9),
                    child: Divider(height: 1, color: Color(0xFFD8CBEA)),
                  ),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Assignment Overview',
                      style: TextStyle(
                        color: Color(0xFF292342),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      _summaryItem('Pending', pending,
                          Icons.description_outlined),
                      _summaryItem('In Progress', inProgress,
                          Icons.autorenew_rounded),
                      _summaryItem('Completed', completed,
                          Icons.check_circle_outline_rounded),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Your Tasks',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292342),
              ),
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Pending', 'In Progress', 'Completed']
                    .map((filter) {
                  final selected = selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => selectedFilter = filter),
                      selectedColor: const Color(0xFF7656D6),
                      backgroundColor: Colors.white,
                      elevation: 0,
                      pressElevation: 0,
                      labelStyle: TextStyle(
                        color: selected
                            ? Colors.white
                            : const Color(0xFF716B86),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide(
                        color: selected
                            ? const Color(0xFF7656D6)
                            : const Color(0xFFE8E2F2),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            if (filteredAssignments.isEmpty)
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFECE7F5)),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.assignment_outlined,
                        size: 42, color: Color(0xFFA18AF2)),
                    SizedBox(height: 10),
                    Text(
                      'No assignments found',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292342),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'There are no assignments in this category.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...filteredAssignments.map((assignment) {
                final index = assignments.indexOf(assignment);
                final dueDate = assignment['dueDate'] as DateTime;

                return Container(
                  margin: const EdgeInsets.only(bottom: 11),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFECE7F5)),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF292342).withOpacity(0.035),
                        blurRadius: 7,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => _viewAssignment(index),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding:
                        const EdgeInsets.fromLTRB(14, 11, 9, 11),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          assignment['title'] ?? '',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: Color(0xFF292342),
                                            fontSize: 14,
                                            height: 1.2,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      _actionButton(
                                        Icons.edit_rounded,
                                        const Color(0xFF8550C9),
                                        'Edit assignment',
                                            () => _editAssignment(index),
                                      ),
                                      _actionButton(
                                        Icons.delete_rounded,
                                        Colors.redAccent,
                                        'Delete assignment',
                                            () => _deleteAssignment(index),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 5,
                                    children: [
                                      _tag(
                                        assignment['priority'] ?? 'Medium',
                                        _priorityColor(
                                            assignment['priority'] ??
                                                'Medium'),
                                      ),
                                      _tag(
                                        assignment['status'] ?? 'Pending',
                                        _statusColor(
                                            assignment['status'] ??
                                                'Pending'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 9),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.calendar_month_rounded,
                                        size: 15,
                                        color: Color(0xFF827B96),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Due: ${_formatDate(dueDate)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF827B96),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 5),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 24,
                              color: Color(0xFF77718D),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

            const SizedBox(height: 8),
            Center(
              child: SizedBox(
                width: 250,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _addAssignment,
                  icon: const Icon(Icons.add_rounded,
                      color: Colors.white, size: 19),
                  label: const Text(
                    'Add New Assignment',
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
                    shadowColor:
                    const Color(0xFF7656D6).withOpacity(0.12),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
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
          if (index == _currentIndex || index == 2) return;

          final Widget destination;
          switch (index) {
            case 0:
              destination = const DashboardScreen();
              break;
            case 1:
              destination = const SubjectScreen();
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
        },
      ),
    );
  }

  Widget _summaryItem(String label, int count, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF7656D6), size: 18),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF292342),
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF716B86),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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

  Widget _actionButton(
      IconData icon,
      Color color,
      String tooltip,
      VoidCallback onPressed,
      ) {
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
}
