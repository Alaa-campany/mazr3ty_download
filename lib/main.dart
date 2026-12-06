import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_strings.dart';
import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'features/app_download/presentation/cubit/release_cubit.dart';
import 'features/app_download/presentation/pages/landing_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env', isOptional: true);
  await configureDependencies();
  runApp(const Mazr3tyDownloadApp());
}

/// Root widget for the Mazr3ty single-page APK download website.
class Mazr3tyDownloadApp extends StatelessWidget {
  const Mazr3tyDownloadApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '${AppStrings.appName} - ${AppStrings.navSubtitle}',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: BlocProvider<ReleaseCubit>(
        create: (_) => sl<ReleaseCubit>()..loadLatestRelease(),
        child: const LandingPage(),
      ),
    );
  }
}
