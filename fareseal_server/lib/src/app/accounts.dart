import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../rules/seal.dart';
import 'api_error.dart';
import 'app_data.dart';

final _random = Random.secure();

List<int> _bytes(int n) => [for (var i = 0; i < n; i++) _random.nextInt(256)];

/// A random name that cannot be guessed: 128 bits, safe in a link.
String randomToken([int bytes = 16]) =>
    base64Url.encode(_bytes(bytes)).replaceAll('=', '');

abstract final class Role {
  static const crew = 'crew';
  static const authority = 'authority';

  /// The office page with number plates half hidden, for people trying it.
  static const viewer = 'viewer';
}

/// PINs are short, so they are stored with Argon2id and guarded by a lock
/// after five wrong tries.
abstract final class Pins {
  /// In KiB, as OWASP advises for Argon2id with two passes.
  static int memory = 19456;

  /// Runs beside the server's own thread, which goes on answering phones.
  static Future<List<int>> _derive(String pin, List<int> salt) {
    final kib = memory;
    return Isolate.run(() async {
      final argon = Argon2id(
        parallelism: 1,
        memory: kib,
        iterations: 2,
        hashLength: 32,
      );
      final key = await argon.deriveKeyFromPassword(password: pin, nonce: salt);
      return key.extractBytes();
    });
  }

  static Future<String> hash(String pin) async {
    final salt = _bytes(16);
    return '${base64.encode(salt)}.${base64.encode(await _derive(pin, salt))}';
  }

  static Future<bool> matches(String pin, String stored) async {
    final parts = stored.split('.');
    final want = base64.decode(parts[1]);
    final got = await _derive(pin, base64.decode(parts[0]));
    var difference = want.length ^ got.length;
    for (var i = 0; i < want.length && i < got.length; i++) {
      difference |= want[i] ^ got[i];
    }
    return difference == 0;
  }

  static bool tooSimple(String pin) =>
      !RegExp(r'^\d{6}$').hasMatch(pin) ||
      RegExp(r'^(\d)\1{5}$').hasMatch(pin) ||
      '01234567890'.contains(pin) ||
      '09876543210'.contains(pin);
}

/// Registering, signing in and out.
abstract final class Accounts {
  static const cookieName = 'fs_session';
  static const stay = Duration(days: 30);
  static const maxWrongPins = 5;
  static const lockFor = Duration(minutes: 15);

  static final _plate = RegExp(r'^[A-Z]{2}\d{1,2}[A-Z]{0,3}\d{1,4}$');
  static final _upi = RegExp(
    r'^[A-Za-z0-9._-]{2,64}@[A-Za-z][A-Za-z0-9]{1,30}$',
  );

  static String tidyPlate(String raw) =>
      raw.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  static Future<Vehicle> register(
    Session session, {
    required String regNo,
    required String cardId,
    required String operatorName,
    required String upiId,
    required String pin,
  }) async {
    final plate = tidyPlate(regNo);
    final name = operatorName.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (!_plate.hasMatch(plate)) {
      throw const ApiError(400, 'bad_plate', 'That is not a number plate.');
    }
    if (!AppData.instance.cards.containsKey(cardId)) {
      throw const ApiError(400, 'bad_card', 'Pick the class of the vehicle.');
    }
    if (name.length < 2 || name.length > 60) {
      throw const ApiError(400, 'bad_name', 'Give the operator\'s name.');
    }
    if (!_upi.hasMatch(upiId.trim())) {
      throw const ApiError(400, 'bad_upi', 'That is not a UPI ID.');
    }
    if (Pins.tooSimple(pin)) {
      throw const ApiError(400, 'weak_pin', 'Choose a harder 6-digit PIN.');
    }
    final row = Vehicle(
      regNo: plate,
      role: Role.crew,
      cardId: cardId,
      operatorName: name,
      upiId: upiId.trim(),
      pinHash: await Pins.hash(pin),
    );
    final added = await Vehicle.db.insert(session, [
      row,
    ], ignoreConflicts: true);
    if (added.isEmpty) {
      throw const ApiError(409, 'plate_taken', 'That vehicle is registered.');
    }
    return added.single;
  }

  static Future<Vehicle> signIn(
    Session session, {
    required String regNo,
    required String pin,
  }) async {
    const wrong = ApiError(401, 'wrong_pin', 'Wrong number or PIN.');
    final vehicle = await Vehicle.db.findFirstRow(
      session,
      where: (t) => t.regNo.equals(tidyPlate(regNo)),
    );
    if (vehicle == null) {
      await Pins.hash(pin); // The same work, so timing tells nothing.
      throw wrong;
    }
    final now = DateTime.now().toUtc();
    if (vehicle.lockedUntil?.isAfter(now) ?? false) {
      throw const ApiError(
        429,
        'locked',
        'Too many wrong PINs. Try again in 15 minutes.',
      );
    }
    if (await Pins.matches(pin, vehicle.pinHash)) {
      if (vehicle.wrongPins > 0 || vehicle.lockedUntil != null) {
        vehicle
          ..wrongPins = 0
          ..lockedUntil = null;
        await Vehicle.db.updateRow(session, vehicle);
      }
      return vehicle;
    }
    // Many people share the viewer's PIN, and that account can change nothing.
    // A lock there would only let one of them shut out the others.
    if (vehicle.role == Role.viewer) throw wrong;
    vehicle.wrongPins++;
    if (vehicle.wrongPins >= maxWrongPins) {
      vehicle
        ..wrongPins = 0
        ..lockedUntil = now.add(lockFor);
    }
    await Vehicle.db.updateRow(session, vehicle);
    throw wrong;
  }

  /// Opens a session and returns the token for the cookie.
  static Future<String> openSession(Session session, Vehicle vehicle) async {
    final now = DateTime.now().toUtc();
    await SignIn.db.deleteWhere(session, where: (t) => t.expiresAt < now);
    final token = randomToken(32);
    await SignIn.db.insertRow(
      session,
      SignIn(
        vehicleId: vehicle.id!,
        tokenHash: sha256Hex(token),
        expiresAt: now.add(stay),
      ),
    );
    return token;
  }

  static Future<Vehicle?> bySession(Session session, String? token) async {
    if (token == null || token.isEmpty) return null;
    final row = await SignIn.db.findFirstRow(
      session,
      where: (t) => t.tokenHash.equals(sha256Hex(token)),
    );
    if (row == null || row.expiresAt.isBefore(DateTime.now().toUtc())) {
      return null;
    }
    return Vehicle.db.findById(session, row.vehicleId);
  }

  static Future<void> closeSession(Session session, String? token) async {
    if (token == null) return;
    await SignIn.db.deleteWhere(
      session,
      where: (t) => t.tokenHash.equals(sha256Hex(token)),
    );
  }

  /// Everything kept about a vehicle, its trips included, goes with it.
  static Future<void> erase(Session session, Vehicle vehicle) =>
      Vehicle.db.deleteWhere(session, where: (t) => t.id.equals(vehicle.id));

  /// The transport office's account. Its PIN comes from the server's
  /// secrets, so there is none in the code.
  static Future<void> ensureAuthority(
    Session session, {
    required String id,
    required String? pin,
    String role = Role.authority,
  }) async {
    if (pin == null || pin.isEmpty) return;
    final now = await Vehicle.db.findFirstRow(
      session,
      where: (t) => t.regNo.equals(id),
    );
    if (now == null) {
      await Vehicle.db.insert(session, [
        Vehicle(
          regNo: id,
          role: role,
          cardId: '',
          operatorName: 'Transport office',
          upiId: '',
          pinHash: await Pins.hash(pin),
        ),
      ], ignoreConflicts: true);
    } else if (!await Pins.matches(pin, now.pinHash)) {
      now.pinHash = await Pins.hash(pin);
      await Vehicle.db.updateRow(session, now);
    }
  }
}
