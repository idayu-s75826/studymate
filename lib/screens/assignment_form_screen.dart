import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';

class AssignmentFormScreen extends StatefulWidget {
  final Map<String, dynamic>? assignment;
  const AssignmentFormScreen({super.key, this.assignment});

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _manualSubjectController = TextEditingController();

  static const String _manualOption = '__manual_subject__';
  List<Map<String, String>> _registeredSubjects = [];
  String? _selectedSubjectOption;
  String selectedPriority = 'Medium';
  String selectedStatus = 'Pending';
  DateTime? selectedDueDate;
  bool _isLoadingSubjects = true;
  bool _loadSubjectsFailed = false;

  bool get isEditing => widget.assignment != null;
  bool get _isManualSubject => _registeredSubjects.isEmpty || _selectedSubjectOption == _manualOption;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final assignment = widget.assignment!;
      _titleController.text = assignment['title'] ?? '';
      _descriptionController.text = assignment['description'] ?? '';
      _manualSubjectController.text = assignment['subject'] ?? '';
      selectedPriority = assignment['priority'] ?? 'Medium';
      selectedStatus = assignment['status'] ?? 'Pending';

      final dueDate = assignment['dueDate'];
      if (dueDate is DateTime) {
        selectedDueDate = dueDate;
      } else if (dueDate is Timestamp) {
        selectedDueDate = dueDate.toDate();
      }
    }
    _loadRegisteredSubjects();
  }

  Future<void> _loadRegisteredSubjects() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() {
        _isLoadingSubjects = false;
        _loadSubjectsFailed = true;
        _selectedSubjectOption = _manualOption;
      });
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Subjects')
          .where('userId', isEqualTo: user.uid)
          .get();

      final subjects = snapshot.docs.map((doc) {
        final data = doc.data();
        final code = (data['subjectCode'] ?? '').toString().trim();
        final name = (data['subjectName'] ?? '').toString().trim();
        final display = code.isNotEmpty ? code : name;
        return {
          'value': display,
          'label': name.isNotEmpty && code.isNotEmpty ? '$code - $name' : display,
        };
      }).where((s) => s['value']!.isNotEmpty).toList();

      if (!mounted) return;
      final existingSubject = (widget.assignment?['subject'] ?? '').toString().trim();

      setState(() {
        _registeredSubjects = subjects;
        _isLoadingSubjects = false;
        final matching = subjects.any((s) => s['value'] == existingSubject);

        if (existingSubject.isNotEmpty && matching) {
          _selectedSubjectOption = existingSubject;
        } else if (existingSubject.isNotEmpty || subjects.isEmpty) {
          _selectedSubjectOption = _manualOption;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingSubjects = false;
        _loadSubjectsFailed = true;
        _selectedSubjectOption = _manualOption;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _manualSubjectController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF7656D6)),
        ),
        child: child!,
      ),
    );

    if (pickedDate != null) setState(() => selectedDueDate = pickedDate);
  }

  void _saveAssignment() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date.')),
      );
      return;
    }

    final subject = _isManualSubject
        ? _manualSubjectController.text.trim()
        : (_selectedSubjectOption ?? '').trim();

    Navigator.pop(context, {
      'title': _titleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'subject': subject,
      'dueDate': selectedDueDate,
      'priority': selectedPriority,
      'status': selectedStatus,
    });
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6FF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          children: [
            Row(
              children: [
                const StudyMateLogo(size: 38),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('StudyMate', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF292342))),
                    Text('Manage your academic assignments', style: TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, size: 17),
                label: const Text('Back to Assignments', style: TextStyle(fontSize: 12)),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF7656D6),
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isEditing ? 'Edit Assignment' : 'Add Assignment',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF292342)),
            ),
            const SizedBox(height: 4),
            Text(
              isEditing ? 'Update your assignment details.' : 'Add a new task to stay organised.',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFECE7F7)),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF292342).withOpacity(0.035), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Assignment Information', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF292342))),
                    const SizedBox(height: 14),

                    _buildLabel('Assignment Title'),
                    _buildTextField(
                      controller: _titleController,
                      hint: 'Enter assignment title',
                      icon: Icons.assignment_outlined,
                      validator: (value) => value == null || value.trim().isEmpty
                          ? 'Please enter an assignment title.'
                          : null,
                    ),
                    const SizedBox(height: 12),

                    _buildLabel('Description'),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 2,
                      minLines: 2,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF292342)),
                      decoration: _inputDecoration('Enter assignment description', Icons.description_outlined).copyWith(alignLabelWithHint: true),
                    ),
                    const SizedBox(height: 12),

                    _buildLabel('Subject'),
                    if (_isLoadingSubjects)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator(color: Color(0xFF7656D6))),
                      )
                    else ...[
                      if (_registeredSubjects.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: _selectedSubjectOption,
                          isExpanded: true,
                          decoration: _inputDecoration('Select a registered subject', Icons.menu_book_outlined),
                          items: [
                            ..._registeredSubjects.map((subject) => DropdownMenuItem<String>(
                              value: subject['value'],
                              child: Text(subject['label']!, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                            )),
                            const DropdownMenuItem<String>(
                              value: _manualOption,
                              child: Text('Other / Enter manually', style: TextStyle(fontSize: 13)),
                            ),
                          ],
                          onChanged: (value) => setState(() {
                            _selectedSubjectOption = value;
                            if (value != null && value != _manualOption) _manualSubjectController.clear();
                          }),
                          validator: (value) {
                            if (value == null) return 'Please select or enter a subject.';
                            if (value == _manualOption && _manualSubjectController.text.trim().isEmpty) {
                              return 'Please enter the subject name.';
                            }
                            return null;
                          },
                        ),
                      if (_registeredSubjects.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text('No registered subjects. Enter a subject manually.', style: TextStyle(color: Colors.grey.shade700, fontSize: 11)),
                        ),
                      if (_registeredSubjects.isEmpty || _isManualSubject) ...[
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _manualSubjectController,
                          hint: 'Enter subject name or code',
                          icon: Icons.edit_note_rounded,
                          validator: (value) => (_registeredSubjects.isEmpty || _isManualSubject) &&
                              (value == null || value.trim().isEmpty)
                              ? 'Please enter the subject name or code.'
                              : null,
                        ),
                      ],
                      if (_loadSubjectsFailed)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            'Registered subjects could not be loaded. You can still enter a subject manually.',
                            style: TextStyle(color: Colors.orange.shade800, fontSize: 11),
                          ),
                        ),
                    ],
                    const SizedBox(height: 12),

                    _buildLabel('Due Date'),
                    InkWell(
                      onTap: _pickDueDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCFBFF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE3DDF5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, color: Color(0xFFA18AF2), size: 19),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selectedDueDate == null ? 'Choose due date' : _formatDate(selectedDueDate!),
                                style: TextStyle(
                                  color: selectedDueDate == null ? Colors.grey : const Color(0xFF292342),
                                  fontSize: 13,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down_rounded, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildLabel('Priority'),
                    DropdownButtonFormField<String>(
                      value: selectedPriority,
                      isExpanded: true,
                      decoration: _inputDecoration('Select priority', Icons.flag_outlined),
                      items: ['Low', 'Medium', 'High'].map((priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(priority, style: const TextStyle(fontSize: 13)),
                      )).toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => selectedPriority = value);
                      },
                    ),
                    const SizedBox(height: 12),

                    _buildLabel('Status'),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      isExpanded: true,
                      decoration: _inputDecoration('Select status', Icons.check_circle_outline_rounded),
                      items: ['Pending', 'In Progress', 'Completed'].map((status) => DropdownMenuItem(
                        value: status,
                        child: Text(status, style: const TextStyle(fontSize: 13)),
                      )).toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => selectedStatus = value);
                      },
                    ),
                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton.icon(
                        onPressed: _saveAssignment,
                        icon: Icon(isEditing ? Icons.save_rounded : Icons.add_rounded, size: 19),
                        label: Text(
                          isEditing ? 'Update Assignment' : 'Save Assignment',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7656D6),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      width: double.infinity,
                      height: 43,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7656D6),
                          side: const BorderSide(color: Color(0xFF7656D6)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        child: const Text('Cancel', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF292342))),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
  }) => TextFormField(
    controller: controller,
    validator: validator,
    style: const TextStyle(fontSize: 13, color: Color(0xFF292342)),
    decoration: _inputDecoration(hint, icon).copyWith(errorStyle: const TextStyle(fontSize: 10)),
  );

  InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(fontSize: 12, color: Color(0xFFAAA5B7)),
    prefixIcon: Icon(icon, color: const Color(0xFFA18AF2), size: 19),
    prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 42),
    filled: true,
    fillColor: const Color(0xFFFCFBFF),
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE3DDF5))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE3DDF5))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF7656D6), width: 1.5)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.redAccent)),
  );
}