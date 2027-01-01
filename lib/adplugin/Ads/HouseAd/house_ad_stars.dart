import 'package:flutter/material.dart';

/// Stars to draw for a house ad, or null to draw none. Only app ads have a
/// rating: website, YouTube, video and Discord promos never show stars.
double? houseAdRating(Map ad) {
  if ('${ad['type'] ?? 'app'}' != 'app') return null;
  final rating = double.tryParse('${ad['rating'] ?? ''}');
  if (rating == null || rating.isNaN) return null;
  return rating.clamp(0, 5).toDouble();
}

List<Widget> buildAdStars(double rating, double size) {
  final int full = rating.floor();
  final bool half = (rating - full) >= 0.5;
  final int empty = 5 - full - (half ? 1 : 0);
  return [
    ...List.generate(full, (_) => Icon(Icons.star_rounded, color: Colors.amber, size: size)),
    if (half) Icon(Icons.star_half_rounded, color: Colors.amber, size: size),
    ...List.generate(empty, (_) => Icon(Icons.star_outline_rounded, color: Colors.amber, size: size)),
  ];
}
