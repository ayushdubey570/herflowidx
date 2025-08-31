
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../core/models/user_profile.dart';
import '../../core/services/user_data_service.dart';
import '../../theme/app_theme.dart';
import './widgets/avatar_picker_widget.dart';
import './widgets/health_info_section_widget.dart';
import './widgets/profile_form_field_widget.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({Key? key}) : super(key: key);

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;

  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _cycleLengthController = TextEditingController();
  final _periodDurationController = TextEditingController();
  final _medicationsController = TextEditingController();
  final _healthConditionsController = TextEditingController();

  UserProfile? _originalProfile;
  UserProfile? _currentProfile;
  String? _avatarPath;
  bool _isLoading = true;
  bool _hasChanges = false;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _loadUserProfile();
    _slideController.forward();
    _fadeController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _nicknameController.dispose();
    _emailController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    _cycleLengthController.dispose();
    _periodDurationController.dispose();
    _medicationsController.dispose();
    _healthConditionsController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    final profile = await UserDataService.instance.getUserProfile();
    setState(() {
      _originalProfile = profile;
      _currentProfile = profile;
      _populateControllers(profile);
      _isLoading = false;
    });
  }

  void _populateControllers(UserProfile profile) {
    _nicknameController.text = profile.nickname;
    _emailController.text = profile.email ?? '';
    _ageController.text = profile.age.toString();
    _weightController.text = profile.weight?.toString() ?? '';
    _heightController.text = profile.height?.toString() ?? '';
    _cycleLengthController.text = profile.averageCycleLength.toString();
    _periodDurationController.text = profile.averagePeriodDuration.toString();
    _medicationsController.text = profile.medications.join(', ');
    _healthConditionsController.text = profile.healthConditions.join(', ');
    _avatarPath = profile.avatarUrl;
  }

  void _trackChanges() {
    setState(() {
      _hasChanges = _nicknameController.text != _originalProfile!.nickname ||
          _emailController.text != (_originalProfile!.email ?? '') ||
          _ageController.text != _originalProfile!.age.toString() ||
          _weightController.text !=
              (_originalProfile!.weight?.toString() ?? '') ||
          _heightController.text !=
              (_originalProfile!.height?.toString() ?? '') ||
          _cycleLengthController.text !=
              _originalProfile!.averageCycleLength.toString() ||
          _periodDurationController.text !=
              _originalProfile!.averagePeriodDuration.toString() ||
          _medicationsController.text !=
              _originalProfile!.medications.join(', ') ||
          _healthConditionsController.text !=
              _originalProfile!.healthConditions.join(', ') ||
          _avatarPath != _originalProfile!.avatarUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        appBar: AppBar(
          title: Text(
            'Edit Profile',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
          elevation: 0,
          leading: IconButton(
            onPressed: () async {
              if (await _onWillPop()) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.close, size: 24),
          ),
          actions: [
            if (_hasChanges)
              TextButton(
                onPressed: _saveProfile,
                child: Text(
                  'Save',
                  style: TextStyle(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .scale(begin: const Offset(0.8, 0.8), duration: 300.ms),
          ],
        ),
        body: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              )
            : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar Section
                      Center(
                        child: AvatarPickerWidget(
                          avatarPath: _avatarPath,
                          onImageSelected: (path) {
                            setState(() {
                              _avatarPath = path;
                            });
                            _trackChanges();
                          },
                        ),
                      )
                          .animate(controller: _fadeController)
                          .fadeIn(duration: 600.ms)
                          .scale(
                              begin: const Offset(0.8, 0.8), duration: 600.ms),

                      SizedBox(height: 4.h),

                      // Basic Information
                      _buildSectionHeader('Basic Information'),

                      SizedBox(height: 2.h),

                      ProfileFormFieldWidget(
                        controller: _nicknameController,
                        label: 'Nickname',
                        icon: Icons.person_outline,
                        hint: 'Enter your preferred name',
                        validator: (value) {
                          if (value?.isEmpty ?? true) {
                            return 'Nickname is required';
                          }
                          return null;
                        },
                        onChanged: (_) => _trackChanges(),
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 100.ms),

                      SizedBox(height: 2.h),

                      ProfileFormFieldWidget(
                        controller: _emailController,
                        label: 'Email (Optional)',
                        icon: Icons.email_outlined,
                        hint: 'Enter your email address',
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value?.isNotEmpty == true &&
                              !value!.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                        onChanged: (_) => _trackChanges(),
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 150.ms),

                      SizedBox(height: 2.h),

                      Row(
                        children: [
                          Expanded(
                            child: ProfileFormFieldWidget(
                              controller: _ageController,
                              label: 'Age',
                              icon: Icons.cake_outlined,
                              hint: 'Years',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Required';
                                }
                                final age = int.tryParse(value!);
                                if (age == null || age < 12 || age > 60) {
                                  return 'Enter valid age (12-60)';
                                }
                                return null;
                              },
                              onChanged: (_) => _trackChanges(),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: ProfileFormFieldWidget(
                              controller: _weightController,
                              label: 'Weight (Optional)',
                              icon: Icons.monitor_weight_outlined,
                              hint: 'kg',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value?.isNotEmpty == true) {
                                  final weight = double.tryParse(value!);
                                  if (weight == null ||
                                      weight < 30 ||
                                      weight > 200) {
                                    return 'Invalid weight';
                                  }
                                }
                                return null;
                              },
                              onChanged: (_) => _trackChanges(),
                            ),
                          ),
                        ],
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 200.ms),

                      SizedBox(height: 2.h),

                      ProfileFormFieldWidget(
                        controller: _heightController,
                        label: 'Height (Optional)',
                        icon: Icons.height,
                        hint: 'cm',
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value?.isNotEmpty == true) {
                            final height = double.tryParse(value!);
                            if (height == null ||
                                height < 120 ||
                                height > 220) {
                              return 'Enter valid height (120-220 cm)';
                            }
                          }
                          return null;
                        },
                        onChanged: (_) => _trackChanges(),
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 250.ms),

                      SizedBox(height: 4.h),

                      // Cycle Information
                      _buildSectionHeader('Cycle Information'),

                      SizedBox(height: 2.h),

                      Row(
                        children: [
                          Expanded(
                            child: ProfileFormFieldWidget(
                              controller: _cycleLengthController,
                              label: 'Average Cycle Length',
                              icon: Icons.favorite_outline,
                              hint: 'days',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Required';
                                }
                                final length = int.tryParse(value!);
                                if (length == null ||
                                    length < 21 ||
                                    length > 35) {
                                  return 'Enter 21-35 days';
                                }
                                return null;
                              },
                              onChanged: (_) => _trackChanges(),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: ProfileFormFieldWidget(
                              controller: _periodDurationController,
                              label: 'Period Duration',
                              icon: Icons.water_drop_outlined,
                              hint: 'days',
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value?.isEmpty ?? true) {
                                  return 'Required';
                                }
                                final duration = int.tryParse(value!);
                                if (duration == null ||
                                    duration < 2 ||
                                    duration > 8) {
                                  return 'Enter 2-8 days';
                                }
                                return null;
                              },
                              onChanged: (_) => _trackChanges(),
                            ),
                          ),
                        ],
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 300.ms),

                      SizedBox(height: 4.h),

                      // Health Information
                      HealthInfoSectionWidget(
                        medicationsController: _medicationsController,
                        healthConditionsController: _healthConditionsController,
                        onChanged: _trackChanges,
                      ).animate(controller: _slideController).slideX(
                          begin: -0.3, end: 0, duration: 600.ms, delay: 400.ms),

                      SizedBox(height: 6.h),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text(
            'You have unsaved changes. Are you sure you want to discard them?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Discard',
              style: TextStyle(color: AppTheme.lightTheme.colorScheme.error),
            ),
          ),
        ],
      ),
    );

    return shouldDiscard ?? false;
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );

      // Parse medications and health conditions
      final medications = _medicationsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      final healthConditions = _healthConditionsController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      // Create updated profile
      final updatedProfile = _originalProfile!.copyWith(
        nickname: _nicknameController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        age: int.parse(_ageController.text),
        weight: _weightController.text.isEmpty
            ? null
            : double.parse(_weightController.text),
        height: _heightController.text.isEmpty
            ? null
            : double.parse(_heightController.text),
        averageCycleLength: int.parse(_cycleLengthController.text),
        averagePeriodDuration: int.parse(_periodDurationController.text),
        medications: medications,
        healthConditions: healthConditions,
        avatarUrl: _avatarPath,
        updatedAt: DateTime.now(),
      );

      // Save to service
      await UserDataService.instance.updateUserProfile(updatedProfile);

      // Close loading dialog
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 2.w),
              const Text('Profile updated successfully!'),
            ],
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 2),
        ),
      );

      // Navigate back
      Navigator.pop(context);
    } catch (e) {
      // Close loading dialog
      Navigator.pop(context);

      // Show error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 2.w),
              const Text('Failed to update profile. Please try again.'),
            ],
          ),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
