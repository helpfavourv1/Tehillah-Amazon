import 'package:tehillah/core/ports/log_port.dart';
import 'package:tehillah/core/ports/rating_port.dart';

/// Rating for the Amazon Appstore build. Fire tablets have no in-app rating
/// dialog, so this never shows anything and always answers false. It keeps the
/// name and constructor of the Google Play version so start-up is identical.
final class RatingService implements RatingPort {
  RatingService({LogPort? log}) : _log = log;

  final LogPort? _log;

  @override
  Future<bool> requestReview() async {
    _log?.log(LogLevel.info, 'rating', 'no in-app rating dialog on this store');
    return false;
  }
}
