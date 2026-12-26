import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/user_profile.dart';
import '../../services/local_storage_service.dart';

/// Fitness Level & Personal Profile Setup Screen (Part 2).
class ProfileSetupScreen extends StatefulWidget {
  final LocalStorageService storage;
  final ValueChanged<UserProfile> onSaved;
  final UserProfile? initialProfile;

  const ProfileSetupScreen({
    super.key,
    required this.storage,
    required this.onSaved,
    this.initialProfile,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _heightController;
  late final TextEditingController _weightController;

  late FitnessLevel _selectedLevel;
  late FitnessGoal _selectedGoal;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialProfile;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _ageController = TextEditingController(
      text: initial != null ? initial.age.toString() : '',
    );
    _heightController = TextEditingController(
      text: initial != null ? initial.heightCm.toStringAsFixed(0) : '',
    );
    _weightController = TextEditingController(
      text: initial != null ? initial.weightKg.toStringAsFixed(0) : '',
    );
    _selectedLevel = initial?.fitnessLevel ?? FitnessLevel.beginner;
    _selectedGoal = initial?.goal ?? FitnessGoal.stayFit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final profile = UserProfile(
      name: _nameController.text.trim(),
      age: int.parse(_ageController.text.trim()),
      heightCm: double.parse(_heightController.text.trim()),
      weightKg: double.parse(_weightController.text.trim()),
      fitnessLevel: _selectedLevel,
      goal: _selectedGoal,
    );

    await widget.storage.saveUserProfile(profile);
    if (!mounted) return;
    setState(() => _isSaving = false);
    widget.onSaved(profile);
  }

  String? _validatePositiveInt(
      String? value, String fieldName, int min, int max) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < min || parsed > max) {
      return 'Enter valid $fieldName ($min–$max)';
    }
    return null;
  }

  String? _validatePositiveDouble(
    String? value,
    String fieldName,
    double min,
    double max,
  ) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed < min || parsed > max) {
      return 'Enter valid $fieldName (${min.toInt()}–${max.toInt()})';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialProfile != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Profile' : 'Complete Your Profile'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                'We personalize your workout recommendations based on your fitness level and body metrics.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textMuted,
                    ),
              ),
              const SizedBox(height: 24),

              // Section 1: Fitness Level
              Text(
                '1. Select Fitness Level',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              ...FitnessLevel.values.map((level) {
                final isSelected = _selectedLevel == level;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => setState(() => _selectedLevel = level),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.12)
                            : Theme.of(context).cardTheme.color,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textMuted.withValues(alpha: 0.25),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  level.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  level.description,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 20),

              // Section 2: Primary Goal
              Text(
                '2. Primary Goal',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: FitnessGoal.values.map((goal) {
                  final selected = _selectedGoal == goal;
                  return ChoiceChip(
                    label: Text(goal.label),
                    selected: selected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: selected ? AppColors.primaryDark : null,
                    ),
                    onSelected: (_) => setState(() => _selectedGoal = goal),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              // Section 3: Personal Info
              Text(
                '3. Personal Details',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  hintText: 'e.g. Alex',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 2) {
                    return 'Enter at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age (years)',
                  hintText: 'e.g. 24',
                  prefixIcon: Icon(Icons.cake_outlined),
                ),
                validator: (v) => _validatePositiveInt(v, 'Age', 10, 100),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _heightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Height',
                        hintText: '170',
                        suffixText: 'cm',
                        prefixIcon: Icon(Icons.height_rounded),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                      ),
                      validator: (v) =>
                          _validatePositiveDouble(v, 'Height', 100, 250),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Weight',
                        hintText: '65',
                        suffixText: 'kg',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                      ),
                      validator: (v) =>
                          _validatePositiveDouble(v, 'Weight', 25, 250),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),
                    onPressed: _isSaving ? null : _submit,
                    child: _isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(isEditing ? 'Save Changes' : 'Save & Continue'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
