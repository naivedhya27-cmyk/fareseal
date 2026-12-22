import 'dart:async';
import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../app/accounts.dart';
import '../app/api_error.dart';
import '../app/app_data.dart';
import '../app/meter_service.dart';
import '../app/office_service.dart';
import '../app/qr_svg.dart';
import '../generated/protocol.dart';
import '../rules/receipt.dart';
import 'rate_limit.dart';

/// One request, with what the handlers need from it.
class Call {
  Call(this.session, this.request, this.token);

  final Session session;
  final Request request;
  final String? token;
  Vehicle? _vehicle;
  Map<String, dynamic> body = const {};

  Vehicle get vehicle => _vehicle ?? (throw signInFirst);
  String path(Symbol name) => request.pathParameters.raw[name] ?? '';
  String text(String key) {
    final v = body[key];
    return v is String ? v : throw badInput('"$key" is missing.');
  }

  /// The caller's address, as the proxy in front of the server reports it.
  String get address =>
      request.headers['x-forwarded-for']?.firstOrNull
          ?.split(',')
          .first
          .trim() ??
      request.connectionInfo.remote.address.toString();
}

enum Needs { nobody, crew, office }

/// The JSON API of the phone meter, the receipt page and the office page.
class ApiRoutes extends Route {
  ApiRoutes() : super(methods: const {Method.get, Method.post});

  static const _maxBody = 400 * 1024;

  // On a mobile network many phones share one address, and a sender can make
  // one up. So these only slow a flood down. What guards a PIN is the lock on
  // the account.
  final _signIns = RateLimit(60, const Duration(minutes: 5));
  final _registrations = RateLimit(60, const Duration(minutes: 30));
  final _quotes = RateLimit(120, const Duration(minutes: 5));
  final _reports = RateLimit(60, const Duration(minutes: 30));

  @override
  void injectIn(RelicRouter router) {
    router
      ..post('/register', _on(_register, Needs.nobody))
      ..post('/signin', _on(_signIn, Needs.nobody))
      ..post('/signout', _on(_signOut, Needs.nobody))
      ..get('/me', _on(_me, Needs.nobody))
      ..post('/erase', _on(_erase, Needs.crew))
      ..get('/cards', _on(_cards, Needs.nobody))
      ..get('/places', _on(_places, Needs.crew))
      ..get('/replays', _on(_replays, Needs.crew))
      ..post('/device', _on(_device, Needs.crew))
      ..post('/quote', _on(_quote, Needs.crew))
      ..get('/trips', _on(_trips, Needs.crew))
      ..post('/trips', _on(_open, Needs.crew))
      ..get('/trips/:token', _on(_trip, Needs.crew))
      ..post('/trips/:token/events', _on(_events, Needs.crew))
      ..post('/trips/:token/close', _on(_close, Needs.crew))
      ..post('/trips/:token/seal', _on(_seal, Needs.crew))
      ..get('/receipts/:token', _on(_receipt, Needs.nobody))
      ..get('/receipts/:token/upi.svg', _on(_upiCode, Needs.nobody))
      ..get('/receipts/:token/link.svg', _on(_linkCode, Needs.nobody))
      ..post('/receipts/:token/report', _on(_report, Needs.nobody))
      ..get('/office', _on(_office, Needs.office))
      ..get('/office/trips.csv', _on(_officeCsv, Needs.office));
  }

  @override
  Future<Result> handleCall(Session session, Request request) async =>
      _json({'error': 'not_found'}, status: 404);

  Handler _on(Future<Result> Function(Call) act, Needs needs) =>
      (Request request) async {
        final session = await request.session;
        final call = Call(session, request, _cookie(request));
        try {
          if (request.method == Method.post) {
            call.body = await _body(request);
          }
          if (needs != Needs.nobody) {
            final v = await Accounts.bySession(session, call.token);
            if (v == null) throw signInFirst;
            final isCrew = v.role == Role.crew;
            if (isCrew != (needs == Needs.crew)) throw notYours;
            call._vehicle = v;
          }
          return await act(call);
        } on ApiError catch (e) {
          return _json({
            'error': e.code,
            'message': e.message,
          }, status: e.status);
        } on MaxBodySizeExceeded {
          return _json({'error': 'too_big'}, status: 413);
        } on Object catch (e, trace) {
          session.log(
            'API call failed',
            level: LogLevel.error,
            exception: e,
            stackTrace: trace,
          );
          return _json({'error': 'server'}, status: 500);
        }
      };

  static String? _cookie(Request request) {
    for (final line in request.headers['cookie'] ?? const <String>[]) {
      for (final part in line.split(';')) {
        final at = part.indexOf('=');
        if (at > 0 && part.substring(0, at).trim() == Accounts.cookieName) {
          return part.substring(at + 1).trim();
        }
      }
    }
    return null;
  }

