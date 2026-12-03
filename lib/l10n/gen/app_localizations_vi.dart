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
}
