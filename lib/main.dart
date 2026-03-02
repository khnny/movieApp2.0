import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'api/movie_api.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_selection_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService().init();
  runApp(const PopcornHubApp());
}

class PopcornHubApp extends StatelessWidget {
  const PopcornHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MovieApi(),
      child: MaterialApp(
        title: 'PopcornHub',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const _RootNavigator(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

class _RootNavigator extends StatefulWidget {
  const _RootNavigator();
  @override
  State<_RootNavigator> createState() => _RootNavigatorState();
}


class _RootNavigatorState extends State<_RootNavigator> {
  bool _showOnboarding = true;
  bool _signedIn = false;
  bool _profileSelected = false;

  @override
  Widget build(BuildContext context) {
    if (_showOnboarding) {
      return OnboardingScreen(onGetStarted: () {
        setState(() => _showOnboarding = false);
      });
    }
    if (!_signedIn) {
      return AuthScreen(onSignedIn: () {
        setState(() => _signedIn = true);
      });
    }
    if (!_profileSelected) {
      return ProfileSelectionScreen(onProfileSelected: () {
        setState(() => _profileSelected = true);
      });
    }
    return Theme(
      data: AppTheme.darkTheme,
      child: DashboardScreen(
      onSignOut: () {
        setState(() {
          _showOnboarding = true;
          _signedIn = false;
          _profileSelected = false;
        });
      },
      ),
    );
  }
}
