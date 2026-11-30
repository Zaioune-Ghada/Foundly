/// Builds the public finder URL encoded inside a tag QR code.
///
/// Agreed contract with the Finder Portal work: the QR only carries the tag id,
/// never personal data. The domain is the Firebase Hosting site until a custom
/// domain is mapped.
class QrService {
  QrService._();

  static const String finderBaseUrl = 'https://foundly-mobile.web.app';

  static String finderUrl(String tagId) => '$finderBaseUrl/t/$tagId';
}
