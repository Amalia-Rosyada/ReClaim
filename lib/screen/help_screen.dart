import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/reclaim_widgets.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const List<Map<String, String>> _faqs = [
    {
      'question': 'Bagaimana cara melaporkan barang hilang?',
      'answer':
          'Buka menu Tambah (+), pilih jenis laporan Hilang, '
          'isi nama barang, lokasi, dan deskripsi. Setelah itu, '
          'tekan tombol Kirim Laporan.',
    },
    {
      'question': 'Bagaimana cara melaporkan barang ditemukan?',
      'answer':
          'Buka menu Tambah (+), pilih jenis laporan Ditemukan, '
          'lengkapi informasi barang dan lokasi penemuan, '
          'kemudian kirim laporan.',
    },
    {
      'question': 'Di mana saya bisa melihat laporan saya?',
      'answer':
          'Buka halaman Profil, lalu pilih Riwayat Laporan '
          'untuk melihat laporan yang pernah kamu buat.',
    },
    {
      'question': 'Apa arti status Menunggu?',
      'answer':
          'Status Menunggu menunjukkan bahwa laporan telah '
          'disimpan dan masih menunggu tindak lanjut.',
    },
    {
      'question': 'Bagaimana cara mengubah informasi akun?',
      'answer':
          'Buka halaman Profil untuk melihat informasi akun '
          'yang sedang digunakan. Fitur pengubahan data akun '
          'bergantung pada fitur yang tersedia di aplikasi.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: const ModernBackButton(),
        title: Text(
          'Bantuan',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          // HERO SUPPORT BANNER
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryBlue.withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.support_agent_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ada yang bisa kami bantu?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Temukan panduan penggunaan ReClaim dan jawaban FAQ di bawah ini.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Panduan Penggunaan',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),

          Container(
            decoration: modernCardDecoration(context, radius: 22),
            child: Column(
              children: [
                _buildGuide(
                  context: context,
                  icon: Icons.search_rounded,
                  accent: AppColors.primaryBlue,
                  title: 'Cari Barang',
                  description:
                      'Gunakan menu Pencarian untuk mencari informasi barang hilang atau ditemukan.',
                ),
                Divider(
                  height: 1,
                  indent: 72,
                  color: colorScheme.outlineVariant,
                ),
                _buildGuide(
                  context: context,
                  icon: Icons.add_circle_outline_rounded,
                  accent: AppColors.foundAccent,
                  title: 'Buat Laporan',
                  description:
                      'Pilih menu Tambah (+), isi informasi barang, lalu kirim laporan.',
                ),
                Divider(
                  height: 1,
                  indent: 72,
                  color: colorScheme.outlineVariant,
                ),
                _buildGuide(
                  context: context,
                  icon: Icons.history_rounded,
                  accent: AppColors.pendingAccent,
                  title: 'Periksa Riwayat',
                  description:
                      'Buka Profil dan pilih Riwayat Laporan untuk memeriksa laporan yang tersimpan.',
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Pertanyaan Umum (FAQ)',
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),

          ..._faqs.map(
            (faq) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: modernCardDecoration(context, radius: 18),
              child: Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  collapsedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  iconColor: AppColors.primaryBlue,
                  collapsedIconColor: colorScheme.onSurfaceVariant,
                  title: Text(
                    faq['question']!,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        faq['answer']!,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 13,
                          height: 1.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 22),

          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'ReClaim v1.0.0',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildGuide({
    required BuildContext context,
    required IconData icon,
    required Color accent,
    required String title,
    required String description,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: accent, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
