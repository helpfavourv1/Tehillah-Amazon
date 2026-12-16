import 'dart:async';

import 'package:tehillah/core/ports/billing_port.dart';
import 'package:tehillah/core/ports/log_port.dart';
import 'package:tehillah/core/ports/storage_port.dart';

/// Billing for the Amazon Appstore build. Remove Ads is not sold here yet
/// (`AppConfig.removeAdsOffered` is false), so nothing is owned, nothing is
/// priced and a purchase attempt answers "unavailable". The Upgrade page reads
/// the same setting and says so plainly.
///
/// The class keeps the name and constructor of the Google Play version, so the
/// app's start-up code is identical in both builds.
final class BillingService implements BillingPort {
  BillingService(StoragePort storage, {LogPort? log}) : _log = log;

  final LogPort? _log;
  final StreamController<EntitlementStatus> _changes = StreamController<EntitlementStatus>.broadcast();

  @override
  Future<void> initialize() async {
    _log?.log(LogLevel.info, 'billing', 'Remove Ads is not sold in this store');
  }

  @override
  Future<String?> priceLabel() async => null;

  @override
  Future<PurchaseOutcome> buyRemoveAds() async => PurchaseOutcome.unavailable;

  @override
  Future<void> restore() async {}

  @override
  Future<EntitlementStatus> currentEntitlement() async => EntitlementStatus.notOwned;

  @override
  Stream<EntitlementStatus> get entitlementChanges => _changes.stream;

  Future<void> dispose() => _changes.close();
}