  /// Reads a JSON object sent by one of FareSeal's own pages.
  static Future<Map<String, dynamic>> _body(Request request) async {
    final site = request.headers['sec-fetch-site']?.firstOrNull;
    if (site != null && site != 'same-origin') throw notYours;
    if (request.mimeType != MimeType.json) throw badInput('Send JSON.');
    final Object? j;
    try {
      j = jsonDecode(await request.readAsString(maxLength: _maxBody));
    } on FormatException {
      throw badInput('That is not JSON.');
    }
    return j is Map<String, dynamic> ? j : throw badInput('Send an object.');
  }

  static Response _json(
    Object? data, {
    int status = 200,
    String? cookie,
  }) => Response(
    status,
    body: Body.fromString(jsonEncode(data), mimeType: MimeType.json),
    headers: Headers.build((h) {
      h['Cache-Control'] = ['no-store'];
      if (cookie != null) h['Set-Cookie'] = [cookie];
    }),
  );

  static String _sessionCookie(String token, Duration age) =>
      '${Accounts.cookieName}=$token; Path=/; Max-Age=${age.inSeconds}; '
      'HttpOnly; Secure; SameSite=Strict';

  // Accounts

  static Map<String, Object?> _account(Vehicle v) => {
    'reg_no': v.regNo,
    'role': v.role,
    'operator': v.operatorName,
    'upi': v.upiId,
    'card': v.cardId,
    'region': AppData.instance.cards[v.cardId]?.regionCode,
  };

  Future<Result> _enter(Call call, Vehicle v) async => _json(
    _account(v),
    cookie: _sessionCookie(
      await Accounts.openSession(call.session, v),
      Accounts.stay,
    ),
  );

  Future<Result> _register(Call call) async {
    _registrations.check(call.address);
    final v = await Accounts.register(
      call.session,
      regNo: call.text('reg_no'),
      cardId: call.text('card'),
      operatorName: call.text('operator'),
      upiId: call.text('upi'),
      pin: call.text('pin'),
    );
    return _enter(call, v);
  }

  Future<Result> _signIn(Call call) async {
    _signIns.check(call.address);
    final v = await Accounts.signIn(
      call.session,
      regNo: call.text('reg_no'),
      pin: call.text('pin'),
    );
    return _enter(call, v);
  }

  Future<Result> _signOut(Call call) async {
    await Accounts.closeSession(call.session, call.token);
    return _json({'ok': true}, cookie: _sessionCookie('', Duration.zero));
  }

  Future<Result> _me(Call call) async {
    final v = await Accounts.bySession(call.session, call.token);
    return _json({'account': v == null ? null : _account(v)});
  }

  Future<Result> _erase(Call call) async {
    // Asked for again, so a phone left open cannot be used to erase.
    final v = await Accounts.signIn(
      call.session,
      regNo: call.vehicle.regNo,
      pin: call.text('pin'),
    );
    await Accounts.erase(call.session, v);
    return _json({'ok': true}, cookie: _sessionCookie('', Duration.zero));
  }

  // The meter

  Future<Result> _cards(Call call) async => Response.ok(
    // The very bytes whose fingerprint is on the receipts.
    body: Body.fromString(
      AppData.instance.cardsText,
      mimeType: MimeType.json,
    ),
    headers: Headers.build((h) => h['Cache-Control'] = ['no-cache']),
  );

  static String _region(Vehicle v) => MeterService.cardOf(v).regionCode;

  Future<Result> _places(Call call) async {
    final q = call.request.queryParameters.raw['q'] ?? '';
    final hits = AppData.instance.findPlaces(_region(call.vehicle), q);
    return _json([for (final p in hits) p.toJson()]);
  }

  Future<Result> _replays(Call call) async {
    final region = _region(call.vehicle);
    return _json([
      for (final r in AppData.instance.replays.values)
        if (r.region == region) r.json,
    ]);
  }

  Future<Result> _device(Call call) async {
    final d = await MeterService.addDevice(
      call.session,
      call.vehicle,
      publicKey: call.text('key'),
      proof: call.text('proof'),
    );
    return _json({'device': d.code});
  }

  Future<Result> _quote(Call call) async {
    _quotes.check(call.address);
    return _json(
      await MeterService.quote(
        call.session,
        call.vehicle,
        from: Spot.parse(call.body['from']),
        to: Spot.parse(call.body['to']),
        concession: call.text('concession'),
      ),
    );
  }

  static Map<String, Object?> _tripJson(Trip t) => {
    'token': t.token,
    'receipt': t.receiptNo,
    'state': t.state,
    'from': t.fromName,
    'to': t.toName,
    'started': indiaTime(t.startedAt),
    'total': t.total,
    'replay': t.replay,
    'notes': t.notes,
  };

  Future<Result> _trips(Call call) async {
    final rows = await Trip.db.find(
      call.session,
      where: (t) => t.vehicleId.equals(call.vehicle.id!),
      orderBy: (t) => t.startedAt.desc(),
      limit: 50,
    );
    return _json([for (final t in rows) _tripJson(t)]);
  }

