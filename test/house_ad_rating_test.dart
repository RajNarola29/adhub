import 'package:adhub/adplugin/Ads/HouseAd/house_ad_stars.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app entries show their rating, with or without a type', () {
    expect(houseAdRating({'rating': '4.5'}), 4.5);
    expect(houseAdRating({'type': 'app', 'rating': 3}), 3);
  });

  test('links never show stars', () {
    for (final type in ['website', 'youtube', 'video', 'discord']) {
      expect(houseAdRating({'type': type, 'rating': '4.5'}), isNull);
    }
  });

  test('no usable rating means no stars', () {
    expect(houseAdRating({}), isNull);
    expect(houseAdRating({'rating': ''}), isNull);
    expect(houseAdRating({'rating': 'abc'}), isNull);
    expect(houseAdRating({'rating': 'NaN'}), isNull);
  });

  test('rating is limited to 0-5', () {
    expect(houseAdRating({'rating': '9'}), 5);
    expect(houseAdRating({'rating': '-1'}), 0);
  });
}
