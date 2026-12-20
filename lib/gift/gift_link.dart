import '../scenes/catalog.dart';

/// A globe sent to someone: which city it opens on and an optional message.
class Gift {
  const Gift({required this.cityId, this.message});

  final String cityId;
  final String? message;
}

/// Builds and reads the links that open the web demo on a given city with a
/// message. Everything lives in the query string, so there is no server and
/// nothing is stored anywhere.
abstract final class GiftLink {
  /// Where the web demo is published.
  static final Uri home = Uri.parse(
    'https://leotolotti.github.io/winter-sphere/',
  );

  static const maxMessageLength = 140;

  static Uri build(String cityId, String message, {Uri? base}) {
    final text = clean(message);
    return (base ?? home).replace(
      queryParameters: {'city': cityId, if (text.isNotEmpty) 'msg': text},
    );
  }

  /// Reads a gift from the page address. Returns null when the link does not
  /// name a known city, so a broken or tampered link just opens the app.
  static Gift? parse(Uri uri) {
    final cityId = uri.queryParameters['city'];
    if (cityId == null || !Catalog.scenes.any((s) => s.id == cityId)) {
      return null;
    }
    final text = clean(uri.queryParameters['msg'] ?? '');
    return Gift(cityId: cityId, message: text.isEmpty ? null : text);
  }

  /// Drops control characters, collapses whitespace and caps the length.
  static String clean(String message) {
    final text = message
        .replaceAll(RegExp(r'[\u0000-\u0008\u000B-\u001F\u007F]'), '')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
    final chars = text.runes.toList();
    return chars.length <= maxMessageLength
        ? text
        : String.fromCharCodes(chars.take(maxMessageLength)).trimRight();
  }
}
