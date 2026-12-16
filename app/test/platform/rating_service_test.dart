import 'package:flutter_test/flutter_test.dart';
import 'package:tehillah/platform/rating_service.dart';

void main() {
  test('the Amazon build has no rating dialog and says so', () async {
    expect(await RatingService().requestReview(), isFalse);
  });
}
