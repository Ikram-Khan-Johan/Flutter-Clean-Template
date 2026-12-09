/// Names of the two `Dio` clients registered in `NetworkModule`.
///
/// A Retrofit data source picks one with
/// `@Named(DioClientType.authenticated)` or
/// `@Named(DioClientType.unauthenticated)`.
abstract final class DioClientType {
  static const unauthenticated = 'unauthenticated';
  static const authenticated = 'authenticated';
}
