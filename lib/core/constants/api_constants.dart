class ApiConstants {
  // Base URLs (Configured for ASP.NET Core API on port 7000)
  static const String baseUrl = 'http://10.203.6.132:7000/api';
  static const String lanBaseUrl = 'http://10.203.6.132:7000/api';
  static const String emulatorBaseUrl = 'http://10.0.2.2:7000/api';

  static const List<String> candidateUrls = [
    lanBaseUrl,
    baseUrl,
    emulatorBaseUrl,
  ];

  // Auth Endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Donations Endpoints
  static const String donations = '/donations';
  static const String myDonations = '/donations/my-donations';
  static const String donationImages = '/donationimages';

  // Requests Endpoints
  static const String requests = '/requests';
  static const String myRequests = '/requests/my-requests';
  static const String donationRequests = '/requests/donation';

  // Notifications Endpoints
  static const String notifications = '/notifications';
  static const String notificationsUnreadCount = '/notifications/unread-count';
  static const String notificationsMarkAllRead = '/notifications/mark-all-read';

  // Charity Endpoints
  static const String charities = '/charities';
  static const String charityProfile = '/charities/profile';
  static const String families = '/families';
  static const String distribute = '/charities/distribute';

  // Chat Endpoints
  static const String chatSend = '/chat/send';
  static const String chatRequest = '/chat/request';
  static const String chatOpenViewOnce = '/chat/open-view-once';
  static const String chatConversations = '/chat/conversations';
  static const String chatUnreadCount = '/chat/unread-count';

  // Admin Endpoints
  static const String adminStats = '/admin/statistics';
  static const String adminUsers = '/users';
  static const String adminDonations = '/admin/donations';

  // Timeout settings
  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 8);
}
