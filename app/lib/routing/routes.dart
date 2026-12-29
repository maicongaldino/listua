/// Rotas nomeadas centralizadas do Listua (padrão routing/routes.dart).
abstract final class Routes {
  static const home = '/';
  static const market = '/market';
  static const history = '/history';
  static const profile = '/profile';
  static String listDetail(String id) => '/lists/$id';
}
