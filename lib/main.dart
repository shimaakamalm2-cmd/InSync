import 'package:cupertino_native_better/components/tab_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:inspire_blur/inspire_blur.dart';
import 'package:insync/screens/auth-screens/onboarding_screen.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/firebase_options.dart';
import 'package:insync/screens/start_page.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';
import 'package:shared_preferences/shared_preferences.dart';

final ValueNotifier<ThemeMode> appearanceNotifier = ValueNotifier(ThemeMode.system);

void main() async {

  // prepares the progressive blur effect present in the onboarding page
  // TODO: make this process skip
  Inspire.warmUp();

  // preparing Flutter before running async setup
  WidgetsFlutterBinding.ensureInitialized();
  // connecting the app to Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final SharedPreferences prefs = await SharedPreferences.getInstance();

  runApp(MyApp(prefs,));
}

class MyApp extends StatefulWidget {

  final SharedPreferences preferences;

  MyApp(this.preferences);

  @override
  State<StatefulWidget> createState() => _MyAppState();
  
}

class _MyAppState extends State<MyApp> {
  
  ThemeMode get appearance {
     switch (widget.preferences.getString('appearance')) {
      case 'light':
        return .light;
      case 'dark':
        return .dark;
      default:
        return .system;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: appearanceNotifier,
      builder: (context, value, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            fontFamily: 'Inter',
            colorScheme: ColorScheme(
              brightness: .light,
              primary: InSyncColors.primary,
              onPrimary: InSyncColors.quaternary,
              secondary: InSyncColors.secondary,
              onSecondary: InSyncColors.white,
              error: InSyncColors.red,
              onError: InSyncColors.red.withAlpha(128),
              surface: InSyncColors.primaryBackground.light,
              onSurface: InSyncColors.primaryText.light,
              secondaryContainer: InSyncColors.secondaryBackground.light,
              onSurfaceVariant: InSyncColors.secondaryText.light,
              tertiaryContainer: InSyncColors.tertiaryBackground.light,
              onTertiary: InSyncColors.black,
            ),
            iconTheme: IconThemeData(
              size: 16
            ),

            navigationBarTheme: .new(
              // height: 70,
              iconTheme: .resolveWith((callback) {
                if (callback.isNotEmpty && callback.single == .selected) {
                  return IconThemeData(color: InSyncColors.primary);
                } else {
                  return .new(color: InSyncColors.black);
                }
              }),
              // indicatorColor: Colors.transparent,
              labelTextStyle: .resolveWith((callback) {
                if (callback.isNotEmpty && callback.single == .selected) {
                  return TextStyle(color: InSyncColors.primary, fontWeight: .bold);
                } else {
                  return .new(color: InSyncColors.black);
                }
              }),
            ),
          ),

          themeMode: appearance,
          checkerboardOffscreenLayers: true,
          darkTheme: ThemeData(
            fontFamily: 'Inter',
            colorScheme: ColorScheme(
              brightness: .dark,
              primary: InSyncColors.primary,
              onPrimary: InSyncColors.quaternary,
              secondary: InSyncColors.secondary,
              onSecondary: InSyncColors.white,
              error: InSyncColors.red,
              onError: InSyncColors.red.withAlpha(128),
              surface: InSyncColors.primaryBackground.dark,
              onSurface: InSyncColors.primaryText.dark,
              secondaryContainer: InSyncColors.secondaryBackground.dark,
              onSurfaceVariant: InSyncColors.secondaryText.dark,
              tertiaryContainer: InSyncColors.tertiaryBackground.dark,
            ),

            navigationBarTheme: .new(
              backgroundColor: InSyncColors.black.withAlpha(235),
              shadowColor: Colors.transparent,
              // height: 70,
              iconTheme: .resolveWith((callback) {
                if (callback.isNotEmpty && callback.single == .selected) {
                  return IconThemeData(color: InSyncColors.primary);
                } else {
                  return .new(color: InSyncColors.white);
                }
              }),
              // indicatorColor: Colors.transparent,
              labelTextStyle: .resolveWith((callback) {
                if (callback.isNotEmpty && callback.single == .selected) {
                  return TextStyle(color: InSyncColors.primary, fontWeight: .bold);
                } else {
                  return .new(color: InSyncColors.white);
                }
              }),
            ),
          ),

          navigatorObservers: [LiquidGlassNavigatorObserver(), CNTabBarRouteObserver()],
          home: FirebaseAuth.instance.currentUser != null ? StartPage() : OnboardingScreen(),
        ).animate().fade();
      }
    );
  }
}