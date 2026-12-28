
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';
import '../widgets/bottom_nav_bar.dart';

class SubjectFormScreen extends StatefulWidget {
  final Map<String, dynamic>? subject;

  const SubjectFormScreen({
    super.key,
    this.subject,
  });

  @override
  State<SubjectFormScreen> createState() => _SubjectFormScreenState();
}

class _SubjectFormScreenState extends State<SubjectFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _creditController = TextEditingController();
  final _lecturerController = TextEditingController();

  int _currentIndex = 1;

  bool get isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();

    // Fill the form with existing subject information
    if (isEditing) {
      _codeController.text = widget.subject!['code'];
      _nameController.text = widget.subject!['name'];
      _creditController.text =
          widget.subject!['creditHours'].toString();
      _lecturerController.text = widget.subject!['lecturer'];
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _creditController.dispose();
    _lecturerController.dispose();
    super.dispose();
  }

  void _saveSubject() {
    if (_formKey.currentState!.validate()) {
      final updatedSubject = {
        'code': _codeController.text.trim().toUpperCase(),
        'name': _nameController.text.trim(),
        'creditHours': int.parse(_creditController.text.trim()),
        'lecturer': _lecturerController.text.trim(),
      };

      Navigator.pop(context, updatedSubject);
    }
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
                const StudyMateLogo(size: 45),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'StudyMate',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292642),
                      ),
                    ),
                    Text(
                      'Manage your academic subjects',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Back button
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                ),
                label: const Text('Back to Subjects'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF7667D8),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Page title
            Text(
              isEditing ? 'Edit Subject' : 'Add Subject',
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292642),
              ),
            ),

            const SizedBox(height: 6),

            Text(
              isEditing
                  ? 'Update your subject information below.'
                  : 'Enter your subject information below.',
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 25),

            // Form
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel('Subject Code'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _codeController,
                    hint: 'e.g. CSM3114',
                    icon: Icons.tag_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter subject code';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Subject Name'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _nameController,
                    hint: 'Enter subject name',
                    icon: Icons.menu_book_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter subject name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Credit Hours'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _creditController,
                    hint: 'e.g. 3',
                    icon: Icons.access_time_rounded,
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter credit hours';
                      }

                      final hours = int.tryParse(value.trim());

                      if (hours == null || hours <= 0) {
                        return 'Enter a valid positive number';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  _buildLabel('Lecturer'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _lecturerController,
                    hint: 'Enter lecturer name',
                    icon: Icons.person_outline_rounded,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter lecturer name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 30),

                  // Save button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _saveSubject,
                      icon: Icon(
                        isEditing
                            ? Icons.save_rounded
                            : Icons.add_rounded,
                      ),
                      label: Text(
                        isEditing ? 'Update Subject' : 'Save Subject',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF7667D8),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Cancel button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF7667D8),
                        side: const BorderSide(
                          color: Color(0xFF7667D8),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                ],
              ),
            ),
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

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Color(0xFF292642),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          icon,
          color: const Color(0xFF9A8CEB),
          size: 21,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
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
      ),
    );
  }
}
