import 'package:get_it/get_it.dart';

import '../../core/api/backend_api_client.dart';
import '../../core/cache/snapshot_store.dart';
import 'data/accounts_remote_data_source.dart';
import 'data/accounts_repository_impl.dart';
import 'domain/accounts.dart';
import 'domain/accounts_repository.dart';
import 'domain/accounts_usecases.dart';
import 'presentation/cubit/accounts_cubits.dart';
import 'presentation/cubit/export_cubit.dart';

void registerAccounts(GetIt getIt) {
  getIt.registerLazySingleton<AccountsRepository>(
      () => AccountsRepositoryImpl(AccountsRemoteDataSource(getIt<BackendApiClient>()), getIt<SnapshotStore>()));
  registerAccountsUseCases(getIt);
}

/// Everything above the repository; tests register their own repository first.
void registerAccountsUseCases(GetIt getIt) => getIt
  ..registerLazySingleton(() => GetBooks(getIt()))
  ..registerLazySingleton(() => StartBooks(getIt()))
  ..registerLazySingleton(() => GetStatements(getIt()))
  ..registerLazySingleton(() => GetLedger(getIt()))
  ..registerLazySingleton(() => GetAccounts(getIt()))
  ..registerLazySingleton(() => GetJournal(getIt()))
  ..registerLazySingleton(() => GetWholeJournal(getIt()))
  ..registerLazySingleton(() => GetEntry(getIt()))
  ..registerLazySingleton(() => GetDocument(getIt()))
  ..registerLazySingleton(() => GetChecks(getIt()))
  ..registerLazySingleton(() => CloseMonth(getIt()))
  ..registerLazySingleton(() => ReopenMonth(getIt()))
  ..registerLazySingleton(() => GetForAccountant(getIt(), getIt()))
  ..registerFactory(() => BooksCubit(getIt(), getIt(), getIt(), getIt(), getIt()))
  ..registerFactoryParam<StatementsCubit, Books, Span?>(
      (Books books, Span? first) => StatementsCubit(getIt(), getIt(), books, first))
  ..registerFactoryParam<LedgerCubit, String, Span>(
      (String code, Span span) => LedgerCubit(getIt(), getIt(), code, span))
  ..registerFactoryParam<JournalCubit, Span, void>(
      (Span span, _) => JournalCubit(getIt(), getIt(), getIt(), getIt(), span))
  ..registerFactoryParam<ChecksCubit, DateTime, void>((DateTime to, _) => ChecksCubit(getIt(), getIt(), to))
  ..registerFactory(() => ExportCubit(getIt(), getIt(), getIt(), getIt()));
