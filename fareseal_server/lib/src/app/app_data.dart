import 'dart:convert';
import 'dart:io';

import '../rules/fare_rules.dart';
import '../rules/seal.dart';

/// A place the crew can pick as a destination.
class Place {
  const Place(this.region, this.name, this.lat, this.lon);
  final String region;
  final String name;
  final double lat;
  final double lon;

  Map<String, Object> toJson() => {'name': name, 'lat': lat, 'lon': lon};
}

/// A real road that the meter can play indoors, with a simulated GPS signal.
class Replay {
  const Replay(this.id, this.region, this.json);
  final String id;
  final String region;
  final Map<String, dynamic> json;
}

/// The files in `assets/`, read once.
class AppData {
  AppData._(
    this.cards,
    this.cardsText,
    this.cardsSha,
    this.places,
    this.replays,
  );

  final Map<String, FareCard> cards;
  final String cardsText;

  /// The fingerprint printed on every receipt, so a changed card shows.
  final String cardsSha;
  final List<Place> places;
  final Map<String, Replay> replays;

  static AppData? _loaded;
  static AppData get instance => _loaded ??= AppData.load('assets');

  static AppData load(String folder) {
    String read(String name) => File('$folder/$name').readAsStringSync();
    final cardsText = read('cards.json');
    final cards = [
      for (final j in jsonDecode(cardsText) as List)
        FareCard.fromJson(j as Map<String, dynamic>),
    ];
    return AppData._(
      {for (final c in cards) c.id: c},
      cardsText,
      sha256Hex(cardsText),
      [
        for (final j in jsonDecode(read('hospitals.json')) as List)
          Place(
            j['r'] as String,
            j['n'] as String,
            (j['lat'] as num).toDouble(),
            (j['lon'] as num).toDouble(),
          ),
      ],
      {
        for (final j in jsonDecode(read('replays.json')) as List)
          j['id'] as String: Replay(
            j['id'] as String,
            j['region'] as String,
            j as Map<String, dynamic>,
          ),
      },
    );
  }

  /// Hospitals in [region] whose name holds every word of [query]; names that
  /// begin with the query come first.
  List<Place> findPlaces(String region, String query, {int limit = 12}) {
    final q = query.toLowerCase().trim();
    final words = q.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];
    final hits = [
      for (final p in places)
        if (p.region == region &&
            words.every((w) => p.name.toLowerCase().contains(w)))
          p,
    ];
    int rank(Place p) => p.name.toLowerCase().startsWith(q) ? 0 : 1;
    hits.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.name.length.compareTo(b.name.length);
    });
    return hits.take(limit).toList();
  }
}
