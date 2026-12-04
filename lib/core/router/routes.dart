/// Every path of the application.
///
/// Navigation always goes through these constants
/// (`context.go(Routes.spot(id))`): no path is written by hand elsewhere.
abstract final class Routes {
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const feed = '/feed';
  static const map = '/map';
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const settings = '/settings';
  static const spotNew = '/spot/new';
  static const spotPattern = '/spot/:id';

  /// Relative segments of the sub-routes of [spotPattern].
  static const spotEditSegment = 'edit';
  static const spotGallerySegment = 'gallery';

  static String spot(String id) => '/spot/$id';
  static String spotEdit(String id) => '/spot/$id/$spotEditSegment';
  static String spotGallery(String id, int index) =>
      '/spot/$id/$spotGallerySegment?i=$index';

  /// Routes accessibles sans être connecté.
  static const public = {login, register, forgotPassword};
}
