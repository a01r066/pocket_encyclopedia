// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Bách khoa bỏ túi';

  @override
  String get tabExplore => 'Khám phá';

  @override
  String get tabSearch => 'Tìm kiếm';

  @override
  String get tabSaved => 'Đã lưu';

  @override
  String get tabQuizzes => 'Đố vui';

  @override
  String get exploreHeading => 'Hôm nay bạn muốn khám phá gì?';

  @override
  String get exploreSubheading => 'Chọn một chủ đề để bắt đầu.';

  @override
  String get categoryArticlesEmpty => 'Chưa có bài nào ở đây — bài mới sắp có.';

  @override
  String articleReadingTime(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes phút đọc',
    );
    return '$_temp0';
  }

  @override
  String articleReviewedOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Đã duyệt $dateString';
  }

  @override
  String get articleNotReviewed => 'Chưa được biên tập viên duyệt';

  @override
  String get articleKeyFacts => 'Thông tin chính';

  @override
  String get articleKeepExploring => 'Khám phá tiếp';

  @override
  String get articleSources => 'Nguồn';

  @override
  String get articleExploreImage => 'Chạm vào nhãn để tìm hiểu thêm';

  @override
  String imageCredit(String credit) {
    return 'Hình ảnh: $credit';
  }

  @override
  String get illustrationComingSoon => 'Hình minh họa sắp có';

  @override
  String labelHotspot(String label) {
    return 'Nhãn: $label';
  }

  @override
  String get bookmarkSave => 'Lưu chủ đề';

  @override
  String get bookmarkRemove => 'Bỏ lưu';

  @override
  String get bookmarkSignInPrompt => 'Đăng nhập để lưu chủ đề.';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get savedTitle => 'Đã lưu';

  @override
  String get savedEmpty =>
      'Chưa lưu gì. Chạm vào biểu tượng dấu trang ở bất kỳ chủ đề nào để lưu tại đây.';

  @override
  String get savedSignedOutTitle => 'Giữ lại chủ đề yêu thích';

  @override
  String get savedSignedOutBody =>
      'Đăng nhập bằng tài khoản của phụ huynh hoặc người lớn để lưu chủ đề và xem trên mọi thiết bị.';

  @override
  String get savedRemoved => 'Đã bỏ lưu';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get searchHint => 'Tìm chủ đề hoặc đặt câu hỏi';

  @override
  String get searchRecent => 'Tìm kiếm gần đây';

  @override
  String get searchClearRecent => 'Xóa';

  @override
  String get searchTryAsking => 'Thử hỏi';

  @override
  String get searchSuggestion1 => 'Why do volcanoes erupt?';

  @override
  String get searchSuggestion2 => 'How does the heart pump blood?';

  @override
  String get searchSuggestion3 => 'Why do magnets stick to the fridge?';

  @override
  String searchNoResults(String query) {
    return 'Không tìm thấy chủ đề cho “$query”';
  }

  @override
  String get searchNoResultsHint =>
      'Thử ít từ hơn, hoặc tên chủ đề như “volcano”.';

  @override
  String get searchClear => 'Xóa tìm kiếm';

  @override
  String get quizzesTitle => 'Đố vui';

  @override
  String get quizzesEmpty => 'Chưa có câu đố nào — hãy quay lại sau nhé.';

  @override
  String quizQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count câu hỏi',
    );
    return '$_temp0';
  }

  @override
  String quizProgress(int current, int total) {
    return 'Câu $current / $total';
  }

  @override
  String get quizCorrect => 'Chính xác!';

  @override
  String get quizIncorrect => 'Chưa đúng rồi.';

  @override
  String get quizNext => 'Câu tiếp theo';

  @override
  String get quizFinish => 'Xem điểm';

  @override
  String quizScore(int score, int total) {
    return 'Bạn đúng $score / $total câu';
  }

  @override
  String get quizPerfect => 'Điểm tuyệt đối!';

  @override
  String get quizKeepGoing =>
      'Làm tốt lắm — mỗi lần chơi sẽ giúp lần sau dễ hơn.';

  @override
  String get quizTryAgain => 'Chơi lại';

  @override
  String get quizBackToList => 'Câu đố khác';

  @override
  String get quizReadMore => 'Đọc thêm về điều này';

  @override
  String get loginTitle => 'Đăng nhập';

  @override
  String get loginCreateTitle => 'Tạo tài khoản';

  @override
  String get loginSubtitle =>
      'Dành cho phụ huynh và người lớn. Trẻ em có thể khám phá mọi thứ mà không cần tài khoản.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Mật khẩu';

  @override
  String get loginSubmit => 'Đăng nhập';

  @override
  String get signUpSubmit => 'Tạo tài khoản';

  @override
  String get loginSwitchToSignUp => 'Mới dùng? Tạo tài khoản';

  @override
  String get loginSwitchToSignIn => 'Đã có tài khoản? Đăng nhập';

  @override
  String get forgotPassword => 'Quên mật khẩu?';

  @override
  String get resetEmailSent =>
      'Nếu địa chỉ này có tài khoản, liên kết đặt lại mật khẩu đang được gửi đến.';

  @override
  String get emailInvalid => 'Hãy nhập email hợp lệ';

  @override
  String get passwordTooShort => 'Dùng ít nhất 8 ký tự';

  @override
  String get accountTitle => 'Tài khoản';

  @override
  String get accountTooltip => 'Tài khoản';

  @override
  String accountSignedInAs(String email) {
    return 'Đã đăng nhập: $email';
  }

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get articleContents => 'Mục lục';

  @override
  String get readAloudStart => 'Đọc to';

  @override
  String get readAloudStop => 'Dừng đọc';

  @override
  String get readingLevelJunior => 'Dễ đọc';

  @override
  String get readingLevelStandard => 'Nâng cao';

  @override
  String get previewReadArticle => 'Đọc bài';

  @override
  String get todayTitle => 'Hôm nay';

  @override
  String get todayCuriosity => 'Điều thú vị hôm nay';

  @override
  String get todayDidYouKnow => 'Bạn có biết?';

  @override
  String get todayQuestion => 'Câu hỏi hôm nay';

  @override
  String get todayPlayQuiz => 'Chơi cả bộ câu đố';

  @override
  String get todayContinue => 'Đọc tiếp';

  @override
  String get todayAllDone => 'Hết rồi — ngày mai sẽ có gợi ý mới.';

  @override
  String get todayCardOptions => 'Tùy chọn thẻ';

  @override
  String get todayHideForToday => 'Ẩn hôm nay';

  @override
  String get todayDontShow => 'Không hiện thẻ này';

  @override
  String get todayHiddenSnack => 'Đã ẩn đến ngày mai';

  @override
  String get todayDisabledSnack => 'Đã tắt thẻ. Bật lại trong phần Tùy chỉnh.';

  @override
  String get todayCustomise => 'Tùy chỉnh';

  @override
  String get todayCustomiseTitle => 'Các thẻ trong Hôm nay';

  @override
  String get todayShowPicks => 'Hiện gợi ý hôm nay';

  @override
  String get browseSubjects => 'Chủ đề';

  @override
  String get retry => 'Thử lại';

  @override
  String get errorNetwork =>
      'Có vẻ bạn đang ngoại tuyến. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get errorPermission => 'Bạn không có quyền truy cập nội dung này.';

  @override
  String get errorNotFound => 'Không tìm thấy chủ đề này.';

  @override
  String get errorGeneric => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get errorAuthInvalid => 'Email và mật khẩu không khớp.';

  @override
  String get errorAuthEmailInUse => 'Email này đã có tài khoản.';

  @override
  String get errorAuthWeakPassword => 'Hãy chọn mật khẩu mạnh hơn.';

  @override
  String get errorAuthInvalidEmail => 'Địa chỉ email có vẻ chưa đúng.';

  @override
  String get errorAuthTooMany =>
      'Bạn thử quá nhiều lần. Vui lòng đợi một lát rồi thử lại.';

  @override
  String get aboutTitle => 'Giới thiệu';

  @override
  String get aboutTagline =>
      'Câu trả lời ngắn gọn, có minh họa cho những câu hỏi lớn.';

  @override
  String get aboutContentCredits => 'Ghi nhận nội dung';

  @override
  String get aboutNoSources =>
      'Bài viết và hình ảnh do nhóm Pocket Encyclopedia biên soạn và thực hiện.';

  @override
  String get aboutSoftware => 'Phần mềm';

  @override
  String get aboutLicences => 'Giấy phép mã nguồn mở';

  @override
  String articleCreditSemantics(String credit) {
    return 'Ghi nhận: $credit. Mở trang Giới thiệu.';
  }

  @override
  String get appearanceTitle => 'Giao diện đọc';

  @override
  String get appearanceTheme => 'Chủ đề';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeSepia => 'Nâu giấy';

  @override
  String get themeDark => 'Tối';

  @override
  String get appearanceTextSize => 'Cỡ chữ';

  @override
  String get textSizeSmaller => 'Nhỏ hơn';

  @override
  String get textSizeDefault => 'Mặc định';

  @override
  String get textSizeLarge => 'Lớn';

  @override
  String get textSizeLarger => 'Lớn hơn';

  @override
  String get textSizeLargest => 'Lớn nhất';

  @override
  String get appearanceSample =>
      'Núi lửa hình thành ở nơi đá nóng chảy trào lên qua các khe nứt của vỏ Trái Đất.';

  @override
  String get appearanceDimImages => 'Làm tối hình ảnh khi dùng chủ đề tối';

  @override
  String get readAlongListenFromHere => 'Nghe từ đây';

  @override
  String get pictureViewerOpen => 'Xem ảnh toàn màn hình';

  @override
  String get pictureViewerClose => 'Đóng ảnh';

  @override
  String get pictureViewerShowLabels => 'Hiện nhãn';

  @override
  String get pictureViewerHideLabels => 'Ẩn nhãn';

  @override
  String get surpriseMe => 'Khám phá ngẫu nhiên';

  @override
  String get surpriseMeEmpty =>
      'Chưa có bài nào để hiển thị. Hãy quay lại sau nhé!';

  @override
  String get loadingArticle => 'Đang tải bài viết';

  @override
  String readingProgress(int percent) {
    return 'Đã đọc $percent%';
  }

  @override
  String get readingLevelLabel => 'Mức đọc';

  @override
  String get parentalGateTitle => 'Nhờ người lớn giúp';

  @override
  String get parentalGateBody =>
      'Phần này dành cho bố mẹ. Để tiếp tục, hãy nhập đáp án.';

  @override
  String parentalGateQuestion(int a, int b) {
    return '$a nhân $b bằng bao nhiêu?';
  }

  @override
  String get parentalGateAnswer => 'Đáp án';

  @override
  String get parentalGateWrong => 'Chưa đúng. Thử câu mới nhé.';

  @override
  String get parentalGateContinue => 'Tiếp tục';

  @override
  String get profileDefaultName => 'Bạn đọc';

  @override
  String profileSwitchTooltip(String name) {
    return 'Đang đọc với tên $name. Đổi người đọc';
  }

  @override
  String get profileWhoIsReading => 'Ai đang đọc?';

  @override
  String get profileManage => 'Quản lý người đọc';

  @override
  String get profileManageHint => 'Thêm, đổi tên hoặc xoá người đọc';

  @override
  String get profilesTitle => 'Người đọc';

  @override
  String profilesIntro(int max) {
    return 'Mỗi người đọc có tên, hình đại diện và mức đọc riêng. Tối đa $max người đọc trên thiết bị này với Premium.';
  }

  @override
  String get profileAdd => 'Thêm người đọc';

  @override
  String get profileEdit => 'Sửa người đọc';

  @override
  String get profileRemove => 'Xoá';

  @override
  String profileRemoveTitle(String name) {
    return 'Xoá $name?';
  }

  @override
  String get profileRemoveBody =>
      'Tên, hình đại diện và mức đọc sẽ bị xoá khỏi thiết bị này. Bài đã lưu vẫn còn.';

  @override
  String get profileNameLabel => 'Tên';

  @override
  String get profileNameHint => 'Tên hoặc biệt danh';

  @override
  String get profilePicture => 'Hình đại diện';

  @override
  String profilePictureOption(int number) {
    return 'Hình $number';
  }

  @override
  String get profileSave => 'Lưu';

  @override
  String get premiumTitle => 'Pocket Premium';

  @override
  String get premiumBadge => 'Premium';

  @override
  String get premiumHeadline => 'Thêm nhiều điều để khám phá cho cả gia đình';

  @override
  String get premiumReasonProfiles => 'Thêm người đọc với Premium';

  @override
  String get premiumReasonGuides => 'Tải mọi cẩm nang với Premium';

  @override
  String get premiumSubtitle => 'Mọi thứ trong bản miễn phí, cộng thêm:';

  @override
  String get premiumBenefitProfiles => 'Tối đa 5 người đọc';

  @override
  String get premiumBenefitProfilesBody =>
      'Mỗi bé có tên, hình đại diện và mức đọc riêng.';

  @override
  String get premiumBenefitOffline => 'Mọi cẩm nang ngoại tuyến';

  @override
  String get premiumBenefitOfflineBody =>
      'Tải cẩm nang theo chủ đề cho chuyến đi, lớp học và những ngày ngoài trời.';

  @override
  String get premiumBenefitSupport => 'Không bao giờ có quảng cáo';

  @override
  String get premiumBenefitSupportBody =>
      'Gói đăng ký giúp chúng tôi viết thêm bài và vẽ thêm tranh.';

  @override
  String get premiumPlanFamilyAnnual => 'Gia đình, theo năm';

  @override
  String get premiumPlanMonthly => 'Gia đình, theo tháng';

  @override
  String get premiumYear => 'mỗi năm';

  @override
  String get premiumMonth => 'mỗi tháng';

  @override
  String premiumSave(int percent) {
    return 'Tiết kiệm $percent%';
  }

  @override
  String premiumTrialDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Miễn phí $days ngày',
    );
    return '$_temp0';
  }

  @override
  String premiumPerMonth(String price) {
    return '$price/tháng';
  }

  @override
  String premiumPerYear(String price) {
    return '$price/năm';
  }

  @override
  String premiumTrialThen(int days, String price) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Miễn phí $days ngày, sau đó $price',
    );
    return '$_temp0';
  }

  @override
  String premiumStartTrial(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Dùng thử miễn phí $days ngày',
    );
    return '$_temp0';
  }

  @override
  String get premiumSubscribe => 'Đăng ký';

  @override
  String get premiumAutoRenewTerms =>
      'Tự động gia hạn cho đến khi bạn huỷ. Hãy huỷ trong phần cài đặt App Store hoặc Google Play ít nhất 24 giờ trước khi hết kỳ. Thanh toán qua tài khoản cửa hàng của bạn.';

  @override
  String get premiumRestore => 'Khôi phục giao dịch';

  @override
  String get premiumTerms => 'Điều khoản sử dụng';

  @override
  String get premiumPrivacy => 'Chính sách quyền riêng tư';

  @override
  String get premiumStoreUnavailable =>
      'Cửa hàng hiện chưa sẵn sàng. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get premiumOn => 'Premium đang bật';

  @override
  String get premiumOnShort => 'Đang bật';

  @override
  String get premiumTileUpsell => 'Tối đa 5 người đọc và cẩm nang ngoại tuyến';

  @override
  String get premiumOnTrial => 'Đang dùng thử miễn phí';

  @override
  String get premiumFamilyShared => 'Được chia sẻ qua Chia sẻ trong gia đình';

  @override
  String premiumRenewsOn(String date) {
    return 'Gia hạn ngày $date';
  }

  @override
  String premiumEndsOn(String date) {
    return 'Kết thúc ngày $date';
  }

  @override
  String get premiumOnAccount => 'Đi kèm tài khoản gia đình của bạn';

  @override
  String get premiumManagedElsewhere =>
      'Gói này được quản lý ở nơi đã đăng ký, không phải trong kho ứng dụng.';

  @override
  String get premiumManage => 'Quản lý gói đăng ký';

  @override
  String get premiumNoticePurchased => 'Chào mừng bạn đến với Premium!';

  @override
  String get premiumNoticeRestored => 'Đã khôi phục Premium.';

  @override
  String get premiumNoticeNothingToRestore =>
      'Không tìm thấy gói đăng ký nào còn hiệu lực cho tài khoản cửa hàng này.';

  @override
  String get premiumNoticePending =>
      'Đang chờ phê duyệt. Premium sẽ bật khi được duyệt.';

  @override
  String get premiumNoticeFailed =>
      'Giao dịch chưa thành công. Bạn chưa bị trừ tiền.';

  @override
  String get premiumNoticeCheckFailed =>
      'Chưa xác nhận được giao dịch. Ứng dụng sẽ kiểm tra lại khi có mạng.';

  @override
  String get guidesTitle => 'Cẩm nang';

  @override
  String get guidesSubtitle => 'Tải cẩm nang về và đọc không cần internet.';

  @override
  String get guidesSeeAll => 'Xem tất cả';

  @override
  String get guidesOffline =>
      'Bạn đang ngoại tuyến. Các cẩm nang này đã được lưu trên thiết bị.';

  @override
  String guideArticleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bài viết',
    );
    return '$_temp0';
  }

  @override
  String get guideFree => 'Miễn phí';

  @override
  String get guideSaved => 'Đã lưu';

  @override
  String get guideUpdateAvailable => 'Có bản cập nhật';

  @override
  String get guideDownloading => 'Đang tải…';

  @override
  String get guideDownload => 'Tải về để đọc ngoại tuyến';

  @override
  String get guideUnlock => 'Mở khoá với Premium';

  @override
  String get guideUpdate => 'Cập nhật';

  @override
  String get guideRemove => 'Xoá bản tải về';

  @override
  String get guideSavedHint => 'Đã lưu trên thiết bị này.';

  @override
  String get guideInThisGuide => 'Trong cẩm nang này';

  @override
  String get guideDownloadFailed =>
      'Chưa tải xong. Hãy kiểm tra kết nối và thử lại.';

  @override
  String get answerLabel => 'Trả lời nhanh';

  @override
  String get answerReadMore => 'Đọc bài viết';

  @override
  String get pathsTitle => 'Lộ trình học';

  @override
  String get pathsSubtitle =>
      'Vài bài viết nối tiếp nhau, từ bước đầu đến bức tranh lớn.';

  @override
  String pathProgress(int done, int total) {
    return 'Đã đọc $done/$total';
  }

  @override
  String get pathComplete => 'Hoàn thành!';

  @override
  String get pathCompleteTitle => 'Em đã hoàn thành lộ trình này!';

  @override
  String get pathCompleteBody =>
      'Đã đọc hết các bài. Thử làm câu đố, hoặc chọn lộ trình khác nhé.';

  @override
  String get pathStart => 'Bắt đầu lộ trình';

  @override
  String pathContinue(String title) {
    return 'Tiếp theo: $title';
  }

  @override
  String get pathUnlock => 'Mở khoá với Premium';

  @override
  String get pathQuiz => 'Tự kiểm tra';

  @override
  String get pathStepDone => 'Đã đọc';

  @override
  String get premiumReasonPaths => 'Theo mọi lộ trình học với Premium';

  @override
  String streakDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Chuỗi $days ngày',
    );
    return '$_temp0';
  }

  @override
  String get streakDoneToday => 'Hôm nay em đã đọc rồi. Hẹn gặp lại ngày mai!';

  @override
  String get streakReadToday => 'Đọc một bài hôm nay để giữ chuỗi nhé.';

  @override
  String get streakHowItWorks =>
      'Đọc xong một bài hoặc làm xong một câu đố trong ngày là được tính. Lỡ một ngày? Mỗi tuần có một ngày nghỉ mà chuỗi không bị mất.';

  @override
  String get reminderTitle => 'Nhắc nhở hằng ngày';

  @override
  String get reminderOff => 'Tắt';

  @override
  String reminderAt(String time) {
    return 'Mỗi ngày lúc $time';
  }

  @override
  String get reminderChangeTime => 'Đổi giờ';

  @override
  String get reminderPickTime => 'Nhắc lúc';

  @override
  String get reminderNotAllowed =>
      'Thông báo của ứng dụng đang tắt. Hãy bật trong phần cài đặt của điện thoại.';

  @override
  String get reminderNotificationTitle => 'Có điều mới để khám phá';

  @override
  String get reminderNotificationBody =>
      'Điều thú vị hôm nay đang chờ em trong Pocket Encyclopedia.';

  @override
  String get shareTitle => 'Chia sẻ một điều thú vị';

  @override
  String get shareButton => 'Chia sẻ';

  @override
  String get shareDidYouKnow => 'Em có biết?';

  @override
  String shareFrom(String title) {
    return 'Từ bài: $title';
  }

  @override
  String shareText(String label, String value, String title) {
    return '$label: $value. Từ bài \"$title\" trong Pocket Encyclopedia.';
  }

  @override
  String get shareFailed => 'Chưa chia sẻ được. Hãy thử lại nhé.';

  @override
  String get bilingualTitle => 'Đọc song ngữ';

  @override
  String get bilingualShowEnglish => 'Hiện tiếng Anh dưới mỗi đoạn';

  @override
  String get bilingualShowVietnamese => 'Hiện tiếng Việt dưới mỗi đoạn';

  @override
  String get picturesTitle => 'Khám phá qua hình ảnh';

  @override
  String get picturesSubtitle =>
      'Chạm vào các nhãn trong tranh và chơi \"tìm đúng chỗ\".';

  @override
  String get picturesEmpty => 'Chưa có tranh có nhãn. Hãy quay lại sau nhé.';

  @override
  String picturesLabels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nhãn',
    );
    return '$_temp0';
  }

  @override
  String picturesLabelsAndGame(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nhãn · tìm đúng chỗ',
    );
    return '$_temp0';
  }

  @override
  String get picturesTapHint => 'Chạm vào một nhãn để tìm hiểu thêm.';

  @override
  String get findItTitle => 'Tìm đúng chỗ';

  @override
  String get findItPlay => 'Chơi \"tìm đúng chỗ\"';

  @override
  String findItProgress(int current, int total) {
    return '$current/$total';
  }

  @override
  String findItPrompt(String label) {
    return 'Tìm: $label';
  }

  @override
  String get findItTap => 'Chạm vào đúng chỗ trong tranh.';

  @override
  String get findItTryAgain => 'Chưa đúng. Thử lại nhé!';

  @override
  String get findItHint => 'Gợi ý: hãy nhìn trong vòng tròn.';

  @override
  String get findItDoneTitle => 'Tìm được hết rồi!';

  @override
  String findItDoneBody(int firstTry, int total) {
    return 'Em tìm đúng ngay lần đầu $firstTry/$total nhãn.';
  }

  @override
  String get findItAgain => 'Chơi lại';

  @override
  String get reportTitle => 'Báo cáo gia đình';

  @override
  String get reportHint => 'Mỗi người đọc đã khám phá gì trong tuần';

  @override
  String get reportIntro =>
      'Bảy ngày gần nhất của từng người đọc trên điện thoại này. Thông tin chỉ nằm trên thiết bị.';

  @override
  String reportActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã đọc $count ngày',
      zero: 'Chưa có ngày đọc nào',
    );
    return '$_temp0';
  }

  @override
  String reportArticlesRead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã đọc xong $count bài',
      zero: 'Chưa đọc xong bài nào',
    );
    return '$_temp0';
  }

  @override
  String reportAndMore(int count) {
    return 'và $count bài khác';
  }

  @override
  String reportQuizzes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đã làm xong $count câu đố',
    );
    return '$_temp0';
  }

  @override
  String reportNothingYet(String name) {
    return 'Tuần này $name chưa đọc xong bài nào.';
  }

  @override
  String get reportTalkTitle => 'Cùng trò chuyện';

  @override
  String reportTalkQuestion(String name, String fact, String title) {
    return 'Hỏi $name: \"$fact?\" (từ bài $title)';
  }

  @override
  String reportTalkAnswer(String answer) {
    return 'Đáp án: $answer';
  }

  @override
  String get reportShowAnswer => 'Xem đáp án';
}
