abstract interface class OnboardingRepository {
  Future<({bool completed, int scene})> read();
  Future<void> saveScene(int scene);
  Future<void> complete();
}
