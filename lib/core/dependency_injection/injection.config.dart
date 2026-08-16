import 'package:dio/dio.dart' as _i361;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import '../../features/authentication/data/auth_data_source.dart' as _i793;
import '../../features/authentication/domain/auth_repository.dart' as _i835;
import '../../features/authentication/presentation/auth_cubit.dart' as _i852;
import '../../features/course/data/course_data_source.dart' as _i545;
import '../../features/course/domain/course_repository.dart' as _i471;
import '../../features/course/presentation/course_cubit.dart' as _i64;
import '../../features/student/home/student_home_cubit.dart' as _i944;
import '../localization/locale_cubit.dart' as _i960;
import '../network/api_client.dart' as _i557;
import '../network/interceptors.dart' as _i356;
import '../services/biometric_service.dart' as _i374;
import '../services/secure_storage_service.dart' as _i535;
import '../theme/theme_cubit.dart' as _i611;
import 'register_module.dart' as _i291;

extension GetItInjectableX on _i174.GetIt {

  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    final networkModule = _$NetworkModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    gh.factory<_i356.StatusCodeLoggerInterceptor>(
        () => _i356.StatusCodeLoggerInterceptor());
    gh.lazySingleton<_i374.BiometricService>(() => _i374.BiometricService());
    gh.lazySingleton<_i535.SecureStorageService>(
        () => _i535.SecureStorageService());
    gh.lazySingleton<_i361.Dio>(
      () => networkModule.refreshDio,
      instanceName: 'refreshDio',
    );
    gh.factory<_i960.LocaleCubit>(
        () => _i960.LocaleCubit(gh<_i460.SharedPreferences>()));
    gh.factory<_i611.ThemeCubit>(
        () => _i611.ThemeCubit(gh<_i460.SharedPreferences>()));
    gh.factory<_i356.AuthInterceptor>(
        () => _i356.AuthInterceptor(gh<_i535.SecureStorageService>()));
    gh.factory<_i356.TokenRefreshInterceptor>(
        () => _i356.TokenRefreshInterceptor(
              gh<_i535.SecureStorageService>(),
              gh<_i361.Dio>(instanceName: 'refreshDio'),
            ));
    gh.lazySingleton<_i361.Dio>(() => networkModule.getApiClient(
          gh<_i356.AuthInterceptor>(),
          gh<_i356.TokenRefreshInterceptor>(),
          gh<_i356.StatusCodeLoggerInterceptor>(),
        ));
    gh.lazySingleton<_i793.AuthDataSource>(
        () => _i793.AuthDataSource(gh<_i361.Dio>()));
    gh.lazySingleton<_i545.CourseDataSource>(
        () => _i545.CourseDataSource(gh<_i361.Dio>()));
    gh.lazySingleton<_i835.AuthRepository>(() => _i835.AuthRepository(
          gh<_i793.AuthDataSource>(),
          gh<_i535.SecureStorageService>(),
        ));
    gh.lazySingleton<_i471.CourseRepository>(
        () => _i471.CourseRepository(gh<_i545.CourseDataSource>()));
    gh.lazySingleton<_i852.AuthCubit>(() => _i852.AuthCubit(
          gh<_i835.AuthRepository>(),
          gh<_i535.SecureStorageService>(),
        ));
    gh.lazySingleton<_i64.CourseCubit>(
        () => _i64.CourseCubit(gh<_i471.CourseRepository>()));
    gh.factory<_i944.StudentHomeCubit>(
        () => _i944.StudentHomeCubit(gh<_i471.CourseRepository>()));
    return this;
  }
}

class _$RegisterModule extends _i291.RegisterModule {}

class _$NetworkModule extends _i557.NetworkModule {}
