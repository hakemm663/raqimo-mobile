import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

import '../../core/api/backend_api_client.dart';
import '../workspace/domain/usecases/workspace_usecases.dart';
import 'data/datasources/crm_remote_data_source.dart';
import 'data/repositories/crm_repository_impl.dart';
import 'data/repositories/company_repository_impl.dart';
import 'data/repositories/consent_repository_impl.dart';
import 'domain/repositories/company_repository.dart';
import 'domain/repositories/consent_repository.dart';
import 'domain/repositories/crm_repository.dart';
import 'domain/usecases/company_usecases.dart';
import 'domain/usecases/consent_usecases.dart';
import 'domain/usecases/crm_usecases.dart';
import 'presentation/cubit/company_cubits.dart';
import 'presentation/cubit/consent_cubit.dart';
import 'presentation/cubit/crm_cubits.dart';

void registerCrm(GetIt getIt) {
  getIt.registerLazySingleton<CrmRepository>(() => CrmRepositoryImpl(
      CrmRemoteDataSource(getIt<BackendApiClient>(), userId: () => getIt<SupabaseClient>().auth.currentUser?.id)));
  getIt.registerLazySingleton<CompanyRepository>(() => CompanyRepositoryImpl(getIt<BackendApiClient>()));
  getIt.registerLazySingleton<ConsentRepository>(() => ConsentRepositoryImpl(getIt<BackendApiClient>()));
  registerCrmUseCases(getIt);
}

/// Everything above the repository; tests register their own repository first.
void registerCrmUseCases(GetIt getIt) {
  CrmRepository repo() => getIt<CrmRepository>();
  ConsentRepository consents() => getIt<ConsentRepository>();
  CompanyRepository companies() => getIt<CompanyRepository>();
  getIt
    ..registerLazySingleton(() => GetDeals(repo()))
    ..registerLazySingleton(() => GetDeal(repo()))
    ..registerLazySingleton(() => SaveDeal(repo()))
    ..registerLazySingleton(() => MoveDeal(repo()))
    ..registerLazySingleton(() => InvoiceDeal(repo()))
    ..registerLazySingleton(() => DeleteDeal(repo()))
    ..registerLazySingleton(() => GetCrmHistory(repo()))
    ..registerLazySingleton(() => GetFollowUps(repo()))
    ..registerLazySingleton(() => AddCrmActivity(repo()))
    ..registerLazySingleton(() => SetActivityDone(repo()))
    ..registerLazySingleton(() => RescheduleActivity(repo()))
    ..registerLazySingleton(() => GetContacts(repo()))
    ..registerLazySingleton(() => GetContact(repo()))
    ..registerLazySingleton(() => SaveLead(repo()))
    ..registerLazySingleton(() => SetLeadStatus(repo()))
    ..registerLazySingleton(() => QualifyLead(repo()))
    ..registerLazySingleton(() => GetCrmPeople(repo()))
    ..registerLazySingleton(() => GetSalesOverview(repo()))
    ..registerLazySingleton(() => GetCompanies(companies()))
    ..registerLazySingleton(() => GetCompany(companies()))
    ..registerLazySingleton(() => SaveCompany(companies()))
    ..registerLazySingleton(() => DeleteCompany(companies()))
    ..registerLazySingleton(() => AddPersonToCompany(companies()))
    ..registerLazySingleton(() => GetConsents(consents()))
    ..registerLazySingleton(() => SaveConsent(consents()))
    ..registerFactoryParam<ConsentCubit, String, void>(
        (String id, _) => ConsentCubit(getIt<GetConsents>(), getIt<SaveConsent>(), getIt<GetWorkspaceAccess>(), id))
    ..registerFactory(() => CompaniesCubit(getIt<GetCompanies>(), getIt<GetWorkspaceAccess>()))
    ..registerFactoryParam<CompanyCubit, String, void>(
        (String id, _) => CompanyCubit(getIt<GetCompany>(), getIt<GetWorkspaceAccess>(), id))
    ..registerFactory(() => DealsCubit(getIt<GetDeals>(), getIt<GetWorkspaceAccess>()))
    ..registerFactory(() => LeadsCubit(getIt<GetContacts>(), getIt<GetWorkspaceAccess>()))
    ..registerFactory(() => FollowUpsCubit(getIt<GetFollowUps>(), getIt<GetWorkspaceAccess>()))
    ..registerFactoryParam<DealCubit, String, void>((String id, _) =>
        DealCubit(getIt<GetDeal>(), getIt<GetCrmHistory>(), getIt<GetCrmPeople>(), getIt<GetWorkspaceAccess>(), id))
    ..registerFactoryParam<ContactCubit, String, void>((String id, _) => ContactCubit(
        getIt<GetContact>(), getIt<GetCrmHistory>(), getIt<GetCrmPeople>(), getIt<GetWorkspaceAccess>(), id));
}
