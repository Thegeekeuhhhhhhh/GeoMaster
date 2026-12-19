/// The accounts of other sites that can open a GeoMaster account. Neon Auth
/// uses the names of these values.
enum SignInProvider {
  google('Google'),
  github('GitHub'),
  discord('Discord');

  final String label;
  const SignInProvider(this.label);
}
