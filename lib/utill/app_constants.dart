import '../common/enums/local_caches_type_enum.dart';
import '../common/models/language_model.dart';
import '../common/enums/app_mode_enum.dart';
import 'images.dart';

class AppConstants {
  static const String appName = 'Jebnah';
  static const String appVersion = '1.2.2';

  /// Flutter Sdk : 3.38.5
  static const AppMode appMode = AppMode.release;
  static const LocalCachesTypeEnum cachesType = LocalCachesTypeEnum.all;
  static const String fontFamily = 'Cairo';
  static const String baseUrl = 'https://jebnah.com';
  static const String webHostUrl = 'https://jebnah.com';

  // static const String baseUrl = 'http://10.0.2.2/work/jbnh';
  // static const String webHostUrl = 'https://10.0.2.2/work/jbnh';
  static const String googleServerClientId = '3';

  /// find that in android/app/google-services.json || use client_type 3
  static const String configUri = '/api/v1/config';
  static const String bannerUri = '/api/v1/banners';
  // Brand constants
  static const String brandUri = '/api/v1/brands';
  static const String featuredBrandUri = '/api/v1/brands/featured';
  static const String brandDetailsUri = '/api/v1/brands/details';
  static const String brandProductsUri = '/api/v1/brands/products';

  // Seller constants
  static const String sellerUri = '/api/v1/sellers';
  static const String featuredSellerUri = '/api/v1/sellers/featured';
  static const String sellerDetailsUri = '/api/v1/sellers/';
  static const String sellerProductsUri = '/api/v1/sellers/';

  static const String categoryUri = '/api/v1/categories';
  static const String subCategoryUri = '/api/v1/categories/childes/';
  static const String categoryProductUri = '/api/v1/categories/products/';
  static const String dailyItemUri = '/api/v1/products/daily-needs';
  static const String searchProductUri = '/api/v1/products/details/';
  static const String relatedProductsUri = '/api/v1/products/related-products/';
  static const String searchUri = '/api/v1/products/search';
  static const String searchByImageUri = '/api/v1/products/search-by-image';
  static const String messageUri = '/api/v1/customer/message/get';
  static const String notificationUri = '/api/v1/notifications';
  static const String registerUri = '/api/v1/auth/register';
  static const String loginUri = '/api/v1/auth/login';
  static const String forgetPasswordUri = '/api/v1/auth/forgot-password';
  static const String resetPasswordUri = '/api/v1/auth/reset-password';
  static const String checkPhoneUri = '/api/v1/auth/check-phone?phone=';
  static const String verifyPhoneUri = '/api/v1/auth/verify-phone';
  static const String verifyOtpUri = '/api/v1/auth/verify-otp';
  static const String checkEmailUri = '/api/v1/auth/check-email';
  static const String verifyEmailUri = '/api/v1/auth/verify-email';
  static const String verifyTokenUri = '/api/v1/auth/verify-token';
  static const String productDetailsUri = '/api/v1/products/details/';
  static const String submitReviewUri = 'api/v1/products/reviews/submit';
  static const String getReview = '/api/v1/products/reviews/';
  static const String couponUri = '/api/v1/coupon/list';
  static const String couponApplyUri = '/api/v1/coupon/apply?code=';
  static const String customerInfoUri = '/api/v1/customer/info';
  static const String updateProfileUri = '/api/v1/customer/update-profile';
  static const String addressListUri = '/api/v1/customer/address/list';
  static const String removeAddressUri =
      '/api/v1/customer/address/delete?address_id=';
  static const String addAddressUri = '/api/v1/customer/address/add';
  static const String updateAddressUri = '/api/v1/customer/address/update/';
  static const String orderListUri = '/api/v1/customer/order/list';
  static const String orderCancelUri = '/api/v1/customer/order/cancel';
  static const String orderDetailsUri = '/api/v1/customer/order/details';
  static const String trackUri = '/api/v1/customer/order/track';
  static const String placeOrderUri = '/api/v1/customer/order/place';
  static const String placeDigitalOrder = '/api/v1/customer/payment-mobile';
  static const String lastLocationUri =
      '/api/v1/delivery-man/last-location?deliveryman_id=';
  static const String timeslotUri = '/api/v1/timeSlot';
  static const String tokenUri = '/api/v1/customer/cm-firebase-token';
  static const String reviewUri = '/api/v1/products/reviews/submit';
  static const String deliveryManReviewUri =
      '/api/v1/delivery-man/reviews/submit';
  static const String distanceMatrixUri = '/api/v1/mapapi/distance-api';
  static const String searchLocationUri =
      '/api/v1/mapapi/place-api-autocomplete';
  static const String placeDetailsUri = '/api/v1/mapapi/place-api-details';
  static const String geocodeUri = '/api/v1/mapapi/geocode-api';
  static const String emailSubscribeUri = '/api/v1/subscribe-newsletter';
  static const String customerRemove = '/api/v1/customer/remove-account';
  static const String walletTransactionUrl =
      '/api/v1/customer/wallet-transactions';
  static const String loyaltyTransactionUrl =
      '/api/v1/customer/loyalty-point-transactions';
  static const String loyaltyPointTransferUrl =
      '/api/v1/customer/transfer-point-to-wallet';
  static const String flashDealUri = '/api/v1/flash-deals';
  static const String featuredProduct = '/api/v1/products/featured';
  static const String mostReviewedProduct = '/api/v1/products/most-reviewed';
  static const String addGuest = '/api/v1/guest/add';
  static const String offlinePaymentMethod =
      '/api/v1/offline-payment-method/list';
  static const String walletBonusListUrl = '/api/v1/customer/bonus/list';
  static const String lastOrderedAddress =
      '/api/v1/customer/last-ordered-address';
  static const String firebaseAuthVerify = '/api/v1/auth/firebase-auth-verify';
  static const String changeLanguage = '/api/v1/customer/change-language';
  static const String allProductList = '/api/v1/products/all';
  static const String registerWithOtp = '/api/v1/auth/registration-with-otp';
  static const String existingAccountCheck =
      '/api/v1/auth/existing-account-check';
  static const String registerWithSocialMedia =
      '/api/v1/auth/registration-with-social-media';
  static const String getDeliveryInfo = '/api/v1/config/delivery-fee';
  static const String verifyProfileInfo =
      '/api/v1/customer/verify-profile-info';

