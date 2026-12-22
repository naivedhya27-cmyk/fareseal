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
import 'package:serverpod/serverpod.dart' as _is;
import '../meter/receipt_endpoint.dart' as _i867kvtr;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'receipt': _i867kvtr.ReceiptEndpoint()
        ..initialize(
          server,
          'receipt',
          null,
        ),
    };
    connectors['receipt'] = _is.EndpointConnector(
      name: 'receipt',
      endpoint: endpoints['receipt']!,
      methodConnectors: {
        'check': _is.MethodConnector(
          name: 'check',
          params: {
            'token': _is.ParameterDescription(
              name: 'token',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['receipt'] as _i867kvtr.ReceiptEndpoint).check(
                    session,
                    params['token'],
                  ),
        ),
      },
    );
  }
}
