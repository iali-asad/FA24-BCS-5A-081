import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../models/student_model.dart';
import '../providers/student_providers.dart';

class EditStudentScreen extends ConsumerStatefulWidget {
  final StudentModel student;

  const EditStudentScreen({super.key, required this.student});

  @override
  ConsumerState<EditStudentScreen> createState() => _EditStudentScreenState();
}

class _EditStudentScreenState extends ConsumerState<EditStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _rollController;
  late TextEditingController _regController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  late String _selectedGender;
  late String _selectedDepartment;
  late String _selectedSemester;
  late String _selectedSession;

  late DateTime _dob;
  late DateTime _admissionDate;

  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final s = widget.student;

    _nameController = TextEditingController(text: s.fullName);
    _rollController = TextEditingController(text: s.rollNumber);
    _regController = TextEditingController(text: s.registrationNumber);
    _emailController = TextEditingController(text: s.email);
    _phoneController = TextEditingController(text: s.phone);
    _addressController = TextEditingController(text: s.address);

    _selectedGender = AppConstants.genders.contains(s.gender) ? s.gender : AppConstants.genders[0];
    _selectedDepartment =
        AppConstants.departments.contains(s.department) ? s.department : AppConstants.departments[0];
    _selectedSemester =
        AppConstants.semesters.contains(s.semester) ? s.semester : AppConstants.semesters[0];
    _selectedSession =
        AppConstants.sessions.contains(s.session) ? s.session : AppConstants.sessions[0];

    _dob = DateTime.tryParse(s.dateOfBirth) ?? DateTime(2000, 1, 1);
    _admissionDate = DateTime.tryParse(s.admissionDate) ?? DateTime.now();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _regController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, bool isDob) async {
    final initialDate = isDob ? _dob : _admissionDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1980),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isDob) {
          _dob = picked;
        } else {
          _admissionDate = picked;
        }
      });
    }
  }

  Future<void> _updateStudent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(studentRepositoryProvider);

      final updatedStudent = widget.student.copyWith(
        fullName: _nameController.text.trim(),
        rollNumber: _rollController.text.trim(),
        registrationNumber: _regController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        gender: _selectedGender,
        department: _selectedDepartment,
        semester: _selectedSemester,
        session: _selectedSession,
        address: _addressController.text.trim(),
        dateOfBirth: DateFormat('yyyy-MM-dd').format(_dob),
        admissionDate: DateFormat('yyyy-MM-dd').format(_admissionDate),
      );

      await repository.updateStudent(updatedStudent);

      ref.invalidate(studentListProvider);
      ref.invalidate(dashboardStatsProvider);
      ref.invalidate(studentDetailProvider(widget.student.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white),
                SizedBox(width: 10),
                Text('Student profile updated locally & queued for sync!'),
              ],
            ),
            backgroundColor: AppColors.synced,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Student Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.failed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.failed),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: AppColors.failed),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppColors.failed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              const Text(
                'Personal Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name *',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Full Name is required';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedGender,
                      decoration: const InputDecoration(
                        labelText: 'Gender *',
                        prefixIcon: Icon(Icons.people_outline),
                      ),
                      items: AppConstants.genders.map((g) {
                        return DropdownMenuItem(value: g, child: Text(g));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedGender = val);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedSession,
                      decoration: const InputDecoration(
                        labelText: 'Session / Batch *',
                        prefixIcon: Icon(Icons.date_range_outlined),
                      ),
                      items: AppConstants.sessions.map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedSession = val);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              const Text(
                'Academic & Registration',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _rollController,
                decoration: const InputDecoration(
                  labelText: 'Roll Number *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Roll Number is required';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _regController,
                decoration: const InputDecoration(
                  labelText: 'Registration Number *',
                  prefixIcon: Icon(Icons.app_registration_rounded),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Registration Number is required';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                initialValue: _selectedDepartment,
                decoration: const InputDecoration(
                  labelText: 'Department *',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                items: AppConstants.departments.map((d) {
                  return DropdownMenuItem(value: d, child: Text(d));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDepartment = val);
                },
              ),
              const SizedBox(height: 14),

              DropdownButtonFormField<String>(
                initialValue: _selectedSemester,
                decoration: const InputDecoration(
                  labelText: 'Semester *',
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                items: AppConstants.semesters.map((s) {
                  return DropdownMenuItem(value: s, child: Text(s));
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSemester = val);
                },
              ),
              const SizedBox(height: 20),

              const Text(
                'Contact & Dates',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address *',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: StudentModel.validateEmail,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number *',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: StudentModel.validatePhone,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _addressController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Address *',
                  prefixIcon: Icon(Icons.home_outlined),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Address is required';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date of Birth',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        child: Text(dateFormat.format(_dob)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Admission Date',
                          prefixIcon: Icon(Icons.event_available_outlined),
                        ),
                        child: Text(dateFormat.format(_admissionDate)),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              ElevatedButton.icon(
                onPressed: _isSaving ? null : _updateStudent,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.save_rounded),
                label: Text(_isSaving ? 'Updating Profile...' : 'Update Student Record'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
