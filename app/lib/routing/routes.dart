/// Rotas nomeadas centralizadas do Listua (`go_router` + `PathUrlStrategy`).
abstract final class Routes {
  static const login = '/login';
  static const lists = '/listas';
  static const market = '/mercado';
  static const history = '/historico';
  static const profile = '/perfil';

  static String listDetail(String id) => '/lista/$id';
  static String invite(String code) => '/convite/$code';
}
