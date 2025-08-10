import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'core/theme/app_theme.dart';
import 'core/navigation/app_router.dart';
import 'providers/auth_provider.dart';
import 'providers/user_profile_provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,

      title: 'CliniGuide',
      debugShowCheckedModeBanner: false,

      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,

      initialRoute: AppRouter.splash,
      onGenerateRoute: AppRouter.generateRoute,

      builder: (context, child) {
        final Widget nonNullChild = child ?? const Scaffold(
            body: Center(child: Text("Error: Initial application route failed."))
        );
        return AuthWrapper(child: nonNullChild);
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  final Widget child;

  const AuthWrapper({super.key, required this.child});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  AuthProvider? _authProviderRef;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final currentAuthProvider = Provider.of<AuthProvider>(context);

    if (_authProviderRef != currentAuthProvider) {
      _authProviderRef?.removeListener(_authListener);
      _authProviderRef = currentAuthProvider;
      _authProviderRef!.addListener(_authListener);
      if (_authProviderRef != null) {
        _handleNavigation(_authProviderRef!.authStatus);
      }
    }
  }

  @override
  void dispose() {
    _authProviderRef?.removeListener(_authListener);
    super.dispose();
  }

  void _authListener() {
    if (_authProviderRef != null) {
      _handleNavigation(_authProviderRef!.authStatus);
    }
  }

  void _handleNavigation(AuthStatus status) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        if (kDebugMode) print("[AuthWrapper] Warning: Navigation skipped. Widget not mounted.");
        return;
      }
      if (navigatorKey.currentState == null) {
        if (kDebugMode) print("[AuthWrapper] Warning: Cannot navigate. Global navigator state is null.");
        return;
      }

      final navigatorState = navigatorKey.currentState!;

      String? currentRouteName = ModalRoute.of(navigatorState.context)?.settings.name;
      currentRouteName ??= navigatorState.canPop() ? '/unknown_but_not_root' : AppRouter.splash;

      if (kDebugMode) print("[AuthWrapper] Handling Navigation -> Status: $status, Current Route Approx: $currentRouteName");

      switch (status) {
        case AuthStatus.uninitialized:
        case AuthStatus.authenticating:
          if (currentRouteName != AppRouter.splash) {
            if (kDebugMode) print("[AuthWrapper] Navigating to Splash (State: $status, From: $currentRouteName)");
            navigatorState.pushNamedAndRemoveUntil(AppRouter.splash, (route) => false);
          }
          break;

        case AuthStatus.deleting:
          if (currentRouteName != AppRouter.splash) {
            if (kDebugMode) print("[AuthWrapper] Navigating to Splash during account deletion (From: $currentRouteName)");
            navigatorState.pushNamedAndRemoveUntil(AppRouter.splash, (route) => false);
          }
          break;

        case AuthStatus.unauthenticated:
          if (currentRouteName != AppRouter.login && currentRouteName != AppRouter.signup) {
            if (kDebugMode) print("[AuthWrapper] Navigating to Login (State: $status, From: $currentRouteName)");
            navigatorState.pushNamedAndRemoveUntil(AppRouter.login, (route) => false);
          }
          break;

        case AuthStatus.authenticated:
          if (currentRouteName != AppRouter.home) {
            if (kDebugMode) print("[AuthWrapper] Navigating to Home (State: $status, From: $currentRouteName)");
            final navContext = navigatorKey.currentContext;
            if (navContext != null) {
              Provider.of<UserProfileProvider>(navContext, listen: false).fetchUserProfile();
              if (kDebugMode) print("[AuthWrapper] Triggered profile fetch on navigation to Home.");
            } else {
              if(kDebugMode) print("[AuthWrapper] Warning: Could not trigger profile fetch - navigator context unavailable.");
            }
            navigatorState.pushNamedAndRemoveUntil(AppRouter.home, (route) => false);
          }
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}