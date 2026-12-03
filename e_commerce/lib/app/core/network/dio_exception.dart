import 'package:dio/dio.dart';

class NetworkFailure implements Exception {
  final int code;
  final String message;

  const NetworkFailure({required this.code, required this.message});

  @override
  String toString() => 'NetworkFailure($code): $message';
}

class ErrorHandler implements Exception {
  late final NetworkFailure failure;

  ErrorHandler.handle(Object error) {
    if (error is NetworkFailure) {
      failure = error;
    } else if (error is DioException) {
      failure = _handleDioError(error);
    } else {
      failure = const NetworkFailure(
        code: -9,
        message: 'Terjadi kesalahan tidak terduga. Silakan coba lagi.',
      );
    }
  }
}

NetworkFailure _handleDioError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return const NetworkFailure(
        code: -1,
        message: 'Waktu koneksi habis (Timeout). Periksa koneksi internet Anda.',
      );
    case DioExceptionType.connectionError:
      return const NetworkFailure(
        code: -6,
        message: 'Gagal terhubung ke server. Pastikan perangkat terhubung ke internet.',
      );
    case DioExceptionType.cancel:
      return const NetworkFailure(
        code: -2,
        message: 'Permintaan ke server dibatalkan.',
      );
    case DioExceptionType.badResponse:
      return _handleBadResponse(error);
    default:
      return NetworkFailure(
        code: -8,
        message: 'Gangguan koneksi: ${error.message ?? 'Terjadi kesalahan tidak diketahui'}',
      );
  }
}

NetworkFailure _handleBadResponse(DioException error) {
  final statusCode = error.response?.statusCode ?? -3;
  return NetworkFailure(code: statusCode, message: _getFallbackMessage(statusCode));
}

String _getFallbackMessage(int statusCode) {
  switch (statusCode) {
    case 400:
      return 'Permintaan tidak valid (400).';
    case 401:
      return 'Sesi tidak sah, silakan masuk kembali (401).';
    case 403:
      return 'Akses ke data ini ditolak (403).';
    case 404:
      return 'Data yang dicari tidak ditemukan (404).';
    case 429:
      return 'Terlalu banyak permintaan. Coba lagi beberapa saat lagi (429).';
    case 500:
      return 'Server sedang bermasalah (500). Coba lagi nanti.';
    case 503:
      return 'Layanan sedang tidak tersedia (503).';
    default:
      return 'Terjadi kesalahan pada server (kode $statusCode).';
  }
}
