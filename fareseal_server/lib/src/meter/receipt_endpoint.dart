import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../app/api_error.dart';
import '../app/meter_service.dart';
import '../generated/protocol.dart';

/// Lets another app, such as a hospital desk or a state's own ambulance app,
/// ask whether a receipt is genuine through the generated client.
class ReceiptEndpoint extends Endpoint {
  /// Runs the six checks on the receipt behind [token], the last part of its
  /// link. Returns null if there is no such sealed receipt.
  Future<ReceiptCheck?> check(Session session, String token) async {
    final Trip trip;
    try {
      trip = await MeterService.sealedTrip(session, token);
    } on ApiError {
      return null;
    }
    final v = await MeterService.verdict(session, trip);
    final body = jsonDecode(trip.receiptText!) as Map<String, dynamic>;
    return ReceiptCheck(
      receiptNo: trip.receiptNo,
      vehicle: body['vehicle'] as String,
      fromName: trip.fromName,
      toName: trip.toName,
      total: trip.total!,
      sealedAt: trip.sealedAt!,
      replay: trip.replay,
      signature: v.signature,
      card: v.card,
      cap: v.cap,
      fare: v.fare,
      payment: v.payment,
      log: v.log,
      intact: v.intact,
    );
  }
}
