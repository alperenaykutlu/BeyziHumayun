import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/onboarding_local_repository.dart';
import '../../domain/onboarding_repository.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingLocalRepository(),
);
