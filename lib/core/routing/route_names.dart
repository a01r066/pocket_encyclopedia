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
  static const about = '/about';

  static const profiles = '/profiles';
  static const familyReport = '/family-report';
  static const pictures = '/pictures';
  static String picture(String articleId) => '$pictures/$articleId';
  static String findIt(String articleId) => '$pictures/$articleId/find';
  static const premium = '/premium';
  static String premiumFor(String reason) =>
      Uri(path: premium, queryParameters: {'reason': reason}).toString();

  static String path(String id) => '/paths/$id';

  static const fieldGuides = '/guides';
  static String fieldGuide(String id) => '$fieldGuides/$id';

  /// Login that returns to [from] after sign-in (used by auth redirects).
  static String loginFrom(String from) =>
      Uri(path: login, queryParameters: {'from': from}).toString();
}
