/// A refusal the phone can show. [code] is worded in the reader's language on
/// the phone, [message] is for people reading the API.
class ApiError implements Exception {
  const ApiError(this.status, this.code, this.message);

  final int status;
  final String code;
  final String message;

  @override
  String toString() => '$status $code: $message';
}

ApiError badInput(String message) => ApiError(400, 'bad_input', message);
const signInFirst = ApiError(401, 'sign_in', 'Sign in first.');
const notYours = ApiError(403, 'not_allowed', 'Not allowed for this account.');
const notFound = ApiError(404, 'not_found', 'Not found.');
