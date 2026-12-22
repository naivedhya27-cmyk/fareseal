import 'dart:io';

import 'src/app/accounts.dart';
import 'src/app/app_data.dart';
import 'src/generated/serverpod.dart';
import 'src/web/api_routes.dart';
import 'src/web/page_routes.dart';

/// The sign-in names of the transport office. Their PINs are secrets of the
/// server (`officePin` and `viewerPin`), and without one there is no account.
const officeId = 'RTA';
const viewerId = 'RTADEMO';

void run(List<String> args) async {
  final pod = Serverpod(args);

  // Read now, so a missing or broken file stops the start and not a trip.
  AppData.instance;

  final web = pod.webServer;
  web.addMiddleware(securityHeaders, '/');
  web.addRoute(PageRoute('home.html'), '/');
  web.addRoute(PageRoute('meter.html'), '/meter');
  web.addRoute(PageRoute('receipt.html'), '/r/:token');
  web.addRoute(PageRoute('office.html'), '/office');
  web.addRoute(PageRoute('privacy.html'), '/privacy');
  web.addRoute(PageRoute('sw.js', type: MimeType.javascript), '/sw.js');
  web.addRoute(ApiRoutes(), '/api');
  web.addRoute(
    StaticRoute.directory(
      Directory('web/static'),
      cacheControlFactory: StaticRoute.publicImmutable(
        maxAge: const Duration(days: 365),
      ),
    ),
    PageRoute.staticPath,
  );

  await pod.start();

  final session = await pod.createSession();
  try {
    await Accounts.ensureAuthority(
      session,
      id: officeId,
      pin: pod.getPassword('officePin'),
    );
    await Accounts.ensureAuthority(
      session,
      id: viewerId,
      pin: pod.getPassword('viewerPin'),
      role: Role.viewer,
    );
  } finally {
    await session.close();
  }
}
