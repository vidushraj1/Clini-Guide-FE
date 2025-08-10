import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../data/models/user_model.dart';
import '../../../core/utils/helpers.dart';
import '../../auth/widgets/auth_form_field.dart';

class ProfileEditForm extends StatefulWidget {
  final UserProfileModel? initialProfile;

  const ProfileEditForm({super.key, this.initialProfile});

  @override
  State<ProfileEditForm> createState() => _ProfileEditFormState();
}

class _ProfileEditFormState extends State<ProfileEditForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _lifestyleController;
  late TextEditingController _allergiesController;
  late TextEditingController _medsController;
  String? _selectedGender;

  @override
  void initState() {
    super.initState();
    final profile = widget.initialProfile;

    _nameController = TextEditingController(text: profile?.name ?? '');
    _ageController = TextEditingController(text: profile?.age?.toString() ?? '');
    _lifestyleController = TextEditingController(text: profile?.lifestyle ?? '');
    _selectedGender = profile?.gender;
    _allergiesController = TextEditingController(text: profile?.allergies.join(', ') ?? '');
    _medsController = TextEditingController(text: profile?.existingMedications.join(', ') ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _lifestyleController.dispose();
    _allergiesController.dispose();
    _medsController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      Helpers.showSnackBar(context, "Please fix the errors in the form.", isError: true);
      return;
    }

    final profileProvider = context.read<UserProfileProvider>();
    if (profileProvider.state == ProfileState.loading) return;

    int? tryParseInt(String text) {
      if (text.trim().isEmpty) return null;
      return int.tryParse(text.trim());
    }
    List<String> parseStringList(String text) {
      if (text.trim().isEmpty) return [];
      return text.split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    final updatedProfile = UserProfileModel(
      name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
      age: tryParseInt(_ageController.text),
      gender: _selectedGender,
      lifestyle: _lifestyleController.text.trim().isEmpty ? null : _lifestyleController.text.trim(),
      allergies: parseStringList(_allergiesController.text),
      existingMedications: parseStringList(_medsController.text),
    );

    final success = await profileProvider.updateUserProfile(updatedProfile);

    if (!mounted) return;

    if (success) {
      Helpers.showSnackBar(context, 'Profile updated successfully!');
      Navigator.of(context).pop();
    } else {
      Helpers.showSnackBar(context, profileProvider.errorMessage ?? 'Failed to update profile. Please try again.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileProvider = context.watch<UserProfileProvider>();
    final isLoading = profileProvider.state == ProfileState.loading;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 20, bottom: 32),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0, top: 8.0),
              child: Text(
                'Edit Your Profile',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ),

            AuthFormField(
              controller: _nameController,
              labelText: 'Full Name',
              prefixIcon: Icons.badge_outlined,
              enabled: !isLoading,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: AuthFormField(
                    controller: _ageController,
                    labelText: 'Age*',
                    prefixIcon: Icons.cake_outlined,
                    enabled: !isLoading,
                    keyboardType: const TextInputType.numberWithOptions(signed: false, decimal: false),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return 'Req.';
                      final age = int.tryParse(value.trim());
                      if (age == null) return 'Invalid';
                      if (age < 18 || age > 120) return '18-120';
                      return null;
                    },
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    value: _selectedGender,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Gender*',
                      prefixIcon: const Icon(Icons.wc_outlined, size: 20),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14.0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      isDense: true,
                      alignLabelWithHint: true,
                    ),
                    hint: const Text('Select...'),
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                      DropdownMenuItem(value: 'Prefer not to say', child: Text('Prefer not to say')),
                    ],
                    onChanged: isLoading ? null : (value) => setState(() => _selectedGender = value),
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            AuthFormField(
              controller: _lifestyleController,
              labelText: 'Lifestyle (Optional)',
              hintText: 'e.g., Smoker, Active',
              prefixIcon: Icons.directions_run_outlined,
              enabled: !isLoading,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            AuthFormField(
              controller: _allergiesController,
              labelText: 'Allergies (comma-separated)',
              hintText: 'e.g., Pollen, Peanuts',
              prefixIcon: Icons.sick_outlined,
              enabled: !isLoading,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),

            AuthFormField(
              controller: _medsController,
              labelText: 'Existing Meds (comma-separated)',
              hintText: 'e.g., Lisinopril, Metformin',
              prefixIcon: Icons.medication_outlined,
              enabled: !isLoading,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: isLoading ? null : (_) => _saveProfile(),
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: isLoading ? null : _saveProfile,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: isLoading
                  ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}