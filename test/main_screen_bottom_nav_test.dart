import 'package:flutter_test/flutter_test.dart';
import 'package:jebnah/data/datasource/remote/dio/dio_client.dart';
import 'package:jebnah/features/menu/screens/main_screen.dart';
import 'package:jebnah/features/splash/domain/reposotories/splash_repo.dart';
import 'package:jebnah/features/splash/providers/splash_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _StubDioClient implements DioClient {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'bottom navigation bar shows only on main tabs and hides on My Account sub-screens',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final prefs = await SharedPreferences.getInstance();
      final splash = SplashProvider(
        splashRepo: SplashRepo(
          sharedPreferences: prefs,
          dioClient: _StubDioClient(),
        ),
      );
      splash.initializeScreenList();

      const expectedVisibleTitles = <String>{
        'home',
        'all_categories',
        'shopping_bag',
        'favourite',
        'my_order',
        'live_chat',
        'my_account',
      };

      const expectedHiddenSubScreenTitles = <String>{
        'order_track',
        'address',
        'coupon',
        'wallet',
        'loyalty_point',
        'referAndEarn',
        'terms_and_condition',
        'privacy_policy',
        'about_us',
        'return_policy',
        'refund_policy',
        'cancellation_policy',
        'faq',
        'game_point',
      };

      for (int i = 0; i < splash.screenList.length; i++) {
        final title = splash.screenList[i].title;
        final visible = MainScreen.shouldShowBottomNav(i);
        if (expectedVisibleTitles.contains(title)) {
          expect(visible, isTrue, reason: 'Expected bottom nav on $title ($i)');
        } else {
          expect(
            expectedHiddenSubScreenTitles.contains(title),
            isTrue,
            reason: 'Unexpected screen title $title at index $i',
          );
          expect(visible, isFalse, reason: 'Expected no bottom nav on $title ($i)');
        }
      }

      // Verify back navigation from My Account sub-screens restores My Account tab
      splash.setPageIndex(12); // my_account
      expect(MainScreen.shouldShowBottomNav(splash.pageIndex), isTrue);

      splash.setPageIndex(9); // wallet
      expect(MainScreen.shouldShowBottomNav(splash.pageIndex), isFalse);

      expect(splash.popPageIndex(), isTrue);
      expect(splash.pageIndex, 12);
      expect(MainScreen.shouldShowBottomNav(splash.pageIndex), isTrue);
    },
  );
}
