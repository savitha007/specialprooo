import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../providers/app_state.dart';
import '../widgets/responsive_page_body.dart';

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
                      subtitle: Text('${child.name} (${child.ageYears} years old)'),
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
              Card(
                child: SwitchListTile(
                  secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between calm light and dark themes'),
                  value: isDark,
                  onChanged: (_) => state.toggleThemeMode(),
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
