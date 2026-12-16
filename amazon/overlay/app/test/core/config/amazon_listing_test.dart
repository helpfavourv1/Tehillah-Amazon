import 'package:flutter_test/flutter_test.dart';
import 'package:tehillah/core/config/app_config.dart';

void main() {
  test('updates open this application on the Amazon Appstore', () {
    expect(
      AppConfig.storeListingUrl,
      'https://www.amazon.com/gp/mas/dl/android?p=${AppConfig.applicationId}',
    );
  });
}
