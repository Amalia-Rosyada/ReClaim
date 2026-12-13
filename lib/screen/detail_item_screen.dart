import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/reclaim_widgets.dart';
import 'chat_screen.dart';

class DetailItemScreen extends StatelessWidget {
  final Map<String, dynamic> item;

  const DetailItemScreen({
    super.key,
    required this.item,
  });

  static const Color primaryBlue = AppColors.primaryBlue;
  static const Color darkBlue = AppColors.darkBlue;
  static const Color textBlue = Color(0xFF7890AA);
  static const Color lightBlue = Color(0xFFF0F6FD);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final name = (item['name'] ?? item['item'] ?? 'Barang').toString();
    final status =
        (item['status'] ?? item['type'] ?? 'Tidak diketahui').toString();
    final location =
        (item['location'] ?? 'Lokasi tidak tersedia').toString();
    final description =
        (item['description'] ?? 'Tidak ada deskripsi barang.').toString();
    final date =
        (item['date'] ?? item['time'] ?? 'Tidak diketahui').toString();

    final imageData = item['imageData']?.toString() ?? '';
    final imagePath = item['image']?.toString() ?? '';
    final isLost = status.toLowerCase() == 'hilang';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: const ModernBackButton(),
        title: Text(
          'Detail Barang',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HERO IMAGE WITH STATUS OVERLAY
            Container(
              decoration: modernCardDecoration(context, radius: 24),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  ReportImage(
                    imageData: imageData,
                    imagePath: imagePath,
                    isLost: isLost,
                    width: double.infinity,
                    height: 250,
                    borderRadius: 0,
                    iconSize: 64,
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: StatusBadge(
                        label: status,
                        fontSize: 12,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // NAMA BARANG
            Text(
              name,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: 25,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 18),

            // INFORMASI BARANG CARD
            Container(
              padding: const EdgeInsets.all(18),
              decoration: modernCardDecoration(context, radius: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informasi Barang',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _infoItem(
                    context: context,
                    icon: Icons.location_on_outlined,
                    accent: AppColors.primaryBlue,
                    title: 'Lokasi',
                    value: location,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Divider(
                      height: 1,
                      color: colorScheme.outlineVariant,
                    ),
                  ),
                  _infoItem(
                    context: context,
                    icon: Icons.calendar_today_outlined,
                    accent: AppColors.foundAccent,
                    title: 'Waktu Laporan',
                    value: _formatDate(date),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // DESKRIPSI CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: modernCardDecoration(context, radius: 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.notes_rounded,
                        size: 19,
                        color: AppColors.primaryBlue,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Deskripsi Barang',
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    description.trim().isEmpty
                        ? 'Tidak ada deskripsi barang.'
                        : description,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            // TOMBOL CHAT
            GradientButton(
              label: 'Chat dengan Pemilik/Penemu Barang',
              icon: Icons.chat_bubble_outline_rounded,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreen(itemName: name),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoItem({
    required BuildContext context,
    required IconData icon,
    required Color accent,
    required String title,
    required String value,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) return value;

    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}'
        ' • ${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}
