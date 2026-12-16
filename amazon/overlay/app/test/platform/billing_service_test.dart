import 'package:flutter_test/flutter_test.dart';
import 'package:tehillah/core/config/app_config.dart';
import 'package:tehillah/core/ports/billing_port.dart';
import 'package:tehillah/platform/billing_service.dart';

import '../fakes/fake_storage.dart';

void main() {
  group('Amazon BillingService', () {
    test('Remove Ads is switched off in this build', () {
      expect(AppConfig.removeAdsOffered, isFalse);
    });

    test('nothing is owned, nothing is priced and a purchase is unavailable', () async {
      final BillingService s = BillingService(FakeStorage());
      await s.initialize();
      expect(await s.currentEntitlement(), EntitlementStatus.notOwned);
      expect(await s.priceLabel(), isNull);
      expect(await s.buyRemoveAds(), PurchaseOutcome.unavailable);
      await s.restore();
      expect(await s.currentEntitlement(), EntitlementStatus.notOwned);
      await s.dispose();
    });
  });
}
