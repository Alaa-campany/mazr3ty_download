import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mazr3ty_download/core/constants/app_strings.dart';
import 'package:mazr3ty_download/core/error/api_result.dart';
import 'package:mazr3ty_download/core/error/failure.dart';
import 'package:mazr3ty_download/core/theme/app_theme.dart';
import 'package:mazr3ty_download/features/app_download/domain/entities/app_release.dart';
import 'package:mazr3ty_download/features/app_download/domain/usecases/download_apk_use_case.dart';
import 'package:mazr3ty_download/features/app_download/domain/usecases/get_latest_release_use_case.dart';
import 'package:mazr3ty_download/features/app_download/presentation/cubit/release_cubit.dart';
import 'package:mazr3ty_download/features/app_download/presentation/pages/landing_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetLatestReleaseUseCase extends Mock
    implements GetLatestReleaseUseCase {}

class _MockDownloadApkUseCase extends Mock implements DownloadApkUseCase {}

void main() {
  late _MockGetLatestReleaseUseCase getLatestReleaseUseCase;
  late _MockDownloadApkUseCase downloadApkUseCase;

  final sampleRelease = AppRelease(
    id: 'rel-100',
    versionName: '2.4.1',
    buildNumber: 24,
    apkPath: 'mazr3ty-v2.4.1.apk',
    downloadUrl: 'https://demo.supabase.co/storage/v1/object/public/app.apk',
    fileSizeBytes: 30 * 1024 * 1024,
    releaseDate: DateTime(2026, 12, 6),
    releaseNotes: 'تحسين أداء متابعة الأعلاف وإضافة تقارير الأحواض.',
  );

  setUp(() {
    getLatestReleaseUseCase = _MockGetLatestReleaseUseCase();
    downloadApkUseCase = _MockDownloadApkUseCase();
  });

  Widget createTestApp(ReleaseCubit cubit) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: BlocProvider<ReleaseCubit>.value(
        value: cubit,
        child: const LandingPage(),
      ),
    );
  }

  testWidgets('renders all landing sections and dynamic release data',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => getLatestReleaseUseCase())
        .thenAnswer((_) async => ApiSuccess<AppRelease?>(sampleRelease));
    when(() => downloadApkUseCase(sampleRelease))
        .thenAnswer((_) async => const ApiSuccess<void>(null));

    final cubit = ReleaseCubit(
      getLatestReleaseUseCase: getLatestReleaseUseCase,
      downloadApkUseCase: downloadApkUseCase,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(createTestApp(cubit));
    await cubit.loadLatestRelease();
    await tester.pumpAndSettle();

    // Navigation & Hero
    expect(find.text(AppStrings.navSubtitle), findsOneWidget);
    expect(find.text(AppStrings.heroTitle), findsOneWidget);
    expect(find.text(AppStrings.heroDownloadCta), findsOneWidget);

    // Features
    expect(find.text(AppStrings.featureExpensesTitle), findsOneWidget);
    expect(find.text(AppStrings.featureFeedTitle), findsOneWidget);
    expect(find.text(AppStrings.featureReportsTitle), findsOneWidget);
    expect(find.text(AppStrings.featureAccountsTitle), findsOneWidget);

    // Dynamic Latest Download Card
    expect(find.text(AppStrings.downloadCardTitle), findsOneWidget);
    expect(find.text('2.4.1'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    expect(find.text('30.0 ميجابايت'), findsOneWidget);
    expect(find.text('6 ديسمبر 2026'), findsOneWidget);
    expect(
      find.text('تحسين أداء متابعة الأعلاف وإضافة تقارير الأحواض.'),
      findsOneWidget,
    );
    expect(find.text(AppStrings.downloadNowCta), findsOneWidget);

    // How to Install & Footer
    expect(find.text(AppStrings.installStep1), findsOneWidget);
    expect(find.text(AppStrings.installStep2), findsOneWidget);
    expect(find.text(AppStrings.installStep3), findsOneWidget);
    expect(find.text(AppStrings.installPermissionNote), findsOneWidget);
    expect(find.text(AppStrings.footerTagline), findsOneWidget);

    // Tapping "تحميل الآن" triggers actual APK download use case
    await tester.ensureVisible(find.text(AppStrings.downloadNowCta));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.downloadNowCta));
    await tester.pumpAndSettle();

    verify(() => downloadApkUseCase(sampleRelease)).called(1);
    expect(find.text(AppStrings.downloadStartedFeedback), findsOneWidget);
  });

  testWidgets('shows loading state while fetching release', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<ApiResult<AppRelease?>>();
    when(() => getLatestReleaseUseCase()).thenAnswer((_) => completer.future);

    final cubit = ReleaseCubit(
      getLatestReleaseUseCase: getLatestReleaseUseCase,
      downloadApkUseCase: downloadApkUseCase,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(createTestApp(cubit));
    unawaited(cubit.loadLatestRelease());
    await tester.pump();

    expect(find.text(AppStrings.loadingReleaseTitle), findsOneWidget);

    completer.complete(const ApiSuccess<AppRelease?>(null));
    await tester.pumpAndSettle();
  });

  testWidgets('hides download button when no release is available',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => getLatestReleaseUseCase())
        .thenAnswer((_) async => const ApiSuccess<AppRelease?>(null));

    final cubit = ReleaseCubit(
      getLatestReleaseUseCase: getLatestReleaseUseCase,
      downloadApkUseCase: downloadApkUseCase,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(createTestApp(cubit));
    await cubit.loadLatestRelease();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.emptyReleaseTitle), findsOneWidget);
    expect(find.text(AppStrings.downloadNowCta), findsNothing);
  });

  testWidgets('shows friendly error state and retries on tap', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    var attempts = 0;
    when(() => getLatestReleaseUseCase()).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) {
        return const ApiFailure<AppRelease?>(NetworkFailure());
      }
      return ApiSuccess<AppRelease?>(sampleRelease);
    });

    final cubit = ReleaseCubit(
      getLatestReleaseUseCase: getLatestReleaseUseCase,
      downloadApkUseCase: downloadApkUseCase,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(createTestApp(cubit));
    await cubit.loadLatestRelease();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.networkErrorMessage), findsOneWidget);
    expect(find.text(AppStrings.downloadNowCta), findsNothing);

    await tester.ensureVisible(find.text(AppStrings.retryButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.retryButton));
    await tester.pumpAndSettle();

    expect(find.text('2.4.1'), findsOneWidget);
    expect(find.text(AppStrings.downloadNowCta), findsOneWidget);
  });
}
