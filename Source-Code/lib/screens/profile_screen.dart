import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../providers/app_state.dart';
import '../widgets/responsive_page_body.dart';
import 'child_support_profile_screen.dart';
import 'saved_places_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final child = state.child;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Care Profile')),
      body: SingleChildScrollView(
        child: ResponsivePageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.child_care),
                      title: const Text('Child Name'),
                      subtitle: Text(
                        '${child.name} (${child.ageYears} years old)',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline),
                      title: const Text('Primary Support Focus'),
                      subtitle: Text(child.supportFocus),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.record_voice_over_outlined),
                      title: const Text('Communication Preferences'),
                      subtitle: Text(child.communicationNote),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.emergency_outlined),
                      title: const Text('Emergency Contact'),
                      subtitle: Text(child.emergencyContact),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (state.userProfile != null) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.edit_note),
                    title: const Text('Child Support Profile'),
                    subtitle: const Text(
                      'Private needs, interests & preferred services',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ChildSupportProfileScreen(
                            userId: state.userProfile!.uid,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.favorite_outline),
                    title: const Text('Saved Places'),
                    subtitle: const Text(
                      'Synced therapy centres, schools & support groups',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              SavedPlacesScreen(userId: state.userProfile!.uid),
                        ),
                      );
                    },
                  ),
                ),
              ],
              Card(
                child: SwitchListTile(
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  title: const Text('Dark Mode'),
                  subtitle: const Text(
                    'Switch between calm light and dark themes',
                  ),
                  value: isDark,
                  onChanged: (_) => state.toggleThemeMode(),
                ),
              ),
              const SizedBox(height: 16),
              if (state.userProfile != null) ...[
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(state.userProfile!.name),
                    subtitle: Text(state.userProfile!.email),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: state.signOut,
                  icon: const Icon(Icons.logout),
                  label: const Text('Log Out'),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text(AppConstants.appName),
                  subtitle: const Text(
                    '${AppConstants.appTagline}\nVersion ${AppConstants.appVersion}',
                  ),
                  isThreeLine: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
