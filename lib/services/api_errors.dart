import 'package:dio/dio.dart';
import 'api_service.dart';

String friendlyError(Object e) {
  if (e is ApiException) return e.message;
  if (e is DioException) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Nema odgovora od servera.';
      case DioExceptionType.connectionError:
        return 'Nema veze sa serverom.';
      default:
        break;
    }
    final status = e.response?.statusCode;
    if (status == 401) return 'Sesija istekla. Prijavi se ponovo.';
    if (status == 403) return 'Nedozvoljen pristup.';
    if (status == 409) return 'Email već postoji.';
    if (status == 423) return 'Nalog zaključan. Pokušaj ponovo za 15 minuta.';
    if (status != null && status >= 500) return 'Greška servera. Pokušaj ponovo.';
  }
  return 'Neočekivana greška. Pokušaj ponovo.';
}
