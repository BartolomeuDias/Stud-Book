import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_client.dart';
import '../../features/auth/data/datasources/auth_data_sources.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/auth/presentation/bloc/session_bloc.dart';
import '../../features/clients/data/datasources/client_remote_data_source.dart';
import '../../features/clients/data/repositories/client_repository_impl.dart';
import '../../features/clients/domain/repositories/client_repository.dart';
import '../../features/clients/domain/usecases/get_clients.dart';
import '../../features/compatibility_rules/data/datasources/compatibility_rule_remote_data_source.dart';
import '../../features/compatibility_rules/data/repositories/compatibility_rule_repository_impl.dart';
import '../../features/compatibility_rules/domain/repositories/compatibility_rule_repository.dart';
import '../../features/compatibility_rules/domain/usecases/rule_usecases.dart';
import '../../features/compatibility_rules/presentation/bloc/rules_bloc.dart';
import '../../features/horses/data/datasources/horse_remote_data_source.dart';
import '../../features/horses/data/datasources/placement_remote_data_source.dart';
import '../../features/horses/data/datasources/record_remote_data_source.dart';
import '../../features/horses/data/datasources/stallion_history_remote_data_source.dart';
import '../../features/horses/data/repositories/horse_repository_impl.dart';
import '../../features/horses/data/repositories/placement_repository_impl.dart';
import '../../features/horses/data/repositories/record_repository_impl.dart';
import '../../features/horses/data/repositories/stallion_history_repository_impl.dart';
import '../../features/horses/domain/entities/horse.dart';
import '../../features/horses/domain/repositories/horse_repository.dart';
import '../../features/horses/domain/repositories/placement_repository.dart';
import '../../features/horses/domain/repositories/record_repository.dart';
import '../../features/horses/domain/repositories/stallion_history_repository.dart';
import '../../features/horses/domain/usecases/horse_usecases.dart';
import '../../features/horses/domain/usecases/placement_usecases.dart';
import '../../features/horses/domain/usecases/record_usecases.dart';
import '../../features/horses/domain/usecases/stallion_history_usecases.dart';
import '../../features/horses/presentation/details/bloc/horse_details_bloc.dart';
import '../../features/horses/presentation/details/bloc/placements_bloc.dart';
import '../../features/horses/presentation/details/bloc/records_bloc.dart';
import '../../features/horses/presentation/details/bloc/stallion_history_bloc.dart';
import '../../features/horses/presentation/form/bloc/horse_form_bloc.dart';
import '../../features/horses/presentation/registry/bloc/registry_bloc.dart';
import '../../features/integrations/data/datasources/integration_remote_data_source.dart';
import '../../features/integrations/data/repositories/integration_repository_impl.dart';
import '../../features/integrations/domain/repositories/integration_repository.dart';
import '../../features/integrations/domain/usecases/integration_usecases.dart';
import '../../features/integrations/presentation/bloc/integrations_bloc.dart';
import '../../features/movements/data/datasources/movement_remote_data_source.dart';
import '../../features/movements/data/repositories/movement_repository_impl.dart';
import '../../features/movements/domain/repositories/movement_repository.dart';
import '../../features/movements/domain/usecases/get_movement_report.dart';
import '../../features/breeding_requests/data/datasources/breeding_request_remote_data_source.dart';
import '../../features/breeding_requests/data/repositories/breeding_request_repository_impl.dart';
import '../../features/breeding_requests/domain/repositories/breeding_request_repository.dart';
import '../../features/breeding_requests/domain/usecases/breeding_request_usecases.dart';
import '../../features/breeding_requests/presentation/bloc/my_requests_bloc.dart';
import '../../features/breeding_requests/presentation/bloc/staff_requests_bloc.dart';
import '../../features/movements/presentation/bloc/movements_bloc.dart';
import '../../features/pair_check/data/datasources/pair_check_remote_data_source.dart';
import '../../features/pair_check/data/repositories/pair_check_repository_impl.dart';
import '../../features/pair_check/domain/repositories/pair_check_repository.dart';
import '../../features/pair_check/domain/usecases/check_pair.dart';
import '../../features/pair_check/presentation/bloc/pair_check_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  final preferences = await SharedPreferences.getInstance();

  sl
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerLazySingleton<ApiClient>(ApiClient.create)
    ..registerLazySingleton(() => AuthRemoteDataSource(sl()))
    ..registerLazySingleton(() => AuthLocalDataSource(sl()))
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl(), sl()))
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => RestoreSessionUseCase(sl()))
    ..registerLazySingleton(() => LogoutUseCase(sl()))
    ..registerLazySingleton(() => ClientRemoteDataSource(sl()))
    ..registerLazySingleton<ClientRepository>(() => ClientRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetClientsUseCase(sl()))
    ..registerLazySingleton(() => HorseRemoteDataSource(sl()))
    ..registerLazySingleton<HorseRepository>(() => HorseRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetRegistryUseCase(sl()))
    ..registerLazySingleton(() => GetHorseUseCase(sl()))
    ..registerLazySingleton(() => SaveHorseUseCase(sl()))
    ..registerLazySingleton(() => RemoveHorseUseCase(sl()))
    ..registerLazySingleton(() => UploadHorseImageUseCase(sl()))
    ..registerLazySingleton(() => PlacementRemoteDataSource(sl()))
    ..registerLazySingleton<PlacementRepository>(() => PlacementRepositoryImpl(sl()))
    ..registerLazySingleton(() => LoadPlacementBoardUseCase(sl()))
    ..registerLazySingleton(() => RegisterArrivalUseCase(sl()))
    ..registerLazySingleton(() => RegisterDepartureUseCase(sl()))
    ..registerLazySingleton(() => RecordRemoteDataSource(sl()))
    ..registerLazySingleton<RecordRepository>(() => RecordRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetRecordsUseCase(sl()))
    ..registerLazySingleton(() => CreateRecordUseCase(sl()))
    ..registerLazySingleton(() => StallionHistoryRemoteDataSource(sl()))
    ..registerLazySingleton<StallionHistoryRepository>(() => StallionHistoryRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetStallionHistoryUseCase(sl()))
    ..registerLazySingleton(() => IntegrationRemoteDataSource(sl()))
    ..registerLazySingleton<IntegrationRepository>(() => IntegrationRepositoryImpl(sl()))
    ..registerLazySingleton(() => PayUseCase(sl()))
    ..registerLazySingleton(() => NotifyUseCase(sl()))
    ..registerLazySingleton(() => BreedAssociationUseCase(sl()))
    ..registerLazySingleton(() => SemenDeliveryUseCase(sl()))
    ..registerLazySingleton(() => GetNoticesUseCase(sl()))
    ..registerLazySingleton(() => GetStubLogUseCase(sl()))
    ..registerLazySingleton(() => DownloadSampleCertificateUseCase(sl()))
    ..registerLazySingleton(() => MovementRemoteDataSource(sl()))
    ..registerLazySingleton<MovementRepository>(() => MovementRepositoryImpl(sl()))
    ..registerLazySingleton(() => GetMovementReportUseCase(sl()))
    ..registerFactoryParam<RegistryBloc, HorseCategory?, void>(
      (category, _) => RegistryBloc(sl(), initialCategory: category),
    )
    ..registerFactoryParam<HorseDetailsBloc, int, void>(
      (id, _) =>
          HorseDetailsBloc(horseId: id, getHorse: sl(), removeHorse: sl(), uploadImage: sl()),
    )
    ..registerFactoryParam<PlacementsBloc, int, void>(
      (id, _) => PlacementsBloc(
        horseId: id,
        loadBoard: sl(),
        registerArrival: sl(),
        registerDeparture: sl(),
      ),
    )
    ..registerFactoryParam<RecordsBloc, int, void>(
      (id, _) => RecordsBloc(horseId: id, getRecords: sl(), createRecord: sl()),
    )
    ..registerFactoryParam<StallionHistoryBloc, int, void>(
      (id, _) => StallionHistoryBloc(horseId: id, getHistory: sl()),
    )
    ..registerFactory(
      () => IntegrationsBloc(
        getClients: sl(),
        getRegistry: sl(),
        pay: sl(),
        notify: sl(),
        breed: sl(),
        semen: sl(),
        notices: sl(),
        log: sl(),
      ),
    )
    ..registerFactory(() => MovementsBloc(sl()))
    ..registerLazySingleton(() => PairCheckRemoteDataSource(sl()))
    ..registerLazySingleton<PairCheckRepository>(() => PairCheckRepositoryImpl(sl()))
    ..registerLazySingleton(() => CheckPairUseCase(sl()))
    ..registerFactory(() => PairCheckBloc(registry: sl(), check: sl()))
    ..registerLazySingleton(() => BreedingRequestRemoteDataSource(sl()))
    ..registerLazySingleton<BreedingRequestRepository>(() => BreedingRequestRepositoryImpl(sl()))
    ..registerLazySingleton(() => ListBreedingRequestsUseCase(sl()))
    ..registerLazySingleton(() => CreateBreedingRequestUseCase(sl()))
    ..registerLazySingleton(() => AcceptBreedingRequestUseCase(sl()))
    ..registerLazySingleton(() => RejectBreedingRequestUseCase(sl()))
    ..registerFactory(() => StaffRequestsBloc(list: sl(), check: sl(), accept: sl(), reject: sl()))
    ..registerFactory(() => MyRequestsBloc(clients: sl(), registry: sl(), list: sl(), create: sl()))
    ..registerFactoryParam<HorseFormBloc, int?, void>(
      (id, _) => HorseFormBloc(
        horseId: id,
        getHorse: sl(),
        getRegistry: sl(),
        getClients: sl(),
        saveHorse: sl(),
      ),
    )
    ..registerLazySingleton(() => CompatibilityRuleRemoteDataSource(sl()))
    ..registerLazySingleton<CompatibilityRuleRepository>(
      () => CompatibilityRuleRepositoryImpl(sl()),
    )
    ..registerLazySingleton(() => GetRulesUseCase(sl()))
    ..registerLazySingleton(() => UpdateRuleUseCase(sl()))
    ..registerFactory(() => RulesBloc(getRules: sl(), updateRule: sl()));

  final restored = await sl<RestoreSessionUseCase>()();
  sl.registerLazySingleton(() => SessionBloc(login: sl(), logout: sl(), initialSession: restored));
}
