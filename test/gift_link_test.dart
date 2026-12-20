import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/gift/gift_link.dart';

void main() {
  test('a link round-trips the city and message', () {
    final link = GiftLink.build('rome', 'Buon Natale! ❄️ See you soon');
    expect(link.host, 'leotolotti.github.io');
    final gift = GiftLink.parse(link)!;
    expect(gift.cityId, 'rome');
    expect(gift.message, 'Buon Natale! ❄️ See you soon');
  });

  test('an empty message leaves msg out of the link', () {
    final link = GiftLink.build('tokyo', '   ');
    expect(link.queryParameters.containsKey('msg'), isFalse);
    expect(GiftLink.parse(link)!.message, isNull);
  });

  test('unknown or missing cities are not a gift', () {
    expect(GiftLink.parse(Uri.parse('https://x.test/?city=atlantis')), isNull);
    expect(GiftLink.parse(Uri.parse('https://x.test/?msg=hi')), isNull);
    expect(GiftLink.parse(Uri.parse('https://x.test/')), isNull);
  });

  test('messages are cleaned and capped', () {
    final long = 'a' * 500;
    expect(GiftLink.clean(long).length, GiftLink.maxMessageLength);
    expect(GiftLink.clean('  hi\u0000 \t there  '), 'hi there');
    expect(GiftLink.clean('one\n\n\n\ntwo'), 'one\n\ntwo');
  });

  test('a message cut at the limit keeps emoji whole', () {
    final text = '${'a' * 139}❄️';
    final cleaned = GiftLink.clean(text);
    expect(cleaned.runes.length, lessThanOrEqualTo(GiftLink.maxMessageLength));
    expect(cleaned.codeUnits.last, isNot(inInclusiveRange(0xD800, 0xDBFF)));
  });
}
