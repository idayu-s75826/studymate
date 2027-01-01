
import 'package:flutter/material.dart';
import '../widgets/studymate_logo.dart';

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

  bool get isEditing => widget.subject != null;

  @override
  void initState() {
    super.initState();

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
      backgroundColor: const Color(0xFFF8F6FF),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 12,
          ),
          children: [
            // Compact Header
            Row(
              children: [
                const StudyMateLogo(size: 38),
                const SizedBox(width: 10),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'StudyMate',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292342),
                      ),
                    ),
                    Text(
                      'Manage your academic subjects',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Back Button
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  size: 17,
                ),
                label: const Text(
                  'Back to Subjects',
                  style: TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF7656D6),
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Page Title
            Text(
              isEditing ? 'Edit Subject' : 'Add Subject',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: Color(0xFF292342),
              ),
            ),

            const SizedBox(height: 4),

            Text(
              isEditing
                  ? 'Update your subject information below.'
                  : 'Enter your subject information below.',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 16),

            // Form Container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFECE7F7),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF292342)
                        .withOpacity(0.035),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Subject Information',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF292342),
                      ),
                    ),

                    const SizedBox(height: 14),

                    _buildLabel('Subject Code'),
                    const SizedBox(height: 5),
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

                    const SizedBox(height: 12),

                    _buildLabel('Subject Name'),
                    const SizedBox(height: 5),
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

                    const SizedBox(height: 12),

                    _buildLabel('Credit Hours'),
                    const SizedBox(height: 5),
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

                    const SizedBox(height: 12),

                    _buildLabel('Lecturer'),
                    const SizedBox(height: 5),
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

                    const SizedBox(height: 18),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton.icon(
                        onPressed: _saveSubject,
                        icon: Icon(
                          isEditing
                              ? Icons.save_rounded
                              : Icons.add_rounded,
                          size: 19,
                        ),
                        label: Text(
                          isEditing ? 'Update Subject' : 'Save Subject',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7656D6),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 9),

                    // Cancel Button
                    SizedBox(
                      width: double.infinity,
                      height: 43,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF7656D6),
                          side: const BorderSide(
                            color: Color(0xFF7656D6),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFF292342),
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
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFF292342),
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 12,
          color: Color(0xFFAAA5B7),
        ),
        prefixIcon: Icon(
          icon,
          color: const Color(0xFFA18AF2),
          size: 19,
        ),
        prefixIconConstraints: const BoxConstraints(
          minWidth: 42,
          minHeight: 42,
        ),
        filled: true,
        fillColor: const Color(0xFFFCFBFF),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFE3DDF5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFFE3DDF5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF7656D6),
            width: 1.5,
          ),
        ),
        errorStyle: const TextStyle(fontSize: 10),
      ),
    );
  }
}
