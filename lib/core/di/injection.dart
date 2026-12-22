import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user.dart';
import '../../features/auth/domain/usecases/is_logged_in.dart';
import '../../features/auth/domain/usecases/login.dart';
import '../../features/auth/domain/usecases/logout.dart';
import '../../features/auth/domain/usecases/register.dart';
import '../../features/auth/domain/usecases/social_login.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/community/data/repositories/community_repository_impl.dart';
import '../../features/community/domain/repositories/community_repository.dart';
import '../../features/onboarding/data/datasources/onboarding_local_data_source.dart';
import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/domain/usecases/check_onboarding_status.dart';
import '../../features/onboarding/domain/usecases/complete_onboarding.dart';
import '../../features/onboarding/domain/usecases/get_onboarding_pages.dart';
import '../../features/onboarding/presentation/bloc/onboarding_bloc.dart';
import '../../features/splash/presentation/cubit/splash_cubit.dart';
import '../../features/wallet/data/datasources/wallet_remote_data_source.dart';
import '../../features/wallet/data/repositories/wallet_repository_impl.dart';
import '../../features/wallet/domain/repositories/wallet_repository.dart';
import '../network/api_client.dart';
import '../network/api_config.dart';
import '../network/token_storage.dart';

/// Global service locator.
final sl = GetIt.instance;

/// Registers every dependency. Call once in `main()` before `runApp`.
///
/// Order: external -> network -> data sources -> repositories -> use cases ->
/// blocs. Blocs are factories (a fresh instance per screen); everything else
/// is a lazy singleton.
Future<void> initDependencies() async {
  // External
  final prefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => prefs);

  _initNetwork();
  _initAuth();
  _initCommunity();
  _initWallet();
  _initOnboarding();
  _initSplash();
}

void _initNetwork() {
  sl
    ..registerLazySingleton<http.Client>(http.Client.new)
    ..registerLazySingleton<TokenStorage>(() => TokenStorageImpl(sl()))
    ..registerLazySingleton<ApiClient>(
      () => ApiClient(
        httpClient: sl(),
        baseUrl: ApiConfig.baseUrl,
        tokenProvider: () => sl<TokenStorage>().getAccessToken(),
      ),
    );
}

void _initAuth() {
  sl
    // Data sources
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    // Repositories
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl(), sl()),
    )
    // Use cases
    ..registerLazySingleton(() => Login(sl()))
    ..registerLazySingleton(() => Register(sl()))
    ..registerLazySingleton(() => SocialLogin(sl()))
    ..registerLazySingleton(() => Logout(sl()))
    ..registerLazySingleton(() => GetCurrentUser(sl()))
    ..registerLazySingleton(() => IsLoggedIn(sl()))
    // Bloc
    ..registerFactory(
      () => AuthBloc(
        login: sl(),
        register: sl(),
        socialLogin: sl(),
        logout: sl(),
      ),
    );
}

void _initCommunity() {
  sl.registerLazySingleton<CommunityRepository>(
    () => const CommunityRepositoryImpl(),
  );
}

void _initWallet() {
  sl
    ..registerLazySingleton<WalletRemoteDataSource>(
      () => WalletRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<WalletRepository>(
      () => WalletRepositoryImpl(sl()),
    );
}

void _initOnboarding() {
  sl
    // Data sources
    ..registerLazySingleton<OnboardingLocalDataSource>(
      () => OnboardingLocalDataSourceImpl(sl()),
    )
    // Repositories
    ..registerLazySingleton<OnboardingRepository>(
      () => OnboardingRepositoryImpl(sl()),
    )
    // Use cases
    ..registerLazySingleton(() => GetOnboardingPages(sl()))
    ..registerLazySingleton(() => CompleteOnboarding(sl()))
    ..registerLazySingleton(() => CheckOnboardingStatus(sl()))
    // Bloc
    ..registerFactory(
      () => OnboardingBloc(
        getOnboardingPages: sl(),
        completeOnboarding: sl(),
      ),
    );
}

void _initSplash() {
  sl.registerFactory(
    () => SplashCubit(
      checkOnboardingStatus: sl(),
      isLoggedIn: sl(),
    ),
  );
}
