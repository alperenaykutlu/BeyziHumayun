enum SplashPhase {
  initial,
  initializing,
  loadingFirebase,
  loadingDatabase,
  checkingAuthentication,
  loadingPlayerData,
  syncingData,
  completed,
  error,
}

enum StartupDestination {
  onboarding('/onboarding'),
  authentication('/authentication'),
  profileSetup('/profile-setup'),
  ageSelection('/age-selection'),
  dataPreparation('/data-preparation'),
  home('/home'),
  maintenance('/maintenance'),
  forceUpdate('/force-update');

  const StartupDestination(this.location);

  final String location;
}

final class SplashState {
  const SplashState({
    this.phase = SplashPhase.initial,
    this.statusText = 'Oyunun hazırlanıyor…',
    this.destination,
    this.errorMessage,
  });

  final SplashPhase phase;
  final String statusText;
  final StartupDestination? destination;
  final String? errorMessage;

  bool get isLoading =>
      phase != SplashPhase.error && phase != SplashPhase.completed;

  SplashState copyWith({
    SplashPhase? phase,
    String? statusText,
    StartupDestination? destination,
    String? errorMessage,
  }) =>
      SplashState(
        phase: phase ?? this.phase,
        statusText: statusText ?? this.statusText,
        destination: destination ?? this.destination,
        errorMessage: errorMessage,
      );
}
