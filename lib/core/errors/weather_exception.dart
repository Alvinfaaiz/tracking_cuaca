enum WeatherErrorType {
  network,
  timeout,
  cityNotFound,
  rateLimited,
  unauthorized,
  locationDenied,
  locationDisabled,
  server,
  unknown,
}

class WeatherException implements Exception {
  final WeatherErrorType type;
  final String title;
  final String message;
  final String? technicalDetail;

  const WeatherException({
    required this.type,
    required this.title,
    required this.message,
    this.technicalDetail,
  });

  factory WeatherException.network([String? detail]) => WeatherException(
        type: WeatherErrorType.network,
        title: 'Koneksi Terputus',
        message:
            'Tidak dapat terhubung ke server cuaca. Periksa koneksi internet Anda lalu coba lagi.',
        technicalDetail: detail,
      );

  factory WeatherException.timeout([String? detail]) => WeatherException(
        type: WeatherErrorType.timeout,
        title: 'Waktu Permintaan Habis',
        message:
            'Server cuaca terlalu lama merespons. Silakan coba beberapa saat lagi.',
        technicalDetail: detail,
      );

  factory WeatherException.cityNotFound(String city) => WeatherException(
        type: WeatherErrorType.cityNotFound,
        title: 'Kota Tidak Ditemukan',
        message:
            'Kami tidak menemukan data cuaca untuk "$city". Periksa ejaan nama kota atau pilih dari saran pencarian.',
      );

  factory WeatherException.rateLimited() => const WeatherException(
        type: WeatherErrorType.rateLimited,
        title: 'Batas Permintaan API Tercapai',
        message:
            'Terlalu banyak permintaan dalam waktu singkat. Tunggu sebentar lalu coba lagi.',
      );

  factory WeatherException.unauthorized() => const WeatherException(
        type: WeatherErrorType.unauthorized,
        title: 'API Key Belum Dikonfigurasi',
        message:
            'API key OpenWeatherMap tidak valid atau belum diisi. Atur OPENWEATHER_API_KEY di file .env lalu muat ulang aplikasi.',
      );

  factory WeatherException.locationDenied({bool permanently = false}) =>
      WeatherException(
        type: WeatherErrorType.locationDenied,
        title: 'Izin Lokasi Ditolak',
        message: permanently
            ? 'Akses lokasi ditolak secara permanen. Aktifkan izin lokasi di pengaturan perangkat, atau cari kota secara manual.'
            : 'Izin lokasi diperlukan untuk mendeteksi cuaca di sekitar Anda. Anda tetap bisa mencari kota secara manual.',
      );

  factory WeatherException.locationDisabled() => const WeatherException(
        type: WeatherErrorType.locationDisabled,
        title: 'Layanan Lokasi Nonaktif',
        message:
            'Aktifkan GPS/layanan lokasi pada perangkat Anda, atau ketik nama kota di kolom pencarian.',
      );

  factory WeatherException.server([int? statusCode]) => WeatherException(
        type: WeatherErrorType.server,
        title: 'Gangguan Server Cuaca',
        message:
            'Layanan cuaca sedang mengalami gangguan sementara. Silakan coba lagi nanti.',
        technicalDetail: statusCode != null ? 'HTTP $statusCode' : null,
      );

  factory WeatherException.unknown([String? detail]) => WeatherException(
        type: WeatherErrorType.unknown,
        title: 'Terjadi Kesalahan',
        message:
            'Gagal memuat informasi cuaca. Silakan coba lagi beberapa saat.',
        technicalDetail: detail,
      );

  @override
  String toString() => 'WeatherException($type): $title - $message';
}

