import 'package:dio/dio.dart';
import '../models/announcement.dart';

class AnnouncementRemoteDataSource {
  final Dio _dio;

  AnnouncementRemoteDataSource({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://jsonplaceholder.typicode.com',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                headers: {'Accept': 'application/json'},
              ),
            ) {
    // Logging interceptor untuk memantau request di terminal
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );
  }

  // Daftar judul & isi pengumuman kampus (bahasa Indonesia)
  // Dipetakan 1:1 dengan urutan data dari API, supaya HTTP request tetap asli
  // tapi konten yang ditampilkan relevan dengan konteks akademik.
  static const List<Map<String, String>> _kampusContent = [
    {
    'title': 'Perpanjangan Jam Operasional Perpustakaan Pusat',
    'content':
        'Perpustakaan Poliwangi memperpanjang jam layanan menjadi pukul 07.00-20.00 WIB setiap hari kerja mulai September 2026, guna mendukung mahasiswa yang mengerjakan tugas akhir dan persiapan UTS.',
  },
  {
    'title': 'Pembukaan Laboratorium Komputasi Awan (Cloud Computing)',
    'content':
        'Jurusan TRPL meresmikan laboratorium baru untuk praktikum cloud computing dan DevOps, dilengkapi server lokal dan akses ke platform cloud mitra industri. Jadwal penggunaan dapat dilihat di SIAKAD.',
  },
  {
    'title': 'Rekrutmen Anggota Baru Himpunan Mahasiswa TRPL',
    'content':
        'HIMA TRPL membuka pendaftaran anggota baru periode 2026/2027 untuk divisi Riset Teknologi, Media Kreatif, dan Hubungan Masyarakat. Formulir pendaftaran dibuka hingga 22 September 2026.',
  },
  {
    'title': 'Turnamen Futsal Antar Kelas TRPL',
    'content':
        'Dalam rangka mempererat solidaritas mahasiswa, akan digelar turnamen futsal antar kelas pada 26-27 September 2026 di lapangan olahraga kampus. Pendaftaran tim melalui perwakilan kelas masing-masing.',
  },
  {
    'title': 'Pelatihan Sertifikasi BNSP untuk Mahasiswa Semester Akhir',
    'content':
        'Jurusan bekerja sama dengan LSP menyelenggarakan pelatihan dan uji sertifikasi kompetensi bidang rekayasa perangkat lunak bagi mahasiswa semester 7. Pendaftaran dibuka hingga 24 September 2026.',
  },
  {
    'title': 'Kunjungan Industri ke Perusahaan Teknologi di Surabaya',
    'content':
        'Mahasiswa semester 5 dan 6 akan mengikuti kunjungan industri ke beberapa perusahaan teknologi di Surabaya pada 29 September 2026 sebagai bagian dari mata kuliah Kewirausahaan Digital.',
  },
  {
    'title': 'Pembaruan Sistem Presensi Berbasis QR Code',
    'content':
        'Mulai semester ini, presensi perkuliahan menggunakan QR Code yang di-scan melalui aplikasi SIAKAD Mobile. Mahasiswa diimbau memastikan aplikasi sudah diperbarui ke versi terbaru.',
  },
  {
    'title': 'Bazar UMKM dan Karya Mahasiswa TRPL',
    'content':
        'HIMA TRPL menggelar bazar yang menampilkan produk digital dan merchandise karya mahasiswa pada 21 September 2026 di area gedung jurusan, terbuka untuk seluruh civitas akademika.',
  },
  {
    'title': 'Sesi Konsultasi Karier dan CV Review',
    'content':
        'Bagian Kemahasiswaan bekerja sama dengan alumni menyelenggarakan sesi konsultasi karier dan review CV secara gratis pada 23 September 2026 bagi mahasiswa semester akhir yang akan magang atau lulus.',
  },
];

  // Mengambil daftar pengumuman dari server
  Future<List<Announcement>> fetchAnnouncements() async {
    final response = await _dio.get('/posts');

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data as List<dynamic>;
      final categories = ['Akademik', 'Beasiswa', 'Kegiatan', 'Prestasi'];

      return data.take(10).toList().asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value as Map<String, dynamic>;

        // Ambil konten kampus sesuai urutan; fallback ke data API asli
        // kalau index melebihi daftar konten yang disiapkan.
        final kampusItem = index < _kampusContent.length
            ? _kampusContent[index]
            : null;

        return Announcement(
          id: item['id'] as int? ?? (index + 1),
          title: kampusItem?['title'] ??
              (item['title'] as String? ?? 'Pengumuman Kampus'),
          content: kampusItem?['content'] ??
              (item['body'] as String? ?? 'Konten pengumuman akademik.'),
          author: 'Bagian Akademik Poliwangi',
          category: categories[index % categories.length],
          date: '2026-09-${(index % 28 + 1).toString().padLeft(2, '0')}',
          readCount: (index + 1) * 37,
        );
      }).toList();
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        message: 'Gagal mengambil data dari server',
      );
    }
  }

  // Mengirim pengumuman baru (HTTP POST)
  Future<Announcement> createAnnouncement(Announcement announcement) async {
    try {
      final response = await _dio.post('/posts', data: announcement.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        return announcement;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Gagal membuat pengumuman baru',
        );
      }
    } catch (e) {
      rethrow;
    }
  }
}