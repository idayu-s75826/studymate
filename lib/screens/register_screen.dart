import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../widgets/studymate_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _personalFormKey = GlobalKey<FormState>();
  final _academicFormKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _matricController = TextEditingController();
  final _universityController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  int _currentStep = 0;
  String? _selectedFaculty;
  String? _selectedProgramme;

  static const Color primaryColor = Color(0xFF7656D6);
  static const Color backgroundColor = Color(0xFFF8F6FF);
  static const Color darkText = Color(0xFF292342);

  final Map<String, List<String>> facultyProgrammes = {
    'Faculty of Fisheries Sciences and Aquaculture (FSPA)': [
      'Diploma in Fisheries',
      'Bachelor of Applied Science (Fisheries) with Honours',
      'Bachelor of Science in Aquaculture with Honours',
    ],
    'Faculty of Food Sciences and Agrotechnology (FSMA)': [
      'Bachelor of Science Agrotechnology (Crop Science) with Honours',
      'Bachelor of Food Science (Food Technology) with Honours',
      'Bachelor of Food Science (Food Service and Nutrition) with Honours',
      'Bachelor of Agro Processing Technology with Honours',
    ],
    'Faculty of Science and Marine Environment (FSSM)': [
      'Bachelor of Science (Marine Science) with Honours',
      'Bachelor of Science (Marine Biology) with Honours',
      'Bachelor of Science (Geoscience Marine) with Honours',
      'Bachelor of Science (Biological Sciences) with Honours',
      'Bachelor of Science (Chemical Sciences) with Honours',
      'Bachelor of Science (Analytical and Environmental Chemistry) with Honours',
      'Bachelor of Applied Science Nanophysics with Honours',
      'Bachelor of Applied Science (Biodiversity Conservation and Management) with Honours',
    ],
    'Faculty of Computer Science and Mathematics (FSKM)': [
      'Bachelor of Science (Data Analytics) with Honours',
      'Bachelor of Science (Financial Mathematics) with Honours',
      'Bachelor of Science (Applied Mathematics) with Honours',
      'Bachelor of Computer Science (Software Engineering) with Honours',
      'Bachelor of Computer Science with Maritime Informatics with Honours',
      'Bachelor of Computer Science (Mobile Computing) with Honours',
    ],
    'Faculty of Ocean Engineering Technology (FTKK)': [
      'Bachelor of Technology (Environment) with Honours',
      'Bachelor of Applied Science (Electronics and Instrumentation) with Honours',
      'Bachelor of Applied Science (Maritime Technology) with Honours',
      'Bachelor of Mechanical Engineering Technology (Naval Architecture) with Honours',
      'Bachelor of Renewable Energy Technology with Honours',
      'Bachelor of Electrical Technology (Energy and Power) with Honours',
      'Bachelor of Applied Science (Maritime Technology) with Honours (Dual Degree)',
      'Bachelor of Science in Occupational Safety and Health with Environmental Technology with Honours',
    ],
    'Faculty of Maritime Studies (FPM)': [
      'Bachelor of Management (Maritime) with Honours',
      'Bachelor of Management (Maritime Operations) with Honours',
      'Bachelor of Science (Nautical Science and Maritime Transport) with Honours',
    ],
    'Faculty of Business, Economics and Social Development (FPEPS)': [
      'Bachelor of Economics (Natural Resources) with Honours',
      'Bachelor of Counselling with Honours',
      'Bachelor of Finance with Honours',
      'Bachelor of Management (Marketing) with Honours',
      'Bachelor of Management (Policy Studies) with Honours',
      'Bachelor of Management (Tourism) with Honours',
      'Bachelor of Accounting with Honours',
    ],
  };

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _matricController.dispose();
    _universityController.dispose();
    super.dispose();
  }

  void _goToAcademicStep() {
    if (_personalFormKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();
      setState(() => _currentStep = 1);
    }
  }

  void _goToPersonalStep() {
    FocusScope.of(context).unfocus();
    setState(() => _currentStep = 0);
  }

  Future<void> _register() async {
    if (!_academicFormKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      await _authService.registerStudent(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        matricNumber: _matricController.text,
        university: _universityController.text,
        faculty: _selectedFaculty!,
        programme: _selectedProgramme!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration successful! You can now log in.'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'An account already exists with this email address.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Your password is too weak. Use at least 6 characters.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Registration failed. Please try again.';
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save your registration details. Please try again.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  InputDecoration _fieldDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9AAEB0)),
      prefixIcon: Icon(icon, color: primaryColor, size: 20),
      filled: true,
      fillColor: const Color(0xFFFAF9FF),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEAE5F4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _fieldLabel(String label) => Text(
    label,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: darkText,
    ),
  );

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    bool obscure = false,
    Widget? suffix,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 9),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textCapitalization: capitalization,
          obscureText: obscure,
          decoration: _fieldDecoration(hint, icon).copyWith(suffixIcon: suffix),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step ${_currentStep + 1} of 2',
              style: const TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _currentStep == 0
                  ? 'Personal Information'
                  : 'Academic Information',
              style: const TextStyle(color: Color(0xFF77718A), fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _currentStep == 0 ? 0.5 : 1,
            minHeight: 6,
            backgroundColor: const Color(0xFFEAE5F4),
            valueColor: const AlwaysStoppedAnimation(primaryColor),
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInformation() {
    return Form(
      key: _personalFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _field(
            label: 'Full Name',
            controller: _nameController,
            hint: 'Enter your full name',
            icon: Icons.person_outline_rounded,
            capitalization: TextCapitalization.words,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Please enter your full name'
                : null,
          ),
          const SizedBox(height: 17),
          _field(
            label: 'Email Address',
            controller: _emailController,
            hint: 'Enter your email address',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your email address';
              }
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(value.trim())) {
                return 'Please enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 17),
          _field(
            label: 'Password',
            controller: _passwordController,
            hint: 'Create a password',
            icon: Icons.lock_outline_rounded,
            obscure: _obscurePassword,
            suffix: IconButton(
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: const Color(0xFF827B95),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please create a password';
              }
              if (value.length < 6) {
                return 'Password must be at least 6 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: 17),
          _field(
            label: 'Confirm Password',
            controller: _confirmPasswordController,
            hint: 'Re-enter your password',
            icon: Icons.lock_outline_rounded,
            obscure: _obscureConfirmPassword,
            suffix: IconButton(
              onPressed: () => setState(
                () => _obscureConfirmPassword = !_obscureConfirmPassword,
              ),
              icon: Icon(
                _obscureConfirmPassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: const Color(0xFF827B95),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please confirm your password';
              }
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),
          const SizedBox(height: 23),
          _primaryButton(
            text: 'Next',
            onPressed: _goToAcademicStep,
            icon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: 18),
          _loginLink(),
        ],
      ),
    );
  }

  Widget _buildAcademicInformation() {
    final programmes = _selectedFaculty == null
        ? <String>[]
        : facultyProgrammes[_selectedFaculty]!;

    return Form(
      key: _academicFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _field(
            label: 'University',
            controller: _universityController,
            hint: 'Enter your university name',
            icon: Icons.account_balance_outlined,
            capitalization: TextCapitalization.words,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Please enter your university name'
                : null,
          ),
          const SizedBox(height: 17),
          _field(
            label: 'Matric Number',
            controller: _matricController,
            hint: 'Enter your matric number',
            icon: Icons.badge_outlined,
            capitalization: TextCapitalization.characters,
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Please enter your matric number'
                : null,
          ),
          const SizedBox(height: 17),
          _fieldLabel('Faculty'),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            value: _selectedFaculty,
            isExpanded: true,
            decoration: _fieldDecoration(
              'Select your faculty',
              Icons.school_outlined,
            ),
            items: facultyProgrammes.keys.map((faculty) {
              return DropdownMenuItem(
                value: faculty,
                child: Text(
                  faculty,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedFaculty = value;
                _selectedProgramme = null;
              });
            },
            validator: (value) =>
                value == null ? 'Please select your faculty' : null,
          ),
          const SizedBox(height: 17),
          _fieldLabel('Programme'),
          const SizedBox(height: 9),
          DropdownButtonFormField<String>(
            value: _selectedProgramme,
            isExpanded: true,
            decoration: _fieldDecoration(
              _selectedFaculty == null
                  ? 'Select a faculty first'
                  : 'Select your programme',
              Icons.menu_book_outlined,
            ),
            items: programmes.map((programme) {
              return DropdownMenuItem(
                value: programme,
                child: Text(
                  programme,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }).toList(),
            onChanged: _selectedFaculty == null
                ? null
                : (value) => setState(() => _selectedProgramme = value),
            validator: (value) =>
                value == null ? 'Please select your programme' : null,
          ),
          const SizedBox(height: 23),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: _goToPersonalStep,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_back_rounded, size: 18),
                        SizedBox(width: 5),
                        Text(
                          'Back',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )
                        : const Text(
                            'Complete Registration',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
        ],
      ),
    );
  }

  Widget _primaryButton({
    required String text,
    required VoidCallback onPressed,
    required IconData icon,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: primaryColor.withOpacity(0.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _loginLink() {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          const Text(
            'Already have an account? ',
            style: TextStyle(color: Color(0xFF77718A), fontSize: 12),
          ),
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Text(
              'Login',
              style: TextStyle(
                color: primaryColor,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const StudyMateLogo(size: 64),
                    const SizedBox(height: 10),
                    const Text(
                      'StudyMate',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        color: darkText,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(21, 22, 21, 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: const Color(0xFFE7E1F2)),
                  boxShadow: [
                    BoxShadow(
                      color: darkText.withOpacity(0.07),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 48,
                            height: 5,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEEE9FF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _currentStep == 0
                                ? 'Create Account'
                                : 'Academic Details',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                              color: darkText,
                              letterSpacing: -0.5,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            _currentStep == 0
                                ? 'Start organising your academic journey today.'
                                : 'Tell us more about your academic background.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.45,
                              color: Color(0xFF77718A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    _buildProgressIndicator(),
                    const SizedBox(height: 23),
                    if (_currentStep == 0)
                      _buildPersonalInformation()
                    else
                      _buildAcademicInformation(),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text(
                  'Securely create your learning space.',
                  style: TextStyle(color: Color(0xFF8A849B), fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
