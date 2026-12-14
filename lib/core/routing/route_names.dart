abstract final class Routes {
  // Tabs (bottom navigation on phones, side rail on wide screens).
  static const discover = '/discover';
  static const explore = '/explore';
  static const profile = '/profile';

  static String category(String id) => '$explore/category/$id';

  /// An Explore section as a full list (`featured`, `trending`, …).
  static String exploreSection(String wire) => '$explore/$wire';

  static const search = '/search';
  static const saved = '/saved';
  static const quizzes = '/quizzes';

  static String article(String id) => '/article/$id';
  static String quiz(String id) => '/quiz/$id';

  static const login = '/login';
  static const account = '/account';
  static const about = '/about';

  static const settings = '/settings';
  static String settingsPage(String page) => '$settings/$page';

  /// Editorial and legal pages: editorial-policy, sources-policy, copyright,
  /// privacy, terms.
  static String legal(String page) => '/legal/$page';

  static const profiles = '/profiles';
  static const familyReport = '/family-report';
  static const pictures = '/pictures';

  /// Dated articles in order; `?article=<id>` scrolls to one.
  static const timeline = '/timeline';

  /// Places on a world map; `?article=<id>` selects one.
  static const map = '/map';

  /// How an article connects to others.
  static String connections(String articleId) => '/connections/${Uri.encodeComponent(articleId)}';

  static String timelineAt(String articleId) => '$timeline?article=${Uri.encodeQueryComponent(articleId)}';
  static String mapAt(String articleId) => '$map?article=${Uri.encodeQueryComponent(articleId)}';
  static String picture(String articleId) => '$pictures/$articleId';
  static String findIt(String articleId) => '$pictures/$articleId/find';
  static const premium = '/premium';

  /// Web reader only: the family plan with PayPal (the apps never link here).
  static const family = '/family';
  static String premiumFor(String reason) =>
      Uri(path: premium, queryParameters: {'reason': reason}).toString();

  static String path(String id) => '/paths/$id';

  static const collections = '/collections';
  static String collection(String id) => '$collections/$id';

  static const fieldGuides = '/guides';
  static String fieldGuide(String id) => '$fieldGuides/$id';

  /// Login that returns to [from] after sign-in (used by auth redirects).
  static String loginFrom(String from) =>
      Uri(path: login, queryParameters: {'from': from}).toString();
}
