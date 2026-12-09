import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_session_provider.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/auth_models.dart';
import '../../orientation/data/orientation_repository.dart';
import '../../orientation/domain/orientation_models.dart';
import '../domain/dashboard_data.dart';

final dashboardDataProvider = FutureProvider.autoDispose<DashboardData>((ref) async {
  final sessionUser = ref.read(authSessionProvider).user;
  final orientationRepo = ref.watch(orientationRepositoryProvider);
  final authRepo = ref.watch(authRepositoryProvider);

  AuthUser? user = sessionUser;
  if (user == null) {
    try {
      user = await authRepo.fetchMe();
    } catch (_) {
      user = null;
    }
  }

  final results = await Future.wait<dynamic>([
    orientationRepo.fetchProfile(),
    orientationRepo.fetchSessions(),
  ]);

  final profile = results[0] as StudentProfileData;
  final sessions = results[1] as List<OrientationSessionResult>;

  return DashboardData(
    user: user,
    profile: profile,
    latestSession: sessions.isNotEmpty ? sessions.first : null,
    sessionsCount: sessions.length,
  );
});
