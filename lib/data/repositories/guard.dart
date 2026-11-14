import '../../config/strings.dart';
import '../../utils/result.dart';
import '../services/api_client.dart';

/// Виконує запит і перетворює винятки на [Err] з текстом для користувача.
///
/// [onApiError] — повідомлення для відповіді сервера з помилкою
/// (тексти сервера англійські, тому користувачу їх не показуємо).
Future<Result<T>> guard<T>(
  Future<T> Function() request, {
  String onApiError = S.requestFailed,
}) async {
  try {
    return Ok(await request());
  } on ApiException {
    return Err(onApiError);
  } on Exception {
    return const Err(S.noConnection);
  }
}
