import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sellune/core/assets/app_assets.dart';
import 'package:sellune/core/router.dart';
import 'package:sellune/core/widgets/agree_card.dart';
import 'package:sellune/core/app.dart';
import 'package:sellune/core/theme/app_colors.dart';
import 'package:sellune/core/widgets/add_question_button.dart';
import 'package:sellune/core/widgets/application_badge.dart';
import 'package:sellune/core/widgets/application_list_card.dart';
import 'package:sellune/core/widgets/app_button.dart';
import 'package:sellune/core/widgets/app_checkbox.dart';
import 'package:sellune/core/widgets/app_icon.dart';
import 'package:sellune/core/widgets/app_logo.dart';
import 'package:sellune/core/widgets/booking_info_card.dart';
import 'package:sellune/core/widgets/booking_progress_bar.dart';
import 'package:sellune/core/widgets/caution_panel.dart';
import 'package:sellune/core/widgets/contact_input.dart';
import 'package:sellune/core/widgets/contact_method_button.dart';
import 'package:sellune/core/widgets/dropdown_filter.dart';
import 'package:sellune/core/widgets/dropdown_filter_list.dart';
import 'package:sellune/core/widgets/dropdown_option.dart';
import 'package:sellune/core/widgets/dropdown_option_list.dart';
import 'package:sellune/core/widgets/dropdown_select.dart';
import 'package:sellune/core/widgets/dropdown_select_list.dart';
import 'package:sellune/core/widgets/dropdown_time_select.dart';
import 'package:sellune/core/widgets/main_badge.dart';
import 'package:sellune/core/widgets/nav_bar_bottom.dart';
import 'package:sellune/core/widgets/nav_bar_top.dart';
import 'package:sellune/core/widgets/notice_panel.dart';
import 'package:sellune/core/widgets/number_badge.dart';
import 'package:sellune/core/widgets/profile_input.dart';
import 'package:sellune/core/widgets/question_list_card.dart';
import 'package:sellune/core/widgets/quick_link.dart';
import 'package:sellune/core/widgets/quantity_button.dart';
import 'package:sellune/core/widgets/reservation_input.dart';
import 'package:sellune/core/widgets/state_badge.dart';
import 'package:sellune/core/widgets/subject_input.dart';
import 'package:sellune/core/widgets/sub_button.dart';
import 'package:sellune/core/widgets/tarot_list_card.dart';
import 'package:sellune/core/widgets/tap_menu.dart';
import 'package:sellune/core/widgets/time_button.dart';
import 'package:sellune/core/widgets/time_select_list.dart';
import 'package:sellune/core/widgets/time_table_card.dart';
import 'package:sellune/core/widgets/toggle_button.dart';
import 'package:sellune/core/widgets/type_list_card.dart';
import 'package:sellune/features/customer/reservation_detail/reservation_detail_api.dart';
import 'package:sellune/features/customer/reservation_detail/reservation_detail_screen.dart';
import 'package:sellune/features/customer/time_booking/time_booking_api.dart';
import 'package:sellune/features/customer/time_booking/time_booking_components.dart';
import 'package:sellune/features/seller/login/seller_login_components.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'sellerAccessToken': 'test-token',
      'sellerPublicSlug': 'dev-seller',
    });
  });

  testWidgets('shows customer booking page by default', (tester) async {
    await tester.pumpWidget(const SelluneApp());
    await tester.pumpAndSettle();

    expect(find.text('공지'), findsOneWidget);
    expect(find.text('셀러 채널'), findsOneWidget);
    expect(find.text('예약'), findsOneWidget);
    expect(find.byType(TarotListCard), findsNothing);
  });

  testWidgets('renders seller login and enters seller time schedule main', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    expect(find.text('전화번호'), findsOneWidget);
    expect(find.text('010-0000-0000'), findsOneWidget);
    expect(find.text('비밀번호'), findsOneWidget);
    expect(find.text('비밀번호를 입력해주세요.'), findsOneWidget);
    expect(find.text('자동 로그인'), findsOneWidget);
    expect(find.text('비밀번호 찾기'), findsOneWidget);
    expect(find.text('회원가입'), findsOneWidget);

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();

    expect(find.textContaining('월'), findsWidgets);
    expect(find.text('시간제'), findsOneWidget);
    expect(find.text('질문제'), findsOneWidget);
    expect(find.byType(TimeTableCard), findsNothing);

    await tester.tap(find.byType(DropdownOption).first);
    await tester.pumpAndSettle();

    expect(find.byType(DropdownOptionList), findsOneWidget);

    await tester.tap(find.text('주'));
    await tester.pumpAndSettle();

    expect(find.text('정기 휴무'), findsNothing);
    expect(find.text('시간표를 불러오지 못했습니다. 잠시 후 다시 접속해 주세요.'), findsOneWidget);
  });

  testWidgets('opens seller main after triple tapping login screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SellerLoginContent));
    await tester.tap(find.byType(SellerLoginContent));
    await tester.tap(find.byType(SellerLoginContent));
    await tester.pumpAndSettle();

    expect(find.text('시간제'), findsOneWidget);
    expect(find.text('질문제'), findsOneWidget);
    expect(find.byType(TimeTableCard), findsNothing);
  });

  testWidgets('opens seller application list with empty API state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('신청'));
    await tester.pumpAndSettle();

    expect(find.text('예약 신청'), findsNWidgets(2));
    expect(find.text('취소 요청'), findsOneWidget);
    expect(find.text('승인 대기'), findsOneWidget);
    expect(find.byType(ApplicationListCard), findsNothing);
    expect(find.text('취소요청'), findsNothing);

    await tester.tap(find.text('취소 요청'));
    await tester.pumpAndSettle();

    expect(find.text('예약 취소 요청'), findsOneWidget);
    expect(find.byType(ApplicationListCard), findsNothing);
  });

  testWidgets('opens seller cancel request detail and confirms decisions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: AppRoutes.routes,
        initialRoute: AppRoutes.sellerCancelRequestDetail,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('예약 취소 요청'), findsOneWidget);
    expect(find.text('취소 요청 정보를 불러오지 못했습니다.'), findsOneWidget);
    expect(find.text('요청 거절'), findsOneWidget);
    expect(find.text('취소 승인'), findsOneWidget);

    await tester.tap(find.text('취소 승인'));
    await tester.pumpAndSettle();

    expect(find.text('예약 취소 요청을 승인하시겠어요?'), findsOneWidget);
    expect(find.text('승인하면 예약이 취소되고 결제 금액이 환불됩니다.'), findsOneWidget);

    await tester.tap(find.text('닫기'));
    await tester.pumpAndSettle();

    expect(find.text('예약 취소 요청을 승인하시겠어요?'), findsNothing);

    await tester.tap(find.text('요청 거절'));
    await tester.pumpAndSettle();

    expect(find.text('예약 취소 요청을 거절하시겠어요?'), findsOneWidget);
    expect(find.text('거절 시 고객에게 예약 취소 요청 거절 안내 메세지가 갑니다.'), findsOneWidget);
  });

  testWidgets('opens seller management and account info pages', (tester) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();

    expect(find.text('계정정보'), findsOneWidget);
    expect(find.text('내 판매 페이지'), findsOneWidget);
    expect(find.text('공개 페이지 주소 미설정'), findsOneWidget);
    expect(find.text('프로필 · 소개 설정'), findsOneWidget);
    expect(find.text('예약 가능 시간 설정'), findsOneWidget);

    await tester.tap(find.text('계정정보'));
    await tester.pumpAndSettle();

    expect(find.text('계정 정보'), findsOneWidget);
    expect(find.text('휴대폰 번호'), findsOneWidget);
    expect(find.text('가입 일자'), findsOneWidget);
    expect(find.text('비밀번호 변경'), findsOneWidget);
    expect(find.text('로그아웃'), findsOneWidget);
    expect(find.text('회원탈퇴'), findsOneWidget);

    await tester.tap(find.text('비밀번호 변경'));
    await tester.pumpAndSettle();

    expect(find.text('현재 비밀번호'), findsNothing);

    await tester.tap(find.byType(AppIcon).first);
    await tester.pumpAndSettle();

    expect(find.text('판매 페이지 관리'), findsOneWidget);
  });

  testWidgets('opens seller profile settings and enables save after input', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('프로필 · 소개 설정'));
    await tester.pumpAndSettle();

    expect(find.text('프로필 · 소개 설정'), findsOneWidget);
    expect(find.text('활동명'), findsOneWidget);
    expect(find.text('프로필 소개'), findsOneWidget);
    expect(find.text('요약 정보'), findsOneWidget);
    expect(find.text('이런 내용을 입력할 수 있어요.'), findsOneWidget);
    expect(find.text('저장'), findsOneWidget);

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(4));

    await tester.enterText(fields.at(0), '별빛타로');
    await tester.enterText(fields.at(1), '재회 · 속마음 · 연애 전문 타로 상담');
    await tester.enterText(fields.at(2), '재회 상담 전문');
    await tester.enterText(fields.at(3), '공감 중심 리딩');
    await tester.pumpAndSettle();

    expect(find.text('별빛타로'), findsOneWidget);
    expect(find.text('공감 중심 리딩'), findsOneWidget);

    await tester.ensureVisible(find.text('저장'));
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('판매 페이지 관리'), findsOneWidget);
  });

  testWidgets(
    'channel save failure keeps the draft and does not add a local channel',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('로그인'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('관리'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('외부 채널 연결'));
      await tester.pumpAndSettle();

      expect(find.text('외부 채널 연결'), findsOneWidget);
      expect(find.text('채널 등록'), findsOneWidget);
      expect(find.text('등록된 채널'), findsOneWidget);
      expect(find.text('0/5'), findsOneWidget);

      await tester.tap(find.text('채널 등록하기'));
      await tester.pumpAndSettle();

      expect(find.text('채널 종류'), findsOneWidget);
      expect(find.text('표시 이름'), findsOneWidget);
      expect(find.text('채널 URL'), findsOneWidget);
      expect(find.text('저장'), findsWidgets);

      await tester.tap(find.text('채널을 선택해주세요.'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('인스타그램').last);
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), '@Daily_Tarot');
      await tester.enterText(fields.at(1), 'https://instagram.com/daily');
      await tester.pumpAndSettle();

      await tester.tap(find.text('저장').last);
      await tester.pumpAndSettle();

      expect(find.text('0/5'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(SnackBar), findsOneWidget);
    },
  );

  testWidgets('opens seller product management time option flow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('상담 상품 관리'));
    await tester.pumpAndSettle();

    expect(find.text('상담 상품 관리'), findsOneWidget);
    expect(find.text('등록된 상담 상품'), findsOneWidget);
    expect(find.text('아직 등록된 상담 상품이 없어요.'), findsOneWidget);
    expect(find.text('상담 상품 등록하기'), findsOneWidget);

    await tester.tap(find.text('상담 상품 등록하기'));
    await tester.pumpAndSettle();

    expect(find.text('상품 유형 선택'), findsOneWidget);
    expect(find.text('시간제'), findsOneWidget);
    expect(find.text('질문제'), findsOneWidget);

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('시간제 상담 등록'), findsOneWidget);
    expect(find.text('상품명'), findsOneWidget);
    expect(find.text('상품 설명'), findsOneWidget);
    expect(find.text('상담 시간'), findsOneWidget);
    expect(find.text('상담 방식'), findsOneWidget);

    var fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));

    await tester.enterText(fields.at(0), '시간제 타로');
    await tester.enterText(fields.at(1), '원하는 상담 시간에 따라 상품을 선택해주세요.');
    final productScrollable = find.byType(Scrollable).last;
    for (final minutes in [25, 30, 60]) {
      await tester.scrollUntilVisible(
        find.text('상담 시간 추가'),
        120,
        scrollable: productScrollable,
      );
      await tester.tap(find.text('상담 시간 추가'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('duration-input')),
        '$minutes',
      );
      await tester.pump();
      await tester.tap(find.text('완료'));
      await tester.pumpAndSettle();
    }
    await tester.scrollUntilVisible(
      find.text('전화'),
      120,
      scrollable: productScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('전화'));
    await tester.tap(find.text('카톡'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('옵션 정보 입력'), findsOneWidget);
    expect(find.text('25분 상담'), findsOneWidget);
    expect(find.text('30분 상담'), findsOneWidget);
    expect(find.text('60분 상담'), findsOneWidget);

    fields = find.byType(TextField);
    expect(fields, findsNWidgets(6));

    await tester.enterText(fields.at(0), '15000');
    await tester.enterText(fields.at(1), '가볍게 확인하는 짧은 상담');
    await tester.enterText(fields.at(2), '30000');
    await tester.enterText(fields.at(3), '흐름과 조언을 함께 보는 상담');
    await tester.enterText(fields.at(4), '60000');
    await tester.enterText(fields.at(5), '깊이 있게 보는 집중 상담');
    await tester.pumpAndSettle();

    expect(find.text('15000'), findsOneWidget);
    expect(find.text('깊이 있게 보는 집중 상담'), findsOneWidget);

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('사전 질문 설정'), findsOneWidget);
    expect(find.text('상담 주제'), findsOneWidget);
    expect(find.text('현재 상황'), findsOneWidget);
    expect(find.text('추가 질문'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '연애운');
    await tester.pumpAndSettle();

    await tester.tap(find.text('등록하기'));
    await tester.pumpAndSettle();

    expect(find.text('등록된 상담 상품'), findsOneWidget);
    expect(find.text('시간제 상담'), findsOneWidget);
    expect(find.text('판매중'), findsOneWidget);
    expect(find.text('수정'), findsOneWidget);

    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();

    expect(find.text('상품 유형 선택'), findsOneWidget);

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('시간제 상담 등록'), findsOneWidget);
    expect(find.text('시간제 타로'), findsOneWidget);

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('15000'), findsOneWidget);
    expect(find.text('깊이 있게 보는 집중 상담'), findsOneWidget);
  });

  testWidgets('opens seller product management question option flow', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('상담 상품 관리'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('상담 상품 등록하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('질문제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('질문제 상담 등록'), findsOneWidget);
    expect(find.text('상품명'), findsOneWidget);
    expect(find.text('상품 설명'), findsOneWidget);

    var fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '질문제 타로');
    await tester.enterText(fields.at(1), '질문 개수에 맞춰 답변드려요.');
    await tester.pumpAndSettle();

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('질문 가격 설정'), findsOneWidget);
    expect(find.text('질문 1개당 가격'), findsOneWidget);
    expect(find.text('최대 질문 개수'), findsOneWidget);

    fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '7000');
    await tester.enterText(fields.at(1), '5');
    await tester.pumpAndSettle();

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('사전 질문 설정'), findsOneWidget);

    await tester.tap(find.text('등록하기'));
    await tester.pumpAndSettle();

    expect(find.text('등록된 상담 상품'), findsOneWidget);
    expect(find.text('질문제 상담'), findsOneWidget);
    expect(find.text('수정'), findsOneWidget);

    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();

    expect(find.text('질문제 상담을 삭제할까요?'), findsOneWidget);
    expect(find.text('삭제한 상품은 복구할 수 없습니다.'), findsOneWidget);

    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ToggleButton).first);
    await tester.pumpAndSettle();

    expect(find.text('질문제 상담을 판매 중지할까요?'), findsOneWidget);
    expect(find.textContaining('새로운 예약을 받을 수 없습니다.'), findsOneWidget);

    await tester.tap(find.text('판매 중지').last);
    await tester.pumpAndSettle();

    expect(find.text('판매중지'), findsOneWidget);

    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('질문제 타로'), findsOneWidget);
    expect(find.text('질문 개수에 맞춰 답변드려요.'), findsOneWidget);

    await tester.tap(find.text('다음'));
    await tester.pumpAndSettle();

    expect(find.text('7000'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('notice save failure retains the draft', (tester) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('공지 관리'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('공지 관리'));
    await tester.pumpAndSettle();

    expect(find.text('등록된 공지'), findsOneWidget);
    expect(find.text('아직 등록된 공지가 없어요.'), findsOneWidget);
    expect(find.text('공지 추가하기'), findsOneWidget);

    await tester.tap(find.text('공지 추가하기'));
    await tester.pumpAndSettle();

    expect(find.text('공지 제목'), findsOneWidget);
    expect(find.text('공지 내용'), findsOneWidget);

    var fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '8월 상담 일정 안내');
    await tester.enterText(fields.at(1), '8월 상담 가능 일정을 안내드립니다.');
    await tester.pumpAndSettle();

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('아직 등록된 공지가 없어요.'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('failed holiday save restores previous settings', (tester) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('예약 가능 시간 설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('예약 가능 시간 설정'));
    await tester.pumpAndSettle();

    expect(find.text('휴무일'), findsOneWidget);
    expect(find.text('예약 시간'), findsOneWidget);

    expect(find.text('정기 휴무일'), findsOneWidget);
    expect(find.text('임시 휴무일'), findsOneWidget);
    expect(find.byType(ToggleButton), findsNothing);

    expect(find.text('요일 선택'), findsOneWidget);

    await tester.tap(find.text('요일 선택'));
    await tester.pumpAndSettle();

    expect(find.text('정기 휴무일 선택'), findsOneWidget);
    expect(find.textContaining('복수 선택 가능'), findsOneWidget);

    await tester.tap(find.text('월'));
    await tester.tap(find.text('금'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('완료'));
    await tester.pumpAndSettle();

    expect(find.text('요일 선택'), findsOneWidget);
    expect(find.text('월, 금'), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('opens seller reservation policy settings and enables save', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('예약 안내 및 정책'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('예약 안내 및 정책'));
    await tester.pumpAndSettle();

    expect(find.text('예약 전 안내'), findsOneWidget);
    expect(find.text('취소/환불 정책'), findsOneWidget);
    expect(find.text('안내 내용'), findsOneWidget);
    expect(find.text('정책 내용'), findsOneWidget);

    var saveButton = tester.widget<AppButton>(
      find.widgetWithText(AppButton, '저장하기'),
    );
    expect(saveButton.state, AppButtonState.disabled);

    await tester.enterText(
      find.widgetWithText(TextField, '예) 예약 시간 5분 이상 지각 시 상담이 취소될 수 있습니다.'),
      '예약 시간 5분 이상 지각 시 상담이 취소될 수 있습니다.',
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(
        TextField,
        '예) 상담 시작 3시간 전까지 취소 시 전액 환불됩니다.\n상담 시작 3시간 이내 취소 및 노쇼의 경우 환불이 어렵습니다.',
      ),
      '상담 시작 3시간 전까지 취소 시 전액 환불됩니다.',
    );
    await tester.pumpAndSettle();

    saveButton = tester.widget<AppButton>(
      find.widgetWithText(AppButton, '저장하기'),
    );
    expect(saveButton.state, AppButtonState.normal);
  });

  testWidgets('sets seller reservation time and applies it to all days', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('관리'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('예약 가능 시간 설정'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('예약 가능 시간 설정'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('시간 선택'));
    await tester.tap(find.text('시간 선택'));
    await tester.pumpAndSettle();

    expect(find.text('휴무일 제외 모든 요일 동일하게 설정'), findsOneWidget);
    expect(find.text('저장'), findsOneWidget);

    await tester.tap(find.byType(DropdownTimeSelect).first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('20:00'),
      180,
      scrollable: find.descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('20:00'), findsOneWidget);

    await tester.tap(find.text('20:00'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byType(DropdownTimeSelect).at(1));
    await tester.tap(find.byType(DropdownTimeSelect).at(1));
    await tester.pumpAndSettle();

    expect(find.text('01:00'), findsOneWidget);

    await tester.tap(find.text('01:00'));
    await tester.pumpAndSettle();

    expect(find.text('다음날 01:00'), findsOneWidget);

    await tester.ensureVisible(find.byType(ToggleButton));
    await tester.tap(find.byType(ToggleButton));
    await tester.pumpAndSettle();

    expect(find.text('20:00'), findsNWidgets(7));
    expect(find.text('다음날 01:00'), findsNWidgets(7));
  });

  testWidgets('renders seller question schedule day and week views', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('질문제'));
    await tester.pumpAndSettle();

    expect(find.text('답변 대기'), findsOneWidget);
    expect(find.textContaining('0건', findRichText: true), findsOneWidget);
    expect(find.byType(QuestionListCard), findsNothing);

    await tester.tap(find.byType(DropdownOption).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('주'));
    await tester.pumpAndSettle();

    expect(find.byType(QuestionListCard), findsNothing);
    expect(find.text('1'), findsWidgets);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('opens seller question detail empty API state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: AppRoutes.routes,
        initialRoute: AppRoutes.sellerQuestionDetail,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('상담 상세 페이지'), findsOneWidget);
    expect(find.text('질문제 정보를 불러오지 못했습니다.'), findsOneWidget);
    expect(find.text('진행 완료'), findsOneWidget);
  });

  testWidgets('opens seller consult detail empty API state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: AppRoutes.routes,
        initialRoute: AppRoutes.sellerConsultDetail,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('상담 상세 페이지'), findsOneWidget);
    expect(find.text('상담 정보를 불러오지 못했습니다.'), findsOneWidget);
  });

  testWidgets('runs seller signup phone and verification flow', (tester) async {
    await tester.pumpWidget(
      MaterialApp(routes: AppRoutes.routes, initialRoute: AppRoutes.seller),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -180),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('회원가입').last);
    await tester.pumpAndSettle();

    expect(find.text('전화번호 입력'), findsOneWidget);
    expect(find.text('휴대폰 번호'), findsOneWidget);
    expect(find.text('인증번호 받기'), findsOneWidget);

    await tester.tap(find.text('알뜰폰'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '010-0000-0000');
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppCheckBox).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('인증번호 받기'));
    await tester.pumpAndSettle();

    expect(find.text('전화번호 입력'), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('shows reservation tab without frontend dummy products', (
    tester,
  ) async {
    await tester.pumpWidget(const SelluneApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('예약'));
    await tester.pumpAndSettle();

    expect(find.text('상담 전 꼭 확인해주세요!'), findsOneWidget);
    expect(find.text('예약하기'), findsOneWidget);
    expect(find.byType(TarotListCard), findsNothing);
  });

  testWidgets('keeps time booking flow unavailable without API products', (
    tester,
  ) async {
    await tester.pumpWidget(const SelluneApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('예약'));
    await tester.pumpAndSettle();

    expect(find.byType(TarotListCard), findsNothing);
    expect(find.text('상담 유형 선택'), findsNothing);
  });

  testWidgets('keeps question booking flow unavailable without API products', (
    tester,
  ) async {
    await tester.pumpWidget(const SelluneApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('예약'));
    await tester.pumpAndSettle();
    expect(find.byType(TarotListCard), findsNothing);
    expect(find.text('질문제 상담'), findsNothing);
  });

  testWidgets('renders time booking info input constraints and errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: BookingInfoInputContent(
              contactMethod: BookingContactMethod.call,
              subject: BookingSubject.love,
              samePhoneChecked: true,
              noticeAgreeChecked: true,
              privacyAgreeChecked: true,
              availableContactMethods: const [BookingContactMethod.call],
              availableSubjects: const [
                BookingSubject.love,
                BookingSubject.pass,
              ],
              contactNumberError: '전화번호 형식에 맞게 입력해주세요.',
              noticeNumberError: '전화번호 형식에 맞게 작성해주세요.',
              onContactMethodChanged: (_) {},
              onSubjectChanged: (_) {},
              onSamePhoneTap: () {},
              onNoticeAgreeTap: () {},
              onPrivacyAgreeTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('전화번호 형식에 맞게 입력해주세요.'), findsOneWidget);
    expect(find.text('전화번호 형식에 맞게 작성해주세요.'), findsOneWidget);
    expect(find.text('연애운'), findsOneWidget);
    expect(find.text('합격운'), findsOneWidget);
    expect(find.text('기타'), findsNothing);
    expect(find.text('재회운'), findsNothing);
  });

  testWidgets('renders reservation detail empty API state', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ReservationDetailScreen(
          initialStatus: ReservationDetailStatus.confirmed,
        ),
      ),
    );
    for (var index = 0; index < 5; index++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('예약 정보 확인'), findsOneWidget);
    expect(find.text('예약 정보를 불러오지 못했습니다.'), findsOneWidget);
  });

  testWidgets('renders logo svg assets', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            AppLogo(variant: AppLogoVariant.logo1, width: 80),
            AppLogo(variant: AppLogoVariant.logo2, width: 80),
            AppLogo(variant: AppLogoVariant.logo3, width: 80),
          ],
        ),
      ),
    );

    expect(find.byType(AppLogo), findsNWidgets(3));
  });

  testWidgets('renders image assets', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Image.asset(AppAssets.imageDefaultProfile, width: 80, height: 80),
            Image.asset(
              AppAssets.imageTarotIllustration,
              width: 80,
              height: 80,
            ),
          ],
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('renders configurable app icons', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            AppIcon(name: AppIconName.chevronForward),
            AppIcon(name: AppIconName.attention, size: 20),
            AppIcon(name: AppIconName.attention, size: 60),
            AppIcon(name: AppIconName.info, color: Colors.black),
            AppIcon(name: AppIconName.applicationAlarmOff),
            AppIcon(name: AppIconName.applicationAlarmOn),
            AppIcon(name: AppIconName.applicationAlarmOnSelected),
            AppIcon(name: AppIconName.counsel),
            AppIcon(name: AppIconName.management),
            AppIcon(name: AppIconName.visibilityOff),
            AppIcon(name: AppIconName.visibilityOn),
            AppIcon(name: AppIconName.edit),
            AppIcon(name: AppIconName.add),
            AppIcon(name: AppIconName.addLink),
            AppIcon(name: AppIconName.back, size: 28),
          ],
        ),
      ),
    );

    expect(find.byType(AppIcon), findsNWidgets(15));
  });

  testWidgets('renders bottom navigation variants', (tester) async {
    BottomNavTab? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            NavBarBottom(onChanged: (tab) => selected = tab),
            const NavBarBottom(selectedTab: BottomNavTab.counsel, alarm: true),
            const NavBarBottom(
              selectedTab: BottomNavTab.management,
              alarm: true,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(NavBarBottom), findsNWidgets(3));
    expect(find.text('신청'), findsNWidgets(3));
    expect(find.text('상담'), findsNWidgets(3));
    expect(find.text('관리'), findsNWidgets(3));

    await tester.tap(find.text('관리').first);
    expect(selected, BottomNavTab.management);
  });

  testWidgets('renders top navigation variants', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            NavBarTop(onBack: () => tapped = true),
            const NavBarTop(
              title: '상담 신청',
              showBack: false,
              right: AppIcon(name: AppIconName.info),
            ),
          ],
        ),
      ),
    );

    expect(find.byType(NavBarTop), findsNWidgets(2));
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('상담 신청'), findsOneWidget);

    await tester.tap(find.byType(AppIcon).first);
    expect(tapped, isTrue);
  });

  testWidgets('renders tap menu variants', (tester) async {
    int? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            TapMenu(onChanged: (index) => selected = index),
            const TapMenu(selectedIndex: 1),
            const TapMenu(labels: ['A', 'B', 'C'], selectedIndex: 2),
          ],
        ),
      ),
    );

    expect(find.byType(TapMenu), findsNWidgets(3));
    expect(find.text('Text1'), findsNWidgets(2));
    expect(find.text('Text2'), findsNWidgets(2));
    expect(find.text('C'), findsOneWidget);

    await tester.tap(find.text('Text2').first);
    expect(selected, 1);
  });

  testWidgets('renders dropdown option variants', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            DropdownOption(onTap: () => tapped = true),
            const DropdownOption(type: DropdownOptionType.week),
            const DropdownOption(selected: true),
            const DropdownOption(type: DropdownOptionType.week, selected: true),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownOption), findsNWidgets(4));
    expect(find.text('일'), findsNWidgets(2));
    expect(find.text('주'), findsNWidgets(2));

    await tester.tap(find.byType(DropdownOption).first);
    expect(tapped, isTrue);
  });

  testWidgets('renders dropdown option list variants', (tester) async {
    DropdownOptionType? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            DropdownOptionList(onChanged: (type) => selected = type),
            const DropdownOptionList(selectedType: DropdownOptionType.week),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownOptionList), findsNWidgets(2));
    expect(find.text('일'), findsNWidgets(2));
    expect(find.text('주'), findsNWidgets(2));

    await tester.tap(find.text('주').first);
    expect(selected, DropdownOptionType.week);
  });

  testWidgets('renders dropdown filter variants', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            DropdownFilter(onTap: () => tapped = true),
            const DropdownFilter(status: DropdownFilterStatus.complete),
            const DropdownFilter(type: DropdownFilterType.admission),
            const DropdownFilter(
              type: DropdownFilterType.admission,
              status: DropdownFilterStatus.complete,
              selected: true,
            ),
            const DropdownFilter(status: DropdownFilterStatus.cancelRequested),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownFilter), findsNWidgets(5));
    expect(find.text('답변 대기'), findsOneWidget);
    expect(find.text('답변 완료'), findsOneWidget);
    expect(find.text('승인 대기'), findsOneWidget);
    expect(find.text('처리 완료'), findsOneWidget);
    expect(find.text('취소 요청'), findsOneWidget);

    await tester.tap(find.byType(DropdownFilter).first);
    expect(tapped, isTrue);
  });

  testWidgets('renders dropdown filter list variants', (tester) async {
    DropdownFilterStatus? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Wrap(
          children: [
            DropdownFilterList(onChanged: (status) => selected = status),
            const DropdownFilterList(
              selectedStatus: DropdownFilterStatus.complete,
            ),
            const DropdownFilterList(type: DropdownFilterType.admission),
            const DropdownFilterList(
              type: DropdownFilterType.admission,
              selectedStatus: DropdownFilterStatus.complete,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownFilterList), findsNWidgets(4));
    expect(find.text('답변 대기'), findsNWidgets(2));
    expect(find.text('답변 완료'), findsNWidgets(2));
    expect(find.text('취소 요청'), findsNWidgets(2));
    expect(find.text('승인 대기'), findsNWidgets(2));
    expect(find.text('처리 완료'), findsNWidgets(2));

    await tester.tap(find.text('답변 완료').first);
    expect(selected, DropdownFilterStatus.complete);
  });

  testWidgets('renders dropdown select variants', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            DropdownSelect(onTap: () => tapped = true),
            const DropdownSelect(state: DropdownSelectState.selected),
            const DropdownSelect(state: DropdownSelectState.focus),
            const DropdownSelect(state: DropdownSelectState.error),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownSelect), findsNWidgets(4));
    expect(find.text('Label'), findsNWidgets(4));
    expect(find.text('Placeholder'), findsNWidgets(4));
    expect(find.text('Text'), findsNWidgets(4));

    await tester.tap(find.byType(DropdownSelect).first);
    expect(tapped, isTrue);
  });

  testWidgets('renders dropdown select list variants', (tester) async {
    int? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            DropdownSelectList(onChanged: (index) => selected = index),
            const DropdownSelectList(selectedIndex: 0),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownSelectList), findsNWidgets(2));
    expect(find.text('인스타그램'), findsNWidgets(2));
    expect(find.text('네이버블로그'), findsNWidgets(2));

    await tester.tap(find.text('스레드').first);
    expect(selected, 1);
  });

  testWidgets('renders dropdown time select variants', (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            DropdownTimeSelect(onTap: () => tapped = true),
            const DropdownTimeSelect(state: DropdownTimeSelectState.selected),
            const DropdownTimeSelect(state: DropdownTimeSelectState.disabled),
            const DropdownTimeSelect(state: DropdownTimeSelectState.dropdown),
            const DropdownTimeSelect(state: DropdownTimeSelectState.focus),
          ],
        ),
      ),
    );

    expect(find.byType(DropdownTimeSelect), findsNWidgets(5));
    expect(find.text('시작 시간'), findsNWidgets(5));

    await tester.tap(find.byType(DropdownTimeSelect).first);
    expect(tapped, isTrue);
  });

  testWidgets('renders application badge variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            ApplicationBadge(),
            ApplicationBadge(type: ApplicationType.question),
          ],
        ),
      ),
    );

    expect(find.byType(ApplicationBadge), findsNWidgets(2));
    expect(find.text('시간제'), findsOneWidget);
    expect(find.text('질문제'), findsOneWidget);
  });

  testWidgets('renders main badge variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            MainBadge(),
            MainBadge(label: 'New', color: Colors.black),
          ],
        ),
      ),
    );

    expect(find.byType(MainBadge), findsNWidgets(2));
    expect(find.text('Badge'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('renders number badge variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(children: [NumberBadge(), NumberBadge(number: 12)]),
      ),
    );

    expect(find.byType(NumberBadge), findsNWidgets(2));
    expect(find.text('01'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('renders state badge variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            StateBadge(),
            StateBadge(status: ReservationStatus.confirmed),
            StateBadge(status: ReservationStatus.waiting),
            StateBadge(status: ReservationStatus.cancelRequested),
          ],
        ),
      ),
    );

    expect(find.byType(StateBadge), findsNWidgets(4));
    expect(find.text('진행 완료'), findsOneWidget);
    expect(find.text('예약 확정'), findsOneWidget);
    expect(find.text('승인 대기'), findsOneWidget);
    expect(find.text('취소 요청'), findsOneWidget);

    final cancelBadge = tester.widget<Container>(
      find
          .ancestor(of: find.text('취소 요청'), matching: find.byType(Container))
          .first,
    );
    final cancelDecoration = cancelBadge.decoration! as BoxDecoration;
    final cancelText = tester.widget<Text>(find.text('취소 요청'));
    expect(cancelDecoration.color, AppColors.red200);
    expect(cancelText.style?.color, AppColors.red500);
  });

  testWidgets('renders time select list variants', (tester) async {
    int? selected;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            TimeSelectList(onChanged: (index) => selected = index),
            const TimeSelectList(selectedIndex: 2),
          ],
        ),
      ),
    );

    expect(find.byType(TimeSelectList), findsNWidgets(2));
    expect(find.text('20:00'), findsNWidgets(2));
    expect(find.text('24:00'), findsNWidgets(2));

    await tester.tap(find.text('21:00').first);
    expect(selected, 1);
  });

  testWidgets('renders focus high reservation input variant', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ReservationInput(
            state: ReservationInputState.focus,
            height: ReservationInputHeight.high,
          ),
        ),
      ),
    );

    expect(find.byType(ReservationInput), findsOneWidget);
    expect(find.text('Label'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('renders contact input variants', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ContactInput(
                type: ContactInputType.kakao,
                select: ContactInputSelect.question,
                state: ReservationInputState.focus,
                optionCount: ContactInputOptionCount.one,
              ),
              ContactInput(
                type: ContactInputType.call,
                select: ContactInputSelect.time,
                state: ReservationInputState.error,
                optionCount: ContactInputOptionCount.two,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(ContactInput), findsNWidgets(2));
    expect(find.text('답변 받을 카카오톡 정보를 작성해주세요.'), findsOneWidget);
    expect(find.text('전화번호 형식에 맞게 입력해주세요.'), findsOneWidget);
  });

  testWidgets('renders subject input variants', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              SubjectInput(
                select: SubjectInputSelect.etc,
                state: ReservationInputState.focus,
              ),
              SubjectInput(
                select: SubjectInputSelect.love,
                state: ReservationInputState.error,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(SubjectInput), findsNWidgets(2));
    expect(find.text('어떤 주제로 상담받고 싶나요?'), findsNWidgets(2));
    expect(find.text('상담 주제를 선택해주세요.'), findsOneWidget);
  });

  testWidgets('renders profile input variants', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ProfileInput(
                count: ProfileInputCount.toggle,
                state: ReservationInputState.focus,
              ),
              ProfileInput(
                count: ProfileInputCount.two,
                state: ReservationInputState.error,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(ProfileInput), findsNWidgets(2));
    expect(find.text('Helper Text'), findsNWidgets(2));
    expect(find.text('Text'), findsNWidgets(2));
  });

  testWidgets('renders button variants', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppButton(label: 'Button', icon: true),
              AppButton(
                label: 'Button',
                type: AppButtonType.secondary,
                state: AppButtonState.pressed,
              ),
              AppButton(
                label: 'Button',
                type: AppButtonType.neutral,
                size: AppButtonSize.small,
                state: AppButtonState.pressed,
              ),
              AppButton(
                label: 'Button',
                size: AppButtonSize.small,
                state: AppButtonState.disabled,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(AppButton), findsNWidgets(4));
    expect(find.text('Button'), findsNWidgets(4));
  });

  testWidgets('renders contact method button variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            ContactMethodButton(
              label: 'Button',
              state: ContactMethodButtonState.normal,
            ),
            ContactMethodButton(
              label: 'Button',
              state: ContactMethodButtonState.selected,
            ),
            ContactMethodButton(
              label: 'Button',
              size: ContactMethodButtonSize.small,
              state: ContactMethodButtonState.disabled,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(ContactMethodButton), findsNWidgets(3));
    expect(find.text('Button'), findsNWidgets(3));
  });

  testWidgets('renders sub button variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            SubButton(label: 'Button'),
            SubButton(label: 'Button', variant: SubButtonVariant.neutral),
          ],
        ),
      ),
    );

    expect(find.byType(SubButton), findsNWidgets(2));
    expect(find.text('Button'), findsNWidgets(2));
  });

  testWidgets('renders quantity button variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            QuantityButton(type: QuantityButtonType.remove),
            QuantityButton(
              type: QuantityButtonType.remove,
              state: QuantityButtonState.disabled,
            ),
            QuantityButton(type: QuantityButtonType.add),
            QuantityButton(
              type: QuantityButtonType.add,
              state: QuantityButtonState.disabled,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(QuantityButton), findsNWidgets(4));
  });

  testWidgets('renders time button variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            TimeButton(label: '00:00'),
            TimeButton(label: '00:00', state: TimeButtonState.selected),
            TimeButton(label: '00:00', state: TimeButtonState.disabled),
          ],
        ),
      ),
    );

    expect(find.byType(TimeButton), findsNWidgets(3));
    expect(find.text('00:00'), findsNWidgets(3));
  });

  testWidgets('renders time table card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TimeTableCard(),
              TimeTableCard(durationMinutes: 30),
              TimeTableCard(durationMinutes: 60),
              TimeTableCard(status: ReservationStatus.confirmed),
              TimeTableCard(
                status: ReservationStatus.confirmed,
                durationMinutes: 30,
              ),
              TimeTableCard(
                status: ReservationStatus.confirmed,
                durationMinutes: 60,
              ),
              TimeTableCard(status: ReservationStatus.waiting),
              TimeTableCard(
                status: ReservationStatus.waiting,
                durationMinutes: 30,
              ),
              TimeTableCard(
                status: ReservationStatus.waiting,
                durationMinutes: 60,
              ),
              TimeTableCard(status: ReservationStatus.cancelRequested),
              TimeTableCard(
                status: ReservationStatus.cancelRequested,
                durationMinutes: 30,
              ),
              TimeTableCard(
                status: ReservationStatus.cancelRequested,
                durationMinutes: 60,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(TimeTableCard), findsNWidgets(12));
    expect(find.text('진행 완료'), findsNWidgets(3));
    expect(find.text('예약 확정'), findsNWidgets(3));
    expect(find.text('승인 대기'), findsNWidgets(3));
    expect(find.text('취소 요청'), findsNWidgets(3));

    final cancelCard = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('취소 요청').first,
            matching: find.byType(Container),
          )
          .last,
    );
    final decoration = cancelCard.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.red50);
  });

  testWidgets('renders toggle button variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(children: [ToggleButton(), ToggleButton(value: false)]),
      ),
    );

    expect(find.byType(ToggleButton), findsNWidgets(2));
  });

  testWidgets('renders add question button variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            AddQuestionButton(),
            AddQuestionButton(state: AddQuestionButtonState.pressed),
          ],
        ),
      ),
    );

    expect(find.byType(AddQuestionButton), findsNWidgets(2));
    expect(find.text('질문 추가'), findsNWidgets(2));
  });

  testWidgets('renders app checkbox variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            AppCheckBox(),
            AppCheckBox(state: AppCheckBoxState.focus),
            AppCheckBox(state: AppCheckBoxState.selected),
            AppCheckBox(state: AppCheckBoxState.disabled),
          ],
        ),
      ),
    );

    expect(find.byType(AppCheckBox), findsNWidgets(4));
  });

  testWidgets('renders notice panel variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [NoticePanel(), NoticePanel(expanded: true)]),
      ),
    );

    expect(find.byType(NoticePanel), findsNWidgets(2));
    expect(find.text('Title'), findsNWidgets(2));
    expect(find.textContaining('Lorem ipsum'), findsOneWidget);
  });

  testWidgets('renders agree card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [AgreeCard(), AgreeCard(expanded: true)]),
      ),
    );

    expect(find.byType(AgreeCard), findsNWidgets(2));
    expect(find.text('Text'), findsNWidgets(2));
    expect(find.textContaining('Lorem ipsum'), findsOneWidget);
  });

  testWidgets('renders caution panel variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            CautionPanel(),
            CautionPanel(tone: CautionPanelTone.primary),
            CautionPanel(tone: CautionPanelTone.primary, trailing: true),
          ],
        ),
      ),
    );

    expect(find.byType(CautionPanel), findsNWidgets(3));
    expect(find.text('Title'), findsNWidgets(3));
    expect(find.text('Text'), findsNWidgets(3));
  });

  testWidgets('renders booking progress bar variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            BookingProgressBar(currentStep: 1, totalSteps: 4),
            BookingProgressBar(currentStep: 2, totalSteps: 4),
            BookingProgressBar(currentStep: 3, totalSteps: 4),
            BookingProgressBar(currentStep: 4, totalSteps: 4),
            BookingProgressBar(currentStep: 1, totalSteps: 3),
            BookingProgressBar(currentStep: 2, totalSteps: 3),
            BookingProgressBar(currentStep: 3, totalSteps: 3),
          ],
        ),
      ),
    );

    expect(find.byType(BookingProgressBar), findsNWidgets(7));
  });

  testWidgets('renders booking info card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            BookingInfoCard(),
            BookingInfoCard(
              textSize: BookingInfoCardTextSize.title14,
              rows: [
                BookingInfoRow(title: 'Title', value: 'Text'),
                BookingInfoRow(title: 'Title', value: 'Text'),
                BookingInfoRow(title: 'Title', value: 'Text ・ Text'),
                BookingInfoRow(title: 'Title', value: 'Text ・ Text ・ Text'),
              ],
            ),
            BookingInfoCard.price(totalLabel: 'Title', totalValue: 'Text'),
          ],
        ),
      ),
    );

    expect(find.byType(BookingInfoCard), findsNWidgets(3));
    expect(find.text('Text ・ Text'), findsOneWidget);
    expect(find.text('Text ・ Text ・ Text'), findsOneWidget);
  });

  testWidgets('renders question list card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            QuestionListCard(),
            QuestionListCard(
              number: 12,
              name: '라임',
              questionCount: 8,
              state: QuestionListCardState.pressed,
            ),
            QuestionListCard(
              number: 3,
              name: '사과',
              questionCount: 1,
              state: QuestionListCardState.cancel,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(QuestionListCard), findsNWidgets(3));
    expect(find.byType(NumberBadge), findsNWidgets(3));
    expect(find.text('01'), findsOneWidget);
    expect(find.text('03'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('질문 0개'), findsOneWidget);
    expect(find.text('질문 1개'), findsOneWidget);
    expect(find.text('질문 8개'), findsOneWidget);
    expect(find.text('취소 요청'), findsOneWidget);
  });

  testWidgets('renders application list card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          child: Column(
            children: [
              ApplicationListCard.time(),
              ApplicationListCard.question(),
              ApplicationListCard.time(state: ApplicationListCardState.cancel),
              ApplicationListCard.question(
                state: ApplicationListCardState.cancel,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.byType(ApplicationListCard), findsNWidgets(4));
    expect(find.byType(ApplicationBadge), findsNWidgets(4));
    expect(find.text('시간제'), findsNWidgets(2));
    expect(find.text('질문제'), findsNWidgets(2));
    expect(find.text('8월 17일 20:15 · 30분 · 전화'), findsNWidgets(2));
    expect(find.text('8월 17일 · 질문 3개'), findsNWidgets(2));
    expect(find.text('취소 요청'), findsNWidgets(2));
  });

  testWidgets('renders quick link variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            QuickLink(type: QuickLinkType.instagram),
            QuickLink(type: QuickLinkType.kakao),
            QuickLink(type: QuickLinkType.thread),
            QuickLink(type: QuickLinkType.youtube),
            QuickLink(type: QuickLinkType.blog),
          ],
        ),
      ),
    );

    expect(find.byType(QuickLink), findsNWidgets(5));
    expect(find.text('카카오채널'), findsOneWidget);
    expect(find.text('네이버블로그'), findsOneWidget);
  });

  testWidgets('renders tarot list card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            TarotListCard(title: 'Title', price: 'Price', description: 'Text'),
            TarotListCard(
              title: 'Title',
              price: 'Price',
              description: 'Text',
              selected: true,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(TarotListCard), findsNWidgets(2));
    expect(find.text('Title'), findsNWidgets(2));
    expect(find.text('Price'), findsNWidgets(2));
  });

  testWidgets('renders type list card variants', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            TypeListCard(title: 'Title', price: 'Price', description: 'Text'),
            TypeListCard(
              title: 'Title',
              price: 'Price',
              description: 'Text',
              selected: true,
            ),
          ],
        ),
      ),
    );

    expect(find.byType(TypeListCard), findsNWidgets(2));
    expect(find.text('Title'), findsNWidgets(2));
    expect(find.text('Price'), findsNWidgets(2));
    expect(find.text('Text'), findsNWidgets(2));
  });
}
