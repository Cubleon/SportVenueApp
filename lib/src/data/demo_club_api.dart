import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'api_client.dart';

/// The club's name in the demo.
const demoClubName = 'Спортклуб «Арена»';

/// The club cabinet of the demo build: a club with three venues and a week
/// of free time, kept in memory and answered here instead of by a server.
/// Every change lasts until the page is reloaded.
SportVenueApiClient buildDemoClubApi({DateTime? now}) {
  final clubs = <Map<String, dynamic>>[
    {
      'id': 'club-1',
      'name': demoClubName,
      'address': 'Москва, ул. Лужники, 24',
      'city_id': 'moscow',
      'description': 'Теннис и командные игры каждый день.',
      'geo_lat': 55.715,
      'geo_lng': 37.555,
    },
  ];
  final venues = <Map<String, dynamic>>[
    {
      'id': 'v1',
      'club_id': 'club-1',
      'name': 'Теннисный корт №1',
      'sport_ids': ['tennis'],
      'base_price_per_hour': 2500,
      'capacity_min': 1,
      'capacity_max': 4,
      'description': 'Крытый корт, хард.',
    },
    {
      'id': 'v2',
      'club_id': 'club-1',
      'name': 'Теннисный корт №2',
      'sport_ids': ['tennis'],
      'base_price_per_hour': 2200,
      'capacity_min': 1,
      'capacity_max': 4,
      'description': '',
    },
    {
      'id': 'v3',
      'club_id': 'club-1',
      'name': 'Футбольное поле',
      'sport_ids': ['football'],
      'base_price_per_hour': 6000,
      'capacity_min': 6,
      'capacity_max': 14,
      'description': '',
    },
  ];
  final windows = <Map<String, dynamic>>[];
  final t = (now ?? DateTime.now()).toUtc().add(const Duration(days: 1));
  for (var i = 0; i < 5; i++) {
    for (final v in ['v1', 'v2']) {
      final s = DateTime.utc(t.year, t.month, t.day + i, 6);
      windows.add({
        'id': 'w$v$i',
        'venue_id': v,
        'starts_at': s.toIso8601String(),
        'ends_at': s.add(const Duration(hours: 13)).toIso8601String(),
      });
    }
  }
  var seq = 0;
  http.Response json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
  bool overlaps(String venueId, DateTime s, DateTime e) => windows.any(
    (w) =>
        w['venue_id'] == venueId &&
        DateTime.parse(w['starts_at'] as String).isBefore(e) &&
        DateTime.parse(w['ends_at'] as String).isAfter(s),
  );

  return SportVenueApiClient(
    baseUrl: 'https://demo.invalid/api/v1',
    initialTokens: ApiTokenPair(
      accessToken: 'demo',
      refreshToken: 'demo',
      tokenType: 'bearer',
      expiresAt: DateTime.utc(2099),
    ),
    httpClient: MockClient((request) async {
      await Future<void>.delayed(const Duration(milliseconds: 150));
      final seg = request.url.pathSegments
          .skipWhile((s) => s != 'v1')
          .skip(1)
          .toList();
      final m = request.method;
      final body = request.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(request.body) as Map<String, dynamic>;
      if (seg.join('/') == 'sports') {
        return json([
          {'id': 'tennis', 'name': 'Теннис'},
          {'id': 'football', 'name': 'Футбол'},
          {'id': 'padel', 'name': 'Падел'},
          {'id': 'basketball', 'name': 'Баскетбол'},
          {'id': 'volleyball', 'name': 'Волейбол'},
        ]);
      }
      if (seg.length < 2 || seg[0] != 'club')
        return json({'detail': 'Not Found'}, 404);
      // club/clubs, club/clubs/{id}, club/clubs/{id}/venues
      if (seg[1] == 'clubs') {
        if (seg.length == 2 && m == 'GET') return json(clubs);
        if (seg.length == 2 && m == 'POST') {
          final c = {'id': 'club-${++seq}', ...body};
          clubs.add(c);
          return json(c);
        }
        final club = clubs.where((c) => c['id'] == seg[2]).firstOrNull;
        if (club == null) return json({'detail': 'Not Found'}, 404);
        if (seg.length == 3 && m == 'PATCH') {
          club.addAll(body);
          return json(club);
        }
        if (seg.length == 3 && m == 'DELETE') {
          final ids = venues
              .where((v) => v['club_id'] == club['id'])
              .map((v) => v['id'])
              .toSet();
          clubs.remove(club);
          venues.removeWhere((v) => ids.contains(v['id']));
          windows.removeWhere((w) => ids.contains(w['venue_id']));
          return http.Response('', 204);
        }
        if (seg.length == 4 && seg[3] == 'venues' && m == 'POST') {
          final v = {'id': 'v-${++seq}', 'club_id': club['id'], ...body};
          venues.add(v);
          return json(v);
        }
      }
      if (seg[1] == 'venues') {
        if (seg.length == 2 && m == 'GET') return json(venues);
        final venue = venues.where((v) => v['id'] == seg[2]).firstOrNull;
        if (venue == null) return json({'detail': 'Not Found'}, 404);
        if (seg.length == 3 && m == 'PATCH') {
          venue.addAll(body);
          return json(venue);
        }
        if (seg.length == 3 && m == 'DELETE') {
          venues.remove(venue);
          windows.removeWhere((w) => w['venue_id'] == venue['id']);
          return http.Response('', 204);
        }
        if (seg.length >= 4 && seg[3] == 'availability') {
          if (seg.length == 4 && m == 'GET') {
            return json(
              windows.where((w) => w['venue_id'] == venue['id']).toList(),
            );
          }
          if (seg.length == 4 && m == 'POST') {
            final s = DateTime.parse(body['starts_at'] as String);
            final e = DateTime.parse(body['ends_at'] as String);
            if (overlaps(venue['id'] as String, s, e))
              return json({'detail': 'Overlap'}, 409);
            final w = {'id': 'w-${++seq}', 'venue_id': venue['id'], ...body};
            windows.add(w);
            return json(w);
          }
          if (seg.length == 5 && m == 'DELETE') {
            windows.removeWhere((w) => w['id'] == seg[4]);
            return http.Response('', 204);
          }
        }
      }
      return json({'detail': 'Not Found'}, 404);
    }),
  );
}
