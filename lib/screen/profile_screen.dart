import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../widgets/reclaim_widgets.dart';
import 'profile_detail_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Pengguna';
  String _email = '-';
  String _city = '';
  int _reportCount = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    final reports = prefs.getStringList('user_reports') ?? [];

    setState(() {
      _name = (prefs.getString('user_name') ?? '').trim().isNotEmpty
          ? prefs.getString('user_name')!
          : 'Pengguna';
      _email = (prefs.getString('user_email') ?? '').trim().isNotEmpty
          ? prefs.getString('user_email')!
          : '-';
      _city = prefs.getString('user_city') ?? '';
      _reportCount = reports.length;
    });
  }

  Future<void> _openProfileDetail() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileDetailScreen(),
      ),
    );

    if (!mounted) return;

    await _loadProfile();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('is_logged_in', false);

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Text(
          'Profil',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            children: [
              // PROFILE HERO CARD
              Container(
                width: double.infinity,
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
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _openProfileDetail,
                      child: Stack(
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.person_rounded,
                              size: 46,
                              color: Colors.white,
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 6,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.edit_rounded,
                                size: 15,
                                color: AppColors.primaryDeep,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      _name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _email,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _ProfileBadge(
                          icon: Icons.assignment_outlined,
                          label: '$_reportCount Laporan',
                        ),
                        if (_city.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          _ProfileBadge(
                            icon: Icons.location_on_outlined,
                            label: _city,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // GROUPED MENU CARD
              Container(
                decoration: modernCardDecoration(context, radius: 22),
                child: Column(
                  children: [
                    _profileMenuTile(
                      context: context,
                      icon: Icons.badge_outlined,
                      iconBg: AppColors.primaryBlue,
                      title: 'Detail Profil',
                      subtitle: 'Lihat dan ubah data pribadi',
                      onTap: _openProfileDetail,
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileMenuTile(
                      context: context,
                      icon: Icons.history_rounded,
                      iconBg: AppColors.foundAccent,
                      title: 'Riwayat Laporan',
                      subtitle: 'Kelola semua laporan yang dibuat',
                      onTap: () {
                        Navigator.pushNamed(context, '/report-history')
                            .then((_) {
                          if (mounted) _loadProfile();
                        });
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileMenuTile(
                      context: context,
                      icon: Icons.settings_outlined,
                      iconBg: const Color(0xFF8B5CF6),
                      title: 'Pengaturan',
                      subtitle: 'Tema tampilan, notifikasi, akun',
                      onTap: () {
                        Navigator.pushNamed(context, '/settings');
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileMenuTile(
                      context: context,
                      icon: Icons.help_outline_rounded,
                      iconBg: AppColors.pendingAccent,
                      title: 'Bantuan',
                      subtitle: 'Panduan penggunaan & FAQ',
                      onTap: () {
                        Navigator.pushNamed(context, '/help');
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // LOGOUT CARD
              Container(
                decoration: modernCardDecoration(
                  context,
                  radius: 20,
                  borderColor: AppColors.lostAccent.withValues(alpha: 0.25),
                ),
                child: InkWell(
                  onTap: _showLogoutDialog,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.lostAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: const Icon(
                            Icons.logout_rounded,
                            color: AppColors.lostAccent,
                            size: 21,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'Keluar dari Akun',
                            style: TextStyle(
                              color: AppColors.lostAccent,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.lostAccent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: ReClaimBottomNav(
        currentIndex: 4,
        onReportAdded: _loadProfile,
      ),
    );
  }

  Widget _profileMenuTile({
    required BuildContext context,
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBg.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: iconBg, size: 21),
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
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Keluar',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await _logout();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lostAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ProfileBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
