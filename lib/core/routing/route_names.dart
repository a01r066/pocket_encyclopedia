abstract final class Routes {
  static const explore = '/explore';
  static String category(String id) => '$explore/category/$id';

  static const search = '/search';
  static const saved = '/saved';
  static const quizzes = '/quizzes';

  static String article(String id) => '/article/$id';
  static String quiz(String id) => '/quiz/$id';

  static const login = '/login';
  static const account = '/account';

  /// Login that returns to [from] after sign-in (used by auth redirects).
  static String loginFrom(String from) =>
      Uri(path: login, queryParameters: {'from': from}).toString();
}
