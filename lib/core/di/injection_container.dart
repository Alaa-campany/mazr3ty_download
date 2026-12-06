import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/app_download/data/datasources/release_remote_data_source.dart';
import '../../features/app_download/data/repositories/release_repository_impl.dart';
import '../../features/app_download/domain/repositories/release_repository.dart';
import '../../features/app_download/domain/usecases/download_apk_use_case.dart';
import '../../features/app_download/domain/usecases/get_latest_release_use_case.dart';
import '../../features/app_download/presentation/cubit/release_cubit.dart';
import '../config/app_config.dart';
import '../services/file_download_service.dart';

final GetIt sl = GetIt.instance;

/// Registers application dependencies in the single `get_it` container.
Future<void> configureDependencies({
  AppConfig? config,
  SupabaseClient? supabaseClient,
  FileDownloadService? fileDownloadService,
}) async {
  await sl.reset();

  final resolvedConfig = config ?? AppConfig.fromEnvironment();
  sl.registerSingleton<AppConfig>(resolvedConfig);

  sl.registerLazySingleton<FileDownloadService>(
    () => fileDownloadService ?? const WebFileDownloadService(),
  );

  SupabaseClient? resolvedClient = supabaseClient;
  if (resolvedClient == null && resolvedConfig.isConfigured) {
    await Supabase.initialize(
      url: resolvedConfig.supabaseUrl,
      publishableKey: resolvedConfig.supabasePublishableKey,
    );
    resolvedClient = Supabase.instance.client;
  }

  if (resolvedClient != null) {
    sl.registerLazySingleton<ReleaseRemoteDataSource>(
      () => SupabaseReleaseRemoteDataSource(
        client: resolvedClient!,
        config: resolvedConfig,
      ),
    );
  }

  sl.registerLazySingleton<ReleaseRepository>(
    () => ReleaseRepositoryImpl(
      remoteDataSource:
          sl.isRegistered<ReleaseRemoteDataSource>()
              ? sl<ReleaseRemoteDataSource>()
              : null,
      config: sl<AppConfig>(),
      fileDownloadService: sl<FileDownloadService>(),
    ),
  );

  sl.registerLazySingleton<GetLatestReleaseUseCase>(
    () => GetLatestReleaseUseCase(sl<ReleaseRepository>()),
  );
  sl.registerLazySingleton<DownloadApkUseCase>(
    () => DownloadApkUseCase(sl<ReleaseRepository>()),
  );

  sl.registerFactory<ReleaseCubit>(
    () => ReleaseCubit(
      getLatestReleaseUseCase: sl<GetLatestReleaseUseCase>(),
      downloadApkUseCase: sl<DownloadApkUseCase>(),
    ),
  );
}
