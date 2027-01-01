import 'package:adhub/adplugin/Utils/ad_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('no source set (old configs) follows the screen', () {
    test('missing source', () {
      expect(resolveWidgetAdChoice(globalSource: null, screenValue: 0), AdChoice.google);
      expect(resolveWidgetAdChoice(globalSource: null, screenValue: 1), AdChoice.applovin);
    });
    test('perScreen and unknown text', () {
      expect(resolveWidgetAdChoice(globalSource: 'perScreen', screenValue: 0), AdChoice.google);
      expect(resolveWidgetAdChoice(globalSource: 'hous', screenValue: 1), AdChoice.applovin);
      expect(resolveWidgetAdChoice(globalSource: 5, screenValue: 0), AdChoice.google);
      expect(resolveWidgetAdChoice(globalSource: true, screenValue: 1), AdChoice.applovin);
    });
  });

  group('forced source wins over the screen number', () {
    test('google', () {
      expect(resolveWidgetAdChoice(globalSource: 'google', screenValue: 1), AdChoice.google);
    });
    test('applovin', () {
      expect(resolveWidgetAdChoice(globalSource: 'applovin', screenValue: 0), AdChoice.applovin);
    });
    test('house', () {
      expect(resolveWidgetAdChoice(globalSource: 'house', screenValue: 0), AdChoice.house);
      expect(resolveWidgetAdChoice(globalSource: 'house', screenValue: 1), AdChoice.house);
    });
  });

  group('a screen with no ad stays empty, whatever the source', () {
    for (final source in [null, 'perScreen', 'google', 'applovin', 'house', 'junk']) {
      for (final screen in [null, -1, 2, '0', 'x']) {
        test('source=$source screen=$screen', () {
          expect(resolveWidgetAdChoice(globalSource: source, screenValue: screen), AdChoice.none);
        });
      }
    }
  });

  group('rotation', () {
    var turn = 0;
    AdChoice pick(Object? rotation, {Object? screen = 0}) => resolveWidgetAdChoice(
          globalSource: 'rotation',
          screenValue: screen,
          rotation: rotation,
          nextTurn: () => turn++,
        );
    setUp(() => turn = 0);

    test('steps through the list and starts again', () {
      const list = ['google', 'applovin', 'house', 'none'];
      expect([for (var i = 0; i < 6; i++) pick(list)], [
        AdChoice.google,
        AdChoice.applovin,
        AdChoice.house,
        AdChoice.none,
        AdChoice.google,
        AdChoice.applovin,
      ]);
    });

    test('a screen with no ad uses no turn', () {
      expect(pick(['house', 'google'], screen: -1), AdChoice.none);
      expect(pick(['house', 'google']), AdChoice.house);
    });

    test('unknown steps are skipped', () {
      expect(pick(['junk', 'house']), AdChoice.house);
    });

    test('a missing or unusable list follows the screen', () {
      for (final list in [null, [], ['junk'], 'house']) {
        expect(pick(list), AdChoice.google);
        expect(pick(list, screen: 1), AdChoice.applovin);
      }
      expect(turn, 0);
    });
  });
}