  static const String storeOfflineData =
      '/api/v1/customer/order/store-offline-data';
  static const String switchPaymentMethod =
      '/api/v1/customer/order/switch-payment-method';
  static const String digitalPaymentResponse =
      '/api/v1/customer/order/switch-digital-payment-response';

  static const String addFundWallet = '/api/v1/customer/add-fund-wallet';
  static const String offlineAddFundWallet = '/api/v1/customer/wallet/offline-add-fund';

  //MESSAGING
  static const String getDeliveryManMessageUri =
      '/api/v1/customer/message/get-order-message';
  static const String getAdminMessageUrl =
      '/api/v1/customer/message/get-admin-message';
  static const String sendMessageToAdminUrl =
      '/api/v1/customer/message/send-admin-message';
  static const String sendMessageToDeliveryManUrl =
      '/api/v1/customer/message/send/customer';
  static const String wishListUri = '/api/v1/products/favorite';
  static const String socialLogin = '/api/v1/auth/social-customer-login';

  // Shared Key
  static const String theme = 'theme';
  static const String token = 'token';
  static const String countryCode = 'country_code';
  static const String languageCode = 'language_code';
  static const String cartList = 'cart_list';
  static const String userAddress = 'user_address';

  static const String searchAddress = 'search_address';
  static const String topic = 'Jebnah';
  static const String onBoardingSkip = 'on_boarding_skip';
  static const String placeOrderData = 'place_order_data';
  static const String savedPaymentMethodIndex = 'saved_payment_method_index';
  static const String savedPaymentMethodData = 'saved_payment_method_data';
  static const String savedPaymentType = 'saved_payment_type';
  static const String savedOfflineMethodData = 'saved_offline_method_data';
  static const String cookingManagement = 'cookies_management';
  static const String userLogData = 'user_log_data';
  static const String guestId = 'guest_id';
  static const String currency = 'currency_code';
  static const String lastIncompleteOfflineBookingId =
      'last_incomplete_offline_order_id';
  static const String readNotificationIds = 'read_notification_ids';
  static const String deletedNotificationIds = 'deleted_notification_ids';

  static List<LanguageModel> languages = [
    LanguageModel(
      imageUrl: Images.arabicFlag,
      languageName: 'العربية',
      countryCode: 'SA',
      languageCode: 'ar',
    ),
    LanguageModel(
      imageUrl: Images.englandFlag,
      languageName: 'English',
      countryCode: 'US',
      languageCode: 'en',
    ),
  ];

  /// Allowed image file extensions for upload
  static const List<String> allowedImageExtensions = [
    'png',
    'jpg',
    'jpeg',
    'gif',
    'webp',
  ];

  /// Default image quality for image picker (0-100)
  static const int defaultImageQuality = 80;

  static final List<Map<String, String>> walletTransactionSortingList = [
    {'title': 'all_transactions', 'value': 'all'},
    {'title': 'order_transactions', 'value': 'order_place'},
    {
      'title': 'converted_from_loyalty_point',
      'value': 'loyalty_point_to_wallet',
    },
    {'title': 'added_via_payment_method', 'value': 'add_fund'},
    {'title': 'earned_by_referral', 'value': 'referral_order_place'},
    {'title': 'earned_by_bonus', 'value': 'add_fund_bonus'},
    {'title': 'added_by_admin', 'value': 'add_fund_by_admin'},
  ];
}