  Future<Result> _open(Call call) async {
    final code = call.text('device');
    final device = await MeterDevice.db.findFirstRow(
      call.session,
      where: (t) => t.code.equals(code) & t.vehicleId.equals(call.vehicle.id!),
    );
    if (device == null) throw badInput('This phone is not registered.');
    final replay = call.body['replay'] == null ? null : call.text('replay');
    final (trip, line) = await MeterService.open(
      call.session,
      call.vehicle,
      device: device,
      from: replay == null
          ? Spot.parse(call.body['from'])
          : const Spot('', null),
      to: replay == null ? Spot.parse(call.body['to']) : const Spot('', null),
      concession: call.text('concession'),
      replayId: replay,
    );
    return _json({..._tripJson(trip), 'first': line, 'head': trip.chainHead});
  }

  Future<Trip> _ownTrip(Call call) async {
    final trip = await Trip.db.findFirstRow(
      call.session,
      where: (t) =>
          t.token.equals(call.path(#token)) &
          t.vehicleId.equals(call.vehicle.id!),
    );
    return trip ?? (throw notFound);
  }

  Future<Result> _trip(Call call) async {
    final t = await _ownTrip(call);
    return _json({
      ..._tripJson(t),
      'head': t.chainHead,
      'last_seq': t.lastSeq,
      'text': t.receiptText,
    });
  }

  Future<Result> _events(Call call) async {
    final lines = call.body['lines'];
    if (lines is! List) throw badInput('"lines" is missing.');
    final t = await MeterService.addEvents(
      call.session,
      call.vehicle,
      call.path(#token),
      lines,
    );
    return _json({'head': t.chainHead, 'last_seq': t.lastSeq});
  }

  Future<Result> _close(Call call) async {
    final seq = call.body['last_seq'];
    if (seq is! int) throw badInput('"last_seq" is missing.');
    final text = await MeterService.close(
      call.session,
      call.vehicle,
      call.path(#token),
      head: call.text('head'),
      lastSeq: seq,
    );
    return _json({'text': text});
  }

  Future<Result> _seal(Call call) async {
    final t = await MeterService.seal(
      call.session,
      call.vehicle,
      call.path(#token),
      call.text('signature'),
    );
    return _json(_tripJson(t));
  }

  // The receipt, for whoever holds its link

  Future<Result> _receipt(Call call) async {
    final t = await MeterService.linkedTrip(call.session, call.path(#token));
    if (t.state != TripState.sealed) {
      return _json({'live': await MeterService.live(call.session, t)});
    }
    final device = await MeterDevice.db.findById(call.session, t.deviceId);
    final report = await OverchargeReport.db.findFirstRow(
      call.session,
      where: (r) => r.tripId.equals(t.id!),
    );
    return _json({
      'text': t.receiptText,
      'signature': t.signature,
      'key': device!.publicKey,
      'sealed_at': indiaTime(t.sealedAt!),
      'lines': await MeterService.lines(call.session, t),
      'server': (await MeterService.verdict(call.session, t)).toJson(),
      'asked': report?.asked,
    });
  }

  static Response _svg(String svg) => Response.ok(
    body: Body.fromString(svg, mimeType: MimeType.parse('image/svg+xml')),
    headers: Headers.build(
      (h) => h['Cache-Control'] = ['private, max-age=600'],
    ),
  );

  Future<Result> _upiCode(Call call) async {
    final t = await MeterService.sealedTrip(call.session, call.path(#token));
    return _svg(qrSvg(jsonDecode(t.receiptText!)['upi'] as String));
  }

  Future<Result> _linkCode(Call call) async {
    final t = await MeterService.linkedTrip(call.session, call.path(#token));
    return _svg(qrSvg('${publicOrigin(call.request)}/r/${t.token}'));
  }

  /// The address people use, which behind a proxy is not the one this
  /// process listens on.
  static String publicOrigin(Request request) {
    final host =
        request.headers['x-forwarded-host']?.firstOrNull ??
        request.headers['host']?.firstOrNull ??
        request.url.authority;
    final local = host.startsWith('localhost') || host.startsWith('127.');
    return '${local ? 'http' : 'https'}://$host';
  }

  Future<Result> _report(Call call) async {
    _reports.check(call.address);
    await MeterService.report(
      call.session,
      call.path(#token),
      call.body['asked'],
    );
    return _json({'ok': true});
  }

  // The transport office

  Future<Result> _office(Call call) async =>
      _json(await OfficeService.overview(call.session, call.vehicle));

  Future<Result> _officeCsv(Call call) async => Response.ok(
    body: Body.fromString(
      await OfficeService.csv(call.session, call.vehicle),
      mimeType: MimeType.parse('text/csv'),
    ),
    headers: Headers.build((h) {
      h['Cache-Control'] = ['no-store'];
      h['Content-Disposition'] = ['attachment; filename="fareseal-trips.csv"'];
    }),
  );
}
