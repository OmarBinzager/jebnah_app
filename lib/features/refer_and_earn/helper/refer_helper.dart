import '../../../utill/app_constants.dart';

class ReferHelper {
  static String getSignUpLink(String referCode) {
    final String downloadUrl =
        '${AppConstants.webHostUrl}/download?referral_code=$referCode';
    return 'حمّل تطبيق جبناه واستمتع بأسرع تجربة تسوق!\n'
        'لا تنسَ استخدام كود الدعوة الخاص بي عند التسجيل: $referCode\n\n'
        '$downloadUrl';
  }
}
