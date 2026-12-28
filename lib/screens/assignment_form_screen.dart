
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';

class AssignmentFormScreen extends StatefulWidget {
  final Map<String, dynamic>? assignment;

  const AssignmentFormScreen({
    super.key,
    this.assignment,
  });

  @override
  State<AssignmentFormScreen> createState() =>
      _AssignmentFormScreenState();
}

class _AssignmentFormScreenState
    extends State<AssignmentFormScreen> {

  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> subjects = [
    'CSM3114',
    'CSM3103',
    'CSF3253',
    'CSM3226',
  ];

  String? selectedSubject;
  String selectedPriority = 'Medium';
  String selectedStatus = 'Pending';
  DateTime? selectedDueDate;

  bool get isEditing => widget.assignment != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final assignment = widget.assignment!;

      _titleController.text = assignment['title'] ?? '';
      _descriptionController.text =
          assignment['description'] ?? '';

      selectedSubject = assignment['subject'];
      selectedPriority = assignment['priority'] ?? 'Medium';
      selectedStatus = assignment['status'] ?? 'Pending';

      selectedDueDate = assignment['dueDate'] is DateTime
          ? assignment['dueDate']
          : null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7667D8),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedDueDate = pickedDate;
      });
    }
  }

  void _saveAssignment() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a due date.'),
        ),
      );
      return;
    }

    final assignment = {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'subject': selectedSubject,
      'dueDate': selectedDueDate,
      'priority': selectedPriority,
      'status': selectedStatus,
    };

    Navigator.pop(context, assignment);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          isEditing ? 'Edit Assignment' : 'Add Assignment',
          style: const TextStyle(
            color: Color(0xFF292642),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 12,
            ),
            children: [
              const Center(
                child: StudyMateLogo(size: 65),
              ),

              const SizedBox(height: 16),

              Center(
                child: Text(
                  isEditing
                      ? 'Update your assignment details.'
                      : 'Add a new task to stay organised.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              _buildLabel('Assignment Title'),

              TextFormField(
                controller: _titleController,
                decoration: _inputDecoration(
                  'Enter assignment title',
                  Icons.assignment_outlined,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an assignment title.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Description'),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: _inputDecoration(
                  'Enter assignment description',
                  Icons.description_outlined,
                ).copyWith(
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              _buildLabel('Subject'),

              DropdownButtonFormField<String>(
                value: selectedSubject,
                decoration: _inputDecoration(
                  'Select subject',
                  Icons.menu_book_outlined,
                ),
                items: subjects.map((subject) {
                  return DropdownMenuItem(
                    value: subject,
                    child: Text(subject),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedSubject = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a subject.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Due Date'),

              InkWell(
                onTap: _pickDueDate,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 17,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFE5E1F5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        color: Color(0xFF7667D8),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selectedDueDate == null
                              ? 'Choose due date'
                              : _formatDate(selectedDueDate!),
                          style: TextStyle(
                            color: selectedDueDate == null
                                ? Colors.grey
                                : const Color(0xFF292642),
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down_rounded,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _buildLabel('Priority'),

              DropdownButtonFormField<String>(
                value: selectedPriority,
                decoration: _inputDecoration(
                  'Select priority',
                  Icons.flag_outlined,
                ),
                items: ['Low', 'Medium', 'High'].map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedPriority = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 20),

              _buildLabel('Status'),

              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: _inputDecoration(
                  'Select status',
                  Icons.check_circle_outline_rounded,
                ),
                items: [
                  'Pending',
                  'In Progress',
                  'Completed',
                ].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedStatus = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveAssignment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7667D8),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    isEditing
                        ? 'Update Assignment'
                        : 'Save Assignment',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF292642),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: const Color(0xFF9A8CEB),
        size: 20,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFE5E1F5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFFE5E1F5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Color(0xFF7667D8),
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
    );
  }
}
