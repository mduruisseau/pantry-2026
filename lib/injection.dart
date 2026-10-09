import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import 'package:pantry/blocs/favorites_cubit.dart';
import 'package:pantry/blocs/search_bloc.dart';
import 'package:pantry/blocs/stock_cubit.dart';
import 'package:pantry/core/api_client.dart';
import 'package:pantry/data/product_repository.dart';

/// Le conteneur de l'application.
///
/// Il n'est lu qu'à deux endroits, les points d'entrée : `main.dart`, qui
/// crée les cubits partagés, et `router.dart`, qui crée le bloc de chaque
/// écran. En dessous, chaque classe reçoit ses dépendances par son
/// constructeur, et ignore l'existence du conteneur.
final GetIt getIt = GetIt.instance;

/// Enregistre toutes les dépendances, une fois, avant `runApp`.
///
/// Écrit à la main : chaque classe ajoutée, chaque constructeur modifié impose
/// de revenir ici. L'ordre des enregistrements est indifférent, aucune
/// instance n'étant créée avant d'être demandée.
void configureDependencies() {
  getIt
    // Un seul client HTTP pour toute l'application : ses intercepteurs et
    // ses délais sont réglés une fois.
    ..registerLazySingleton<Dio>(createDio)
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepository(getIt<Dio>()),
    )
    // Les blocs sont des factory : chaque demande crée une instance neuve.
    // Leur durée de vie appartient au `BlocProvider` qui les demande et qui
    // les ferme, pas au conteneur.
    ..registerFactory<SearchBloc>(
      () => SearchBloc(getIt<ProductRepository>()),
    )
    ..registerFactory<StockCubit>(StockCubit.new)
    ..registerFactory<FavoritesCubit>(FavoritesCubit.new);
}
