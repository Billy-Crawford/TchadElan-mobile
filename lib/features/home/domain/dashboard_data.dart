import '../../auth/domain/auth_models.dart';
import '../../orientation/domain/orientation_models.dart';

class DashboardData {
  const DashboardData({
    required this.user,
    required this.profile,
    required this.latestSession,
    required this.sessionsCount,
  });

  final AuthUser? user;
  final StudentProfileData profile;
  final OrientationSessionResult? latestSession;
  final int sessionsCount;
}
