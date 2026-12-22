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
import 'dart:async' as _ida;
import 'package:fareseal_client/src/protocol/meter/receipt_check.dart'
    as _iitc5jjn;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// Lets another app, such as a hospital desk or a state's own ambulance app,
/// ask whether a receipt is genuine through the generated client.
/// {@category Endpoint}
class EndpointReceipt extends _isc.EndpointRef {
  EndpointReceipt(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'receipt';

  /// Runs the six checks on the receipt behind [token], the last part of its
  /// link. Returns null if there is no such sealed receipt.
  _ida.Future<_iitc5jjn.ReceiptCheck?> check(String token) =>
      caller.callServerEndpoint<_iitc5jjn.ReceiptCheck?>(
        'receipt',
        'check',
        {'token': token},
      );
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointReceipt receipt = EndpointReceipt(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {'receipt': receipt};

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {};
}
