import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/user_profile_provider.dart';
import '../../../data/models/user_model.dart';
import '../widgets/profile_edit_form.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/error_message_widget.dart';
import '../../../core/utils/helpers.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileSheet(BuildContext context, UserProfileProvider provider) {
    final currentProfile = provider.profile;
    if (currentProfile == null) {
      Helpers.showSnackBar(context, "Profile data not available yet.", isError: true);
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9,),
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),),
      builder: (modalContext) => ChangeNotifierProvider.value(
        value: provider,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(modalContext).viewInsets.bottom),
          child: ProfileEditForm(initialProfile: currentProfile),
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, AuthProvider authProvider) async {
    if (authProvider.authStatus == AuthStatus.authenticating || authProvider.authStatus == AuthStatus.deleting) return;

    final confirm = await Helpers.showConfirmationDialog(
      context,
      title: 'Confirm Logout',
      content: 'Are you sure you want to log out?',
      confirmText: 'Logout',
      isDestructive: true,
    );
    if (confirm == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Helpers.showSnackBar(context, 'You have been logged out.');
      });
    }
  }

  Future<void> _confirmDeleteAccount(BuildContext context, AuthProvider authProvider) async {
    if (authProvider.authStatus == AuthStatus.authenticating || authProvider.authStatus == AuthStatus.deleting) return;

    final confirm = await Helpers.showConfirmationDialog(
      context,
      title: 'DELETE ACCOUNT?',
      content: 'This action is permanent and cannot be undone. All your chat history and profile data will be deleted.\n\nAre you absolutely sure?',
      confirmText: 'DELETE MY ACCOUNT',
      isDestructive: true,
    );

    if (confirm == true && context.mounted) {
      final success = await context.read<AuthProvider>().deleteAccount();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        if (success) {
          Helpers.showSnackBar(context, 'Account deleted successfully.');
        } else {
          Helpers.showSnackBar(
            context,
            context.read<AuthProvider>().errorMessage ?? 'Failed to delete account. Please try again.',
            isError: true,
          );
        }
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profileProvider = context.watch<UserProfileProvider>();
    final bool isDeleting = authProvider.authStatus == AuthStatus.deleting;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: RefreshIndicator.adaptive(
        onRefresh: () async {
          await Future.delayed(const Duration(milliseconds: 500));
          if (context.mounted && !isDeleting) {
            await context.read<UserProfileProvider>().fetchUserProfile();
          }
        },
        child: Stack(
          children: [
            _buildProfileContent(context, profileProvider, authProvider, isDeleting),
            if (isDeleting)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(child: LoadingIndicator(text: 'Deleting Account...')),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, UserProfileProvider profileProvider, AuthProvider authProvider, bool isDeleting) {
    return AbsorbPointer(
      absorbing: isDeleting,
      child: Opacity(
        opacity: isDeleting ? 0.5 : 1.0,
        child: Builder(
          builder: (innerContext) {
            switch (profileProvider.state) {
              case ProfileState.loading:
              case ProfileState.initial:
                return const Center(child: LoadingIndicator(text: 'Loading Profile...'));

              case ProfileState.error:
                return LayoutBuilder(
                  builder: (ctx, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: constraints.maxHeight),
                      child: Center(
                        child: ErrorMessageWidget(
                          message: profileProvider.errorMessage ?? 'Failed to load profile.\nPull down to retry.',
                          onRetry: isDeleting ? null : () => profileProvider.fetchUserProfile(),
                        ),
                      ),
                    ),
                  ),
                );

              case ProfileState.loaded:
                final user = profileProvider.userModel;
                if (user == null) {
                  return const Center(child: Text('Profile data is unavailable. Pull to refresh.'));
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 80.0),
                  children: [
                    _buildProfileHeader(context, user.email, user.profile.name),
                    const SizedBox(height: 24),
                    _buildProfileDetailCard(context, user.profile),
                    const SizedBox(height: 24),

                    _buildSettingsSectionTitle(context, 'Account Actions'),
                    _buildSettingsItem(
                      context,
                      icon: Icons.edit_note_outlined,
                      title: 'Edit Profile Details',
                      onTap: isDeleting ? null : () => _showEditProfileSheet(context, profileProvider),
                    ),
                    _buildSettingsItem(
                      context,
                      icon: Icons.logout_rounded,
                      title: 'Logout',
                      iconColor: isDeleting ? Theme.of(context).disabledColor : Theme.of(context).colorScheme.error,
                      textColor: isDeleting ? Theme.of(context).disabledColor : Theme.of(context).colorScheme.error,
                      onTap: isDeleting ? null : () => _confirmLogout(context, authProvider),
                    ),

                    const SizedBox(height: 16),
                    _buildSettingsItem(
                      context,
                      icon: Icons.delete_forever_rounded,
                      title: 'Delete Account',
                      iconColor: isDeleting ? Theme.of(context).disabledColor : Theme.of(context).colorScheme.error,
                      textColor: isDeleting ? Theme.of(context).disabledColor : Theme.of(context).colorScheme.error,
                      onTap: isDeleting ? null : () => _confirmDeleteAccount(context, authProvider),
                    ),


                    const SizedBox(height: 24),
                    _buildSettingsSectionTitle(context, 'Preferences'),
                    _buildSettingsItem(
                      context,
                      icon: Icons.palette_outlined,
                      title: 'Appearance',
                      onTap: isDeleting ? null : () {
                        Helpers.showSnackBar(context, 'Appearance settings coming soon!');
                      },
                    ),

                    const SizedBox(height: 24),
                    _buildSettingsSectionTitle(context, 'About & Support'),
                    _buildSettingsItem(
                      context,
                      icon: Icons.info_outline_rounded,
                      title: 'About CliniGuide',
                      onTap: isDeleting ? null : () {
                        showAboutDialog(
                          context: context,
                          applicationName: 'CliniGuide',
                          applicationVersion: '1.0.0',
                          applicationLegalese: '©${DateTime.now().year} Vidush Team',
                          children: [ const Padding( padding: EdgeInsets.only(top: 16.0), child: Text('This application assists with medication information based on symptoms using AI reasoning. It is intended for informational purposes only and does not substitute professional medical advice, diagnosis, or treatment. Always seek the advice of your physician or other qualified health provider with any questions you may have regarding a medical condition.'), ) ],
                        );
                      },
                    ),
                    _buildSettingsItem(
                      context,
                      icon: Icons.policy_outlined,
                      title: 'Privacy Policy',
                      onTap: isDeleting ? null : () {
                        Helpers.showSnackBar(context, 'Privacy Policy link is not implemented yet.');
                      },
                    ),
                  ],
                );
            }
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, String email, String? name) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final displayName = name != null && name.trim().isNotEmpty ? name.trim() : 'User Profile';
    final initials = displayName.isNotEmpty ? displayName.trim().split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase() : '?';
    return Column( crossAxisAlignment: CrossAxisAlignment.center, children: [ CircleAvatar( radius: 45, backgroundColor: colorScheme.primaryContainer, child: Text( initials, style: textTheme.headlineMedium?.copyWith(color: colorScheme.onPrimaryContainer, fontWeight: FontWeight.w500), ), ), const SizedBox(height: 12), Text(displayName, style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600), textAlign: TextAlign.center), const SizedBox(height: 4), Text( email, style: textTheme.bodyMedium?.copyWith(color: theme.disabledColor), textAlign: TextAlign.center ), ], );
  }
  Widget _buildProfileDetailCard(BuildContext context, UserProfileModel profile) {
    final theme = Theme.of(context);
    return Card( elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: theme.colorScheme.outlineVariant.withOpacity(0.7))), clipBehavior: Clip.antiAlias, child: Padding( padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0), child: Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text('Your Information', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)), const Divider(height: 24), _buildDetailRow(theme, 'Age:', profile.age?.toString() ?? 'Not Set'), _buildDetailRow(theme, 'Gender:', profile.gender ?? 'Not Set'), const SizedBox(height: 16), _buildListDetail(theme, 'Known Allergies:', profile.allergies), const SizedBox(height: 16), _buildListDetail(theme, 'Current Medications:', profile.existingMedications), ], ), ), );
  }
  Widget _buildDetailRow(ThemeData theme, String label, String value) {
    return Padding( padding: const EdgeInsets.symmetric(vertical: 6.0), child: Row( mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [ Text( label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: theme.colorScheme.onSurfaceVariant) ), const SizedBox(width: 16), Expanded( child: Text( value, style: theme.textTheme.bodyMedium, textAlign: TextAlign.end, ), ), ], ), );
  }
  Widget _buildListDetail(ThemeData theme, String label, List<String> items) {
    return Column( crossAxisAlignment: CrossAxisAlignment.start, children: [ Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: theme.colorScheme.onSurfaceVariant)), const SizedBox(height: 8), items.isEmpty ? Padding( padding: const EdgeInsets.only(left: 0.0), child: Text('None listed', style: TextStyle(fontStyle: FontStyle.italic, color: theme.disabledColor)), ) : Wrap( spacing: 8.0, runSpacing: 6.0, children: items.map((item) => Chip( label: Text(item), labelStyle: theme.textTheme.labelMedium, padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), backgroundColor: theme.colorScheme.secondaryContainer.withOpacity(0.7), side: BorderSide.none, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), visualDensity: VisualDensity.compact, )).toList()), ], );
  }
  Widget _buildSettingsSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context); return Padding( padding: const EdgeInsets.only(top: 24.0, bottom: 8.0, left: 4.0), child: Text( title.toUpperCase(), style: theme.textTheme.titleSmall?.copyWith( color: theme.colorScheme.primary, fontWeight: FontWeight.bold, letterSpacing: 0.8, ), ), );
  }
  Widget _buildSettingsItem(BuildContext context, {required IconData icon, required String title, VoidCallback? onTap, Color? iconColor, Color? textColor}) {
    final theme = Theme.of(context); final effectiveIconColor = iconColor ?? theme.listTileTheme.iconColor ?? theme.colorScheme.onSurfaceVariant; final effectiveTextColor = textColor ?? theme.textTheme.bodyLarge?.color; return InkWell( onTap: onTap, borderRadius: BorderRadius.circular(8), child: Padding( padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 8.0), child: Row( children: [ Icon(icon, color: effectiveIconColor, size: 22), const SizedBox(width: 16), Expanded( child: Text(title, style: theme.textTheme.bodyLarge?.copyWith(color: effectiveTextColor)) ), Icon(Icons.chevron_right_rounded, size: 22, color: theme.disabledColor), ], ), ), );
  }

}