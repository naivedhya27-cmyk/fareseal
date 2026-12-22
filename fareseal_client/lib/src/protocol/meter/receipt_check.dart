/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

/// What another app gets when it asks whether a receipt is genuine.
abstract class ReceiptCheck
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ReceiptCheck._({
    required this.receiptNo,
    required this.vehicle,
    required this.fromName,
    required this.toName,
    required this.total,
    required this.sealedAt,
    required this.replay,
    required this.signature,
    required this.card,
    required this.cap,
    required this.fare,
    required this.payment,
    required this.log,
    required this.intact,
  });

  factory ReceiptCheck({
    required String receiptNo,
    required String vehicle,
    required String fromName,
    required String toName,
    required double total,
    required DateTime sealedAt,
    required bool replay,
    required bool signature,
    required bool card,
    required bool cap,
    required bool fare,
    required bool payment,
    required bool log,
    required bool intact,
  }) = _ReceiptCheckImpl;

  factory ReceiptCheck.fromJson(Map<String, dynamic> jsonSerialization) {
    return ReceiptCheck(
      receiptNo: jsonSerialization['receiptNo'] as String,
      vehicle: jsonSerialization['vehicle'] as String,
      fromName: jsonSerialization['fromName'] as String,
      toName: jsonSerialization['toName'] as String,
      total: (jsonSerialization['total'] as num).toDouble(),
      sealedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['sealedAt'],
      ),
      replay: _isc.BoolJsonExtension.fromJson(jsonSerialization['replay']),
      signature: _isc.BoolJsonExtension.fromJson(
        jsonSerialization['signature'],
      ),
      card: _isc.BoolJsonExtension.fromJson(jsonSerialization['card']),
      cap: _isc.BoolJsonExtension.fromJson(jsonSerialization['cap']),
      fare: _isc.BoolJsonExtension.fromJson(jsonSerialization['fare']),
      payment: _isc.BoolJsonExtension.fromJson(jsonSerialization['payment']),
      log: _isc.BoolJsonExtension.fromJson(jsonSerialization['log']),
      intact: _isc.BoolJsonExtension.fromJson(jsonSerialization['intact']),
    );
  }

  String receiptNo;

  String vehicle;

  String fromName;

  String toName;

  double total;

  DateTime sealedAt;

  bool replay;

  bool signature;

  bool card;

  bool cap;

  bool fare;

  bool payment;

  bool log;

  bool intact;

  /// Returns a shallow copy of this [ReceiptCheck]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ReceiptCheck copyWith({
    String? receiptNo,
    String? vehicle,
    String? fromName,
    String? toName,
    double? total,
    DateTime? sealedAt,
    bool? replay,
    bool? signature,
    bool? card,
    bool? cap,
    bool? fare,
    bool? payment,
    bool? log,
    bool? intact,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ReceiptCheck',
      'receiptNo': receiptNo,
      'vehicle': vehicle,
      'fromName': fromName,
      'toName': toName,
      'total': total,
      'sealedAt': sealedAt.toJson(),
      'replay': replay,
      'signature': signature,
      'card': card,
      'cap': cap,
      'fare': fare,
      'payment': payment,
      'log': log,
      'intact': intact,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ReceiptCheck',
      'receiptNo': receiptNo,
      'vehicle': vehicle,
      'fromName': fromName,
      'toName': toName,
      'total': total,
      'sealedAt': sealedAt.toJson(),
      'replay': replay,
      'signature': signature,
      'card': card,
      'cap': cap,
      'fare': fare,
      'payment': payment,
      'log': log,
      'intact': intact,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ReceiptCheckImpl extends ReceiptCheck {
  _ReceiptCheckImpl({
    required String receiptNo,
    required String vehicle,
    required String fromName,
    required String toName,
    required double total,
    required DateTime sealedAt,
    required bool replay,
    required bool signature,
    required bool card,
    required bool cap,
    required bool fare,
    required bool payment,
    required bool log,
    required bool intact,
  }) : super._(
         receiptNo: receiptNo,
         vehicle: vehicle,
         fromName: fromName,
         toName: toName,
         total: total,
         sealedAt: sealedAt,
         replay: replay,
         signature: signature,
         card: card,
         cap: cap,
         fare: fare,
         payment: payment,
         log: log,
         intact: intact,
       );

  /// Returns a shallow copy of this [ReceiptCheck]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ReceiptCheck copyWith({
    String? receiptNo,
    String? vehicle,
    String? fromName,
    String? toName,
    double? total,
    DateTime? sealedAt,
    bool? replay,
    bool? signature,
    bool? card,
    bool? cap,
    bool? fare,
    bool? payment,
    bool? log,
    bool? intact,
  }) {
    return ReceiptCheck(
      receiptNo: receiptNo ?? this.receiptNo,
      vehicle: vehicle ?? this.vehicle,
      fromName: fromName ?? this.fromName,
      toName: toName ?? this.toName,
      total: total ?? this.total,
      sealedAt: sealedAt ?? this.sealedAt,
      replay: replay ?? this.replay,
      signature: signature ?? this.signature,
      card: card ?? this.card,
      cap: cap ?? this.cap,
      fare: fare ?? this.fare,
      payment: payment ?? this.payment,
      log: log ?? this.log,
      intact: intact ?? this.intact,
    );
  }
}
