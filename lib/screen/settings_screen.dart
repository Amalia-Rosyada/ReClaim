import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../theme_controller.dart';
import '../widgets/reclaim_widgets.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeController themeController;

  const SettingsScreen({
    super.key,
    required this.themeController,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  String _name = 'Pengguna';
  String _email = '-';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _name = (prefs.getString('user_name') ?? '').trim().isNotEmpty
          ? prefs.getString('user_name')!
          : 'Pengguna';
      _email = (prefs.getString('user_email') ?? '').trim().isNotEmpty
          ? prefs.getString('user_email')!
          : '-';
      _isLoading = false;
    });
  }

  Future<void> _toggleNotifications(bool value) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('notifications_enabled', value);

    if (!mounted) return;

    setState(() {
      _notificationsEnabled = value;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          value
              ? 'Pengaturan notifikasi diaktifkan.'
              : 'Pengaturan notifikasi dinonaktifkan.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showThemeOptions() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final selectedTheme = widget.themeController.themeMode;

            return AlertDialog(
              title: const Text(
                'Penampilan Tema',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _themeOptionTile(
                    context: context,
                    icon: Icons.light_mode_rounded,
                    title: 'Terang',
                    subtitle: 'Tampilan cerah dan bersih.',
                    selected: selectedTheme == ThemeMode.light,
                    onTap: () async {
                      await widget.themeController.setThemeMode(ThemeMode.light);
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                    },
                  ),
                  const SizedBox(height: 10),
                  _themeOptionTile(
                    context: context,
                    icon: Icons.dark_mode_rounded,
                    title: 'Gelap',
                    subtitle: 'Nyaman di mata saat malam hari.',
                    selected: selectedTheme == ThemeMode.dark,
                    onTap: () async {
                      await widget.themeController.setThemeMode(ThemeMode.dark);
                      if (!dialogContext.mounted) return;
                      Navigator.pop(dialogContext);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Tutup'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _themeOptionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryBlue.withValues(alpha: 0.12)
              : colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryBlue : colorScheme.outlineVariant,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryBlue
                    : colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected ? Colors.white : colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected
                  ? AppColors.primaryBlue
                  : colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountInfo() {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Informasi Akun',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _name,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Email',
                      style: TextStyle(
                        color: colorScheme.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _email,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'ReClaim',
      applicationVersion: '1.0.0',
      applicationIcon: Image.asset(
        'assets/logo.png',
        width: 45,
        height: 45,
      ),
      children: const [
        Text(
          'ReClaim merupakan aplikasi untuk membantu pengguna '
          'melaporkan dan mencari barang hilang atau ditemukan.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final currentThemeName =
        widget.themeController.isDarkMode ? 'Gelap' : 'Terang';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        leading: const ModernBackButton(),
        title: Text(
          'Pengaturan',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  _sectionLabel(context, 'Preferensi'),
                  const SizedBox(height: 10),
                  Container(
                    decoration: modernCardDecoration(context, radius: 22),
                    child: Column(
                      children: [
                        _buildSettingTile(
                          icon: Icons.notifications_none_rounded,
                          accent: AppColors.primaryBlue,
                          title: 'Notifikasi',
                          subtitle: _notificationsEnabled
                              ? 'Notifikasi aktif'
                              : 'Notifikasi dimatikan',
                          trailing: Switch(
                            value: _notificationsEnabled,
                            activeThumbColor: Colors.white,
                            activeTrackColor: AppColors.primaryBlue,
                            onChanged: _toggleNotifications,
                          ),
                          onTap: () =>
                              _toggleNotifications(!_notificationsEnabled),
                        ),
                        Divider(
                          height: 1,
                          indent: 72,
                          color: colorScheme.outlineVariant,
                        ),
                        _buildSettingTile(
                          icon: Icons.palette_outlined,
                          accent: const Color(0xFF8B5CF6),
                          title: 'Penampilan Tema',
                          subtitle: 'Tema saat ini: $currentThemeName',
                          onTap: _showThemeOptions,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  _sectionLabel(context, 'Akun'),
                  const SizedBox(height: 10),
                  Container(
                    decoration: modernCardDecoration(context, radius: 22),
                    child: _buildSettingTile(
                      icon: Icons.person_outline_rounded,
                      accent: AppColors.foundAccent,
                      title: 'Informasi Akun',
                      subtitle: 'Lihat nama dan email akun',
                      onTap: _showAccountInfo,
                    ),
                  ),

                  const SizedBox(height: 24),

                  _sectionLabel(context, 'Tentang'),
                  const SizedBox(height: 10),
                  Container(
                    decoration: modernCardDecoration(context, radius: 22),
                    child: _buildSettingTile(
                      icon: Icons.info_outline_rounded,
                      accent: const Color(0xFF0EA5E9),
                      title: 'Tentang ReClaim',
                      subtitle: 'Informasi aplikasi dan versinya',
                      onTap: _showAbout,
                    ),
                  ),

                  const SizedBox(height: 32),

                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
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
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 15.5,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color accent,
    required String title,
    required String subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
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
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 3),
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
            if (trailing != null)
              trailing
            else
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
