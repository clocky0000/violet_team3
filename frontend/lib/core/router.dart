import 'package:flutter/material.dart';
import 'widgets/swipe_back_region.dart';

import '../features/customer/question_booking/question_booking_screen.dart';
import '../features/customer/customer_screen.dart';
import '../features/customer/reservation_detail/reservation_detail_screen.dart';
import '../features/customer/time_booking/time_booking_screen.dart';
import '../features/seller/account_info/seller_account_info_screen.dart';
import '../features/seller/application_detail/seller_application_detail_screen.dart';
import '../features/seller/applications/seller_applications_api.dart';
import '../features/seller/applications/seller_applications_screen.dart';
import '../features/seller/available_time_settings/seller_available_time_settings_screen.dart';
import '../features/seller/cancel_request_detail/seller_cancel_request_detail_screen.dart';
import '../features/seller/channel_settings/seller_channel_settings_screen.dart';
import '../features/seller/consult_detail/seller_consult_detail_screen.dart';
import '../features/seller/login/seller_login_screen.dart';
import '../features/seller/management/seller_management_screen.dart';
import '../features/seller/notice_management/seller_notice_management_screen.dart';
import '../features/seller/policy_settings/seller_policy_settings_screen.dart';
import '../features/seller/product_management/seller_product_management_screen.dart';
import '../features/seller/profile_settings/seller_profile_settings_screen.dart';
import '../features/seller/question_detail/seller_question_detail_screen.dart';
import '../features/seller/seller_api.dart';
import '../features/seller/seller_screen.dart';
import '../features/seller/signup/seller_signup_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const customer = '/customer';
  static const customerTimeBooking = '/customer/time-booking';
  static const customerQuestionBooking = '/customer/question-booking';
  static const customerReservationDetail = '/customer/reservation-detail';
  static const seller = '/seller';
  static const sellerApplications = '/seller/applications';
  static const sellerApplicationDetail = '/seller/application-detail';
  static const sellerManagement = '/seller/management';
  static const sellerAccountInfo = '/seller/account-info';
  static const sellerProfileSettings = '/seller/profile-settings';
  static const sellerChannelSettings = '/seller/channel-settings';
  static const sellerProductManagement = '/seller/product-management';
  static const sellerNoticeManagement = '/seller/notice-management';
  static const sellerPolicySettings = '/seller/policy-settings';
  static const sellerAvailableTimeSettings = '/seller/available-time-settings';
  static const sellerCancelRequestDetail = '/seller/cancel-request-detail';
  static const sellerDashboard = '/seller/dashboard';
  static const sellerConsultDetail = '/seller/consult-detail';
  static const sellerQuestionDetail = '/seller/question-detail';
  static const sellerSignup = '/seller/signup';

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    final builder = routes[settings.name];
    if (builder == null) return null;
    if (settings.name == seller ||
        settings.name?.startsWith('/seller/') == true) {
      return PageRouteBuilder<dynamic>(
        settings: settings,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, animation, secondaryAnimation) =>
            SwipeBackRegion(child: builder(context)),
      );
    }
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (context) => SwipeBackRegion(child: builder(context)),
    );
  }

  static Map<String, WidgetBuilder> get routes => {
    customer: (_) => const CustomerScreen(),
    customerTimeBooking: (_) => const TimeBookingScreen(),
    customerQuestionBooking: (_) => const QuestionBookingScreen(),
    customerReservationDetail: (_) => const ReservationDetailScreen(),
    seller: (_) => const SellerLoginScreen(),
    sellerApplications: (_) => const SellerApplicationsScreen(),
    sellerApplicationDetail: (context) => SellerApplicationDetailScreen(
      application:
          ModalRoute.of(context)?.settings.arguments as SellerApplication?,
    ),
    sellerManagement: (_) => const SellerManagementScreen(),
    sellerAccountInfo: (_) => const SellerAccountInfoScreen(),
    sellerProfileSettings: (_) => const SellerProfileSettingsScreen(),
    sellerChannelSettings: (_) => const SellerChannelSettingsScreen(),
    sellerProductManagement: (_) => const SellerProductManagementScreen(),
    sellerNoticeManagement: (_) => const SellerNoticeManagementScreen(),
    sellerPolicySettings: (_) => const SellerPolicySettingsScreen(),
    sellerAvailableTimeSettings: (_) =>
        const SellerAvailableTimeSettingsScreen(),
    sellerCancelRequestDetail: (context) => SellerCancelRequestDetailScreen(
      request: ModalRoute.of(context)?.settings.arguments,
    ),
    sellerDashboard: (_) => const SellerScreen(),
    sellerConsultDetail: (context) => SellerConsultDetailScreen(
      booking:
          ModalRoute.of(context)?.settings.arguments as SellerScheduleBooking?,
    ),
    sellerQuestionDetail: (context) => SellerQuestionDetailScreen(
      application:
          ModalRoute.of(context)?.settings.arguments
              as SellerQuestionApplication?,
    ),
    sellerSignup: (_) => const SellerSignupScreen(),
  };
}
