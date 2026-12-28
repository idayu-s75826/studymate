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

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  final AuthService _authService = AuthService();

  int _currentStep = 0;

  String? _selectedFaculty;
  String? _selectedProgramme;

  static const Color primaryColor = Color(0xFF7667D8);
  static const Color backgroundColor = Color(0xFFF8F7FF);
  static const Color darkText = Color(0xFF292642);

  // UMT faculties and their undergraduate programmes.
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

  // Move to academic information after validating personal details.
  void _goToAcademicStep() {
    if (_personalFormKey.currentState!.validate()) {
      FocusScope.of(context).unfocus();

      setState(() {
        _currentStep = 1;
      });
    }
  }

  // Return to personal information without clearing entered details.
  void _goToPersonalStep() {
    FocusScope.of(context).unfocus();

    setState(() {
      _currentStep = 0;
    });
  }

  // Validate academic information and create the Firebase account.
  Future<void> _register() async {
    if (!_academicFormKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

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

      // Return to the previous screen after successful registration.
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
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
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  InputDecoration _inputDecoration({
    required String hintText,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixIcon: Icon(
        icon,
        color: primaryColor,
      ),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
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
          color: primaryColor,
          width: 1.5,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(
          color: Colors.redAccent,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkText,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: darkText,
      ),
    );
  }

  // Progress indicator for the two registration steps.
  Widget _buildProgressIndicator() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Step ${_currentStep + 1} of 2',
              style: const TextStyle(
                color: primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              _currentStep == 0
                  ? 'Personal Information'
                  : 'Academic Information',
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: _currentStep == 0 ? 0.5 : 1.0,
            minHeight: 7,
            backgroundColor: const Color(0xFFE5E1F5),
            valueColor: const AlwaysStoppedAnimation<Color>(
              primaryColor,
            ),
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
          _buildSectionTitle(
            'Personal Information',
            'Enter your account details.',
          ),

          // Full Name
          _buildFieldLabel('Full Name'),
          const SizedBox(height: 10),

          TextFormField(
            controller: _nameController,
            keyboardType: TextInputType.name,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              hintText: 'Enter your full name',
              icon: Icons.person_outline_rounded,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your full name';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          // Email
          _buildFieldLabel('Email Address'),
          const SizedBox(height: 10),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration(
              hintText: 'Enter your email address',
              icon: Icons.email_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your email address';
              }

              if (!RegExp(
                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
              ).hasMatch(value.trim())) {
                return 'Please enter a valid email address';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // Password
          _buildFieldLabel('Password'),
          const SizedBox(height: 10),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _inputDecoration(
              hintText: 'Create a password',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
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

          const SizedBox(height: 20),

          // Confirm Password
          _buildFieldLabel('Confirm Password'),
          const SizedBox(height: 10),

          TextFormField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirmPassword,
            decoration: _inputDecoration(
              hintText: 'Re-enter your password',
              icon: Icons.lock_outline_rounded,
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscureConfirmPassword =
                    !_obscureConfirmPassword;
                  });
                },
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.grey,
                ),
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

          const SizedBox(height: 30),

          // Next Button
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _goToAcademicStep,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ),
            ),
          ),

          const SizedBox(height: 25),

          // Login Link
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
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
          _buildSectionTitle(
            'Academic Information',
            'Enter your university and student details.',
          ),

          // University
          _buildFieldLabel('University'),
          const SizedBox(height: 10),

          TextFormField(
            controller: _universityController,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              hintText: 'Enter your university name',
              icon: Icons.account_balance_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your university name';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          // Matric Number
          _buildFieldLabel('Matric Number'),
          const SizedBox(height: 10),

          TextFormField(
            controller: _matricController,
            textCapitalization: TextCapitalization.characters,
            decoration: _inputDecoration(
              hintText: 'Enter your matric number',
              icon: Icons.badge_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your matric number';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          // Faculty
          _buildFieldLabel('Faculty'),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: _selectedFaculty,
            isExpanded: true,
            decoration: _inputDecoration(
              hintText: 'Select your faculty',
              icon: Icons.school_outlined,
            ),
            items: facultyProgrammes.keys.map((faculty) {
              return DropdownMenuItem<String>(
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
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select your faculty';
              }
              return null;
            },
          ),

          const SizedBox(height: 20),

          // Programme
          _buildFieldLabel('Programme'),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: _selectedProgramme,
            isExpanded: true,
            decoration: _inputDecoration(
              hintText: _selectedFaculty == null
                  ? 'Select a faculty first'
                  : 'Select your programme',
              icon: Icons.menu_book_outlined,
            ),
            items: programmes.map((programme) {
              return DropdownMenuItem<String>(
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
                : (value) {
              setState(() {
                _selectedProgramme = value;
              });
            },
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please select your programme';
              }
              return null;
            },
          ),

          const SizedBox(height: 30),

          // Back and Complete Registration Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 54,
                  child: OutlinedButton(
                    onPressed: _goToPersonalStep,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(
                        color: primaryColor,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.arrow_back_rounded, size: 18),
                        SizedBox(width: 5),
                        Text(
                          'Back',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor:
                        AlwaysStoppedAnimation<Color>(Colors.white),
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

          const SizedBox(height: 20),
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
          keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(
            horizontal: 28,
            vertical: 25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // StudyMate Logo
              Center(
                child: Column(
                  children: [
                    const StudyMateLogo(size: 75),
                    const SizedBox(height: 12),
                    const Text(
                      'StudyMate',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // Heading
              Center(
                child: Column(
                  children: [
                    Text(
                      _currentStep == 0
                          ? 'Create Account'
                          : 'Academic Details',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currentStep == 0
                          ? 'Start organising your academic journey today.'
                          : 'Tell us more about your academic background.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.5,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Progress Indicator
              _buildProgressIndicator(),

              const SizedBox(height: 30),

              // Display the selected registration step.
              if (_currentStep == 0)
                _buildPersonalInformation()
              else
                _buildAcademicInformation(),
            ],
          ),
        ),
      ),
    );
  }
}

