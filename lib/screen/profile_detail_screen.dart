import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../widgets/reclaim_widgets.dart';

class ProfileDetailScreen extends StatefulWidget {
  const ProfileDetailScreen({super.key});

  @override
  State<ProfileDetailScreen> createState() => _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends State<ProfileDetailScreen> {
  String _phone = '';
  String _name = '';
  String _gender = '';
  String _birthDate = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _phone = prefs.getString('user_phone') ?? '';
      _name = prefs.getString('user_name') ?? '';
      _gender = prefs.getString('user_gender') ?? '';
      _birthDate = prefs.getString('user_birthdate') ?? '';
      _email = prefs.getString('user_email') ?? '';
    });
  }

  Future<void> _saveProfile(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);

    await _loadProfile();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data profil berhasil diperbarui.'),
      ),
    );
  }

  Future<void> _editText({
    required String title,
    required String key,
    required String currentValue,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final controller = TextEditingController(text: currentValue);

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Ubah $title',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          content: TextField(
            controller: controller,
            keyboardType: keyboardType,
            autofocus: true,
            style: TextStyle(
              color: Theme.of(dialogContext).colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              labelText: title,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                controller.text.trim(),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (value == null || value.isEmpty) return;

    await _saveProfile(key, value);
  }

  Future<void> _editGender() async {
    final selectedGender = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: const Text(
            'Pilih Jenis Kelamin',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          children: [
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Laki-laki'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.male_rounded, color: AppColors.primaryBlue),
                    SizedBox(width: 12),
                    Text('Laki-laki', style: TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(dialogContext, 'Perempuan'),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(Icons.female_rounded, color: Color(0xFFEC4899)),
                    SizedBox(width: 12),
                    Text('Perempuan', style: TextStyle(fontSize: 15)),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );

    if (selectedGender == null) return;

    await _saveProfile('user_gender', selectedGender);
  }

  DateTime _parseInitialBirthDate() {
    final parts = _birthDate.split('/');
    if (parts.length == 3) {
      final day = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      final year = int.tryParse(parts[2]);
      if (day != null && month != null && year != null) {
        final parsed = DateTime(year, month, day);
        if (!parsed.isAfter(DateTime.now()) &&
            !parsed.isBefore(DateTime(1950))) {
          return parsed;
        }
      }
    }
    return DateTime(2005, 1, 1);
  }

  Future<void> _editBirthDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _parseInitialBirthDate(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (selectedDate == null) return;

    final formattedDate =
        '${selectedDate.day.toString().padLeft(2, '0')}/'
        '${selectedDate.month.toString().padLeft(2, '0')}/'
        '${selectedDate.year}';

    await _saveProfile('user_birthdate', formattedDate);
  }

  Future<void> _deleteProfile() async {
    final hasProfileData = _phone.trim().isNotEmpty ||
        _name.trim().isNotEmpty ||
        _gender.trim().isNotEmpty ||
        _birthDate.trim().isNotEmpty ||
        _email.trim().isNotEmpty;

    if (!hasProfileData) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada data profil yang dapat dihapus.'),
        ),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Hapus Profil',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: const Text(
            'Apakah kamu yakin ingin menghapus seluruh data profil yang telah diisi?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.lostAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('user_name');
    await prefs.remove('user_email');
    await prefs.remove('user_phone');
    await prefs.remove('user_gender');
    await prefs.remove('user_birthdate');

    await _loadProfile();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Data profil berhasil dihapus.'),
      ),
    );
  }

  String _displayValue(String value) {
    return value.trim().isEmpty ? 'Data belum diisi' : value;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        leading: const ModernBackButton(),
        centerTitle: true,
        title: Text(
          'Detail Profil',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 19,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            children: [
              // AVATAR HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: modernCardDecoration(context, radius: 22),
                child: Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 34,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _name.trim().isEmpty ? 'Pengguna' : _name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _email.trim().isEmpty
                                ? 'Ketuk baris di bawah untuk melengkapi'
                                : _email,
                            style: TextStyle(
                              fontSize: 13,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // GROUPED PROFILE ITEMS
              Container(
                decoration: modernCardDecoration(context, radius: 22),
                child: Column(
                  children: [
                    _profileItem(
                      context: context,
                      icon: Icons.person_outline_rounded,
                      accent: AppColors.primaryBlue,
                      title: 'Nama lengkap',
                      value: _displayValue(_name),
                      isEmpty: _name.trim().isEmpty,
                      onTap: () {
                        _editText(
                          title: 'Nama lengkap',
                          key: 'user_name',
                          currentValue: _name,
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileItem(
                      context: context,
                      icon: Icons.mail_outline_rounded,
                      accent: const Color(0xFF8B5CF6),
                      title: 'Email',
                      value: _displayValue(_email),
                      isEmpty: _email.trim().isEmpty,
                      onTap: () {
                        _editText(
                          title: 'Email',
                          key: 'user_email',
                          currentValue: _email,
                          keyboardType: TextInputType.emailAddress,
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileItem(
                      context: context,
                      icon: Icons.phone_outlined,
                      accent: AppColors.foundAccent,
                      title: 'Nomor telepon',
                      value: _displayValue(_phone),
                      isEmpty: _phone.trim().isEmpty,
                      onTap: () {
                        _editText(
                          title: 'Nomor telepon',
                          key: 'user_phone',
                          currentValue: _phone,
                          keyboardType: TextInputType.phone,
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileItem(
                      context: context,
                      icon: Icons.wc_outlined,
                      accent: AppColors.pendingAccent,
                      title: 'Jenis kelamin',
                      value: _displayValue(_gender),
                      isEmpty: _gender.trim().isEmpty,
                      onTap: _editGender,
                    ),
                    Divider(
                      height: 1,
                      indent: 72,
                      color: colorScheme.outlineVariant,
                    ),
                    _profileItem(
                      context: context,
                      icon: Icons.calendar_month_outlined,
                      accent: const Color(0xFF0EA5E9),
                      title: 'Tanggal lahir',
                      value: _displayValue(_birthDate),
                      isEmpty: _birthDate.trim().isEmpty,
                      onTap: _editBirthDate,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // DANGER ZONE DELETE PROFILE
              Container(
                decoration: modernCardDecoration(
                  context,
                  radius: 20,
                  borderColor: AppColors.lostAccent.withValues(alpha: 0.25),
                ),
                child: InkWell(
                  onTap: _deleteProfile,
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
                            Icons.delete_outline_rounded,
                            color: AppColors.lostAccent,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Text(
                            'Hapus profil',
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
    );
  }

  Widget _profileItem({
    required BuildContext context,
    required IconData icon,
    required Color accent,
    required String title,
    required String value,
    required bool isEmpty,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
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
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: TextStyle(
                      color: isEmpty
                          ? colorScheme.onSurfaceVariant.withValues(alpha: 0.7)
                          : colorScheme.onSurface,
                      fontSize: 15,
                      fontWeight: isEmpty ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.edit_outlined,
              size: 18,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
