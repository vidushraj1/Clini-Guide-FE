class AppConstants {
  static const String _nodeBaseUrl = "http://172.20.10.2:3000";

  static const String baseUrl = "$_nodeBaseUrl/api";
  static const String loginUrl = "$baseUrl/auth/login";
  static const String registerUrl = "$baseUrl/auth/register";
  static const String profileUrl = "$baseUrl/users/me";

  static const String chatSendUrl = "$baseUrl/chat/send";
  static const String getSingleSessionUrl = "$baseUrl/chat/session";
  static String getSessionByIdUrl(String sessionId) => "$baseUrl/chat/session/$sessionId";

  static const String submitFeedbackUrl = "$baseUrl/feedback";
  static const String tokenKey = 'auth_token_med_mvp_v1';
  static const String userIdKey = 'user_id_med_mvp_v1';
  static const String userRoleKey = 'user_role_med_mvp_v1';

  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration aiTimeout = Duration(seconds: 200000);
}