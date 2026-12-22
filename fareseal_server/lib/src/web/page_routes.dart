import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:serverpod/serverpod.dart';

/// Serves the pages in `web/pages`. The static files live under a path made of
/// their own fingerprint, so a new version is never mixed with an old one and
/// each can be cached for good.
class PageRoute extends Route {
  PageRoute(String file, {this._type = MimeType.html}) : _text = _load(file);

  final String _text;
  final MimeType _type;

  static final String version = _fingerprint(Directory('web/static'));
  static String get staticPath => '/static/$version/';

  static String _load(String file) => File(
    'web/pages/$file',
  ).readAsStringSync().replaceAll('{{v}}', version);

  static String _fingerprint(Directory folder) {
    final files = folder.listSync(recursive: true).whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final all = [
      for (final f in files) ...sha256.convert(f.readAsBytesSync()).bytes,
    ];
    return sha256.convert(all).toString().substring(0, 10);
  }

  @override
  Future<Result> handleCall(Session session, Request request) async =>
      Response.ok(
        body: Body.fromString(_text, mimeType: _type),
        headers: Headers.build((h) => h['Cache-Control'] = ['no-cache']),
      );
}

const _policy =
    "default-src 'none'; script-src 'self'; style-src 'self'; font-src 'self'; "
    "img-src 'self' data:; connect-src 'self'; manifest-src 'self'; "
    "worker-src 'self'; base-uri 'none'; form-action 'self'; "
    "frame-ancestors 'none'";

/// The headers every answer carries: no foreign scripts, no framing, and no
/// receipt link leaking out through the referrer.
Handler securityHeaders(Handler next) => (Request request) async {
  final result = await next(request);
  if (result is! Response) return result;
  return result.copyWith(
    headers: result.headers.transform((h) {
      h['Content-Security-Policy'] = [_policy];
      h['X-Content-Type-Options'] = ['nosniff'];
      h['Referrer-Policy'] = ['same-origin'];
      h['Strict-Transport-Security'] = ['max-age=31536000'];
      h['Permissions-Policy'] = [
        'geolocation=(self), screen-wake-lock=(self), camera=(), microphone=()',
      ];
    }),
  );
};
