import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/utils/helpers.dart';
import '../widgets/auth_form_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  String _selectedRole = 'patient';

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String? _selectedGender;
  bool? _takesMedications;
  final _medicationsController = TextEditingController();
  bool? _hasAllergies;
  final _allergiesController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _medicationsController.dispose();
    _allergiesController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      Helpers.showSnackBar(context, "Please fix the errors highlighted in the form.", isError: true);
      return;
    }

    final authProvider = context.read<AuthProvider>();
    if (authProvider.authStatus == AuthStatus.authenticating) return;

    List<String> parseList(String text) {
      if (text.trim().isEmpty) return [];
      return text.split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }

    Map<String, dynamic>? profileData;
    if (_selectedRole == 'patient') {
      profileData = {
        if (_nameController.text.trim().isNotEmpty) 'name': _nameController.text.trim(),
        'age': int.parse(_ageController.text.trim()),
        'gender': _selectedGender!,
        'existingMedications': (_takesMedications == true) ? parseList(_medicationsController.text) : [],
        'allergies': (_hasAllergies == true) ? parseList(_allergiesController.text) : [],
      };
    }

    final success = await authProvider.register(
      _emailController.text.trim(),
      _passwordController.text.trim(),
      _selectedRole,
      profileData,
    );

    if (!mounted) return;
    if (!success) {
      Helpers.showSnackBar(
          context,
          authProvider.errorMessage ?? 'Signup failed. Please check your input and try again.',
          isError: true
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final authStatus = context.watch<AuthProvider>().authStatus;
    final isLoading = authStatus == AuthStatus.authenticating;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Create Account'),
          elevation: 0
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Create Your Account',
                    style: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle(context, 'Account Information'),
                  AuthFormField(
                    controller: _emailController, labelText: 'Email Address*',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined, enabled: !isLoading,
                    textInputAction: TextInputAction.next,
                    validator: (v)=>(v==null||v.trim().isEmpty||!v.contains('@'))?'Please enter a valid email':null,
                  ),
                  const SizedBox(height: 16),
                  AuthFormField(
                    controller: _passwordController, labelText: 'Password* (min 8 characters)',
                    obscureText: true, prefixIcon: Icons.lock_outline, enabled: !isLoading,
                    textInputAction: TextInputAction.next,
                    validator: (v)=>(v==null||v.length<8)?'Password must be at least 8 characters':null,
                  ),
                  const SizedBox(height: 16),
                  AuthFormField(
                      controller: _confirmPasswordController, labelText: 'Confirm Password*',
                      obscureText: true, prefixIcon: Icons.lock_reset_outlined, enabled: !isLoading,
                      textInputAction: TextInputAction.next,
                      validator: (v){
                        if(v==null||v.isEmpty) return 'Please confirm your password';
                        if(v!=_passwordController.text) return 'Passwords do not match';
                        return null;
                      }
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    items: const [
                      DropdownMenuItem(value: 'patient', child: Text('I am a Patient')),
                      DropdownMenuItem(value: 'doctor', child: Text('I am a Doctor')),
                    ],
                    onChanged: isLoading ? null : (value) {
                      if (value != null) {
                        setState(() => _selectedRole = value);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'Select Role*',
                      prefixIcon: Icon(_selectedRole == 'doctor' ? Icons.medical_services_outlined : Icons.person_outline),
                    ),
                    validator: (value) => value == null ? 'Role selection is required' : null,
                  ),
                  const SizedBox(height: 30),

                  AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder: (Widget child, Animation<double> animation) {
                        return FadeTransition(opacity: animation, child: SizeTransition(sizeFactor: animation, axis: Axis.vertical, child: child));
                      },
                      child: _selectedRole == 'patient'
                          ? Column(
                        key: const ValueKey('patient_profile_fields'),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSectionTitle(context, 'Profile Information (Required for Patients)'),
                          AuthFormField(
                            controller: _nameController, labelText: 'Full Name',
                            prefixIcon: Icons.badge_outlined, enabled: !isLoading,
                            textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next,
                            validator: (v) => null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 1,
                                child: AuthFormField(
                                  controller: _ageController, labelText: 'Age*',
                                  prefixIcon: Icons.cake_outlined, enabled: !isLoading,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  validator: (v){
                                    if(v==null||v.trim().isEmpty) return 'Required';
                                    final age=int.tryParse(v.trim());
                                    if(age==null) return 'Invalid #';
                                    if(age<18||age>120) return 'Age 18-120';
                                    return null;
                                  },
                                  textInputAction: TextInputAction.next,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: DropdownButtonFormField<String>(
                                  value: _selectedGender,
                                  hint: const Text('Gender*'),
                                  items: const [
                                    DropdownMenuItem(value:'Male',child:Text('Male')),
                                    DropdownMenuItem(value:'Female',child:Text('Female')),
                                    DropdownMenuItem(value:'Other',child:Text('Other')),
                                    DropdownMenuItem(value:'Prefer not to say',child:Text('Prefer not to say')),
                                  ],
                                  onChanged: isLoading ? null : (value) => setState(() => _selectedGender = value),
                                  decoration: const InputDecoration(
                                    labelText: 'Gender*',
                                    prefixIcon: Icon(Icons.wc_outlined),
                                  ),
                                  validator: (v) => v == null ? 'Required' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          _buildYesNoQuestion(
                            context: context, label: 'Currently taking any medications?*',
                            groupValue: _takesMedications,
                            onChanged: isLoading ? null : (value) => setState(() { _takesMedications = value; }),
                            validator: (v) => v == null ? 'Please answer this question' : null,
                          ),
                          AnimatedSize( duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
                            child: (_takesMedications == true)
                                ? Padding( padding: const EdgeInsets.only(top: 4.0, bottom: 12.0),
                              child: AuthFormField(
                                controller: _medicationsController,
                                labelText: 'List Medications*', hintText: 'If yes, list them separated by commas',
                                prefixIcon: Icons.medication_liquid_outlined, enabled: !isLoading,
                                validator: (v) => (_takesMedications == true && (v == null || v.trim().isEmpty)) ? 'Please list medications or select No' : null,
                                textInputAction: TextInputAction.next,
                              ),
                            )
                                : const SizedBox.shrink(),
                          ),
                          if (_takesMedications != true) const SizedBox(height: 16),


                          _buildYesNoQuestion(
                            context: context, label: 'Do you have any known allergies?*',
                            groupValue: _hasAllergies,
                            onChanged: isLoading ? null : (value) => setState(() { _hasAllergies = value; }),
                            validator: (v) => v == null ? 'Please answer this question' : null,
                          ),
                          AnimatedSize( duration: const Duration(milliseconds: 300), curve: Curves.easeInOut,
                            child: (_hasAllergies == true)
                                ? Padding( padding: const EdgeInsets.only(top: 4.0),
                              child: AuthFormField(
                                controller: _allergiesController,
                                labelText: 'List Allergies*', hintText: 'If yes, list them separated by commas',
                                prefixIcon: Icons.sick_outlined, enabled: !isLoading,
                                validator: (v) => (_hasAllergies == true && (v == null || v.trim().isEmpty)) ? 'Please list allergies or select No' : null,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: isLoading ? null : (_) => _signup(),
                              ),
                            )
                                : const SizedBox.shrink(),
                          ),
                          if (_hasAllergies != true) const SizedBox(height: 16),

                        ],
                      )
                          : const SizedBox.shrink(key: ValueKey('no_profile_fields'))
                  ),

                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: isLoading ? null : _signup,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: isLoading
                        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                        : const Text('Create Account'),
                  ),
                  const SizedBox(height: 20),

                  GoToLoginLink(isLoading: isLoading),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 16.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8)
        ),
      ),
    );
  }

  Widget _buildYesNoQuestion({
    required BuildContext context,
    required String label,
    required bool? groupValue,
    required ValueChanged<bool?>? onChanged,
    String? Function(bool?)? validator,
  }) {
    return FormField<bool>(
        validator: validator,
        initialValue: groupValue,
        builder: (FormFieldState<bool> field) {
          void handleRadioValueChanged(bool? newValue) {
            if (onChanged != null) {
              onChanged(newValue);
            }
            field.didChange(newValue);
          }

          return InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              errorText: field.errorText,
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 8, bottom: field.hasError ? 0 : 8),
              isDense: true,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: <Widget>[
                MergeSemantics(
                  child: InkWell(
                    onTap: onChanged == null ? null : () => handleRadioValueChanged(true),
                    borderRadius: BorderRadius.circular(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<bool>(
                          value: true,
                          groupValue: field.value,
                          onChanged: onChanged == null ? null : handleRadioValueChanged,
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        const Text('Yes'),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                MergeSemantics(
                  child: InkWell(
                    onTap: onChanged == null ? null : () => handleRadioValueChanged(false),
                    borderRadius: BorderRadius.circular(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Radio<bool>(
                          value: false,
                          groupValue: field.value,
                          onChanged: onChanged == null ? null : handleRadioValueChanged,
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        const Text('No'),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }
    );
  }
}

class GoToLoginLink extends StatelessWidget {
  final bool isLoading;
  const GoToLoginLink({super.key, required this.isLoading});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Already have an account?", style: textTheme.bodyMedium),
          TextButton(
            onPressed: isLoading ? null : () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRouter.login);
              }
            },
            child: const Text('Log In'),
          ),
        ],
      ),
    );
  }
}