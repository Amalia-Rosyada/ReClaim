import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../widgets/reclaim_widgets.dart';
import 'detail_item_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Semua';
  List<Map<String, dynamic>> _userReports = [];

  // DATA BARANG CONTOH
  final List<Map<String, dynamic>> _sampleItems = [
    {
      'name': 'Tas Hitam',
      'location': 'Gedung FKIP',
      'time': '2 jam yang lalu',
      'status': 'Hilang',
      'image': 'assets/tas hitam.png',
    },
    {
      'name': 'Kunci Motor',
      'location': 'Area Kampus',
      'time': '5 jam yang lalu',
      'status': 'Ditemukan',
      'image': 'assets/kunci motor.png',
    },
    {
      'name': 'Dompet Cokelat',
      'location': 'Perpustakaan',
      'time': 'Kemarin',
      'status': 'Hilang',
      'image': 'assets/dompet coklat.png',
    },
    {
      'name': 'Botol Minum',
      'location': 'Laboratorium PTI',
      'time': 'Kemarin',
      'status': 'Ditemukan',
      'image': 'assets/botol minum.png',
    },
    {
      'name': 'Flashdisk',
      'location': 'Gedung G',
      'time': '2 hari yang lalu',
      'status': 'Hilang',
      'image': 'assets/flashdisk.png',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadUserReports();

    _searchController.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _loadUserReports() async {
    final prefs = await SharedPreferences.getInstance();
    final savedReports = prefs.getStringList('user_reports') ?? [];
    final reports = <Map<String, dynamic>>[];

    for (final raw in savedReports) {
      try {
        final decoded = jsonDecode(raw);

        if (decoded is Map) {
          final report = Map<String, dynamic>.from(decoded);
          final date = DateTime.tryParse(
            report['date']?.toString() ?? '',
          );

          reports.add({
            ...report,
            'name': report['item']?.toString() ?? 'Barang',
            'status': report['type']?.toString() ?? 'Hilang',
            'time': date == null
                ? 'Waktu tidak diketahui'
                : _formatRelativeTime(date),
            'image': '',
          });
        }
      } catch (_) {
        // Lewati laporan yang tidak valid.
      }
    }

    if (!mounted) return;

    setState(() {
      _userReports = reports.reversed.toList();
    });
  }

  String _formatRelativeTime(DateTime date) {
    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inMinutes < 1) {
      return 'Baru saja';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit yang lalu';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} jam yang lalu';
    }
    if (difference.inDays == 1) return 'Kemarin';
    if (difference.inDays < 7) {
      return '${difference.inDays} hari yang lalu';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  List<Map<String, dynamic>> get _items => [
        ..._userReports,
        ..._sampleItems,
      ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredItems {
    final keyword = _searchController.text.trim().toLowerCase();

    return _items.where((item) {
      final name = (item['name'] ?? '').toString().toLowerCase();
      final location = (item['location'] ?? '').toString().toLowerCase();
      final status = item['status'] ?? '';

      final matchesSearch = keyword.isEmpty ||
          name.contains(keyword) ||
          location.contains(keyword);

      final matchesFilter =
          _selectedFilter == 'Semua' || status == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int _countForFilter(String filter) {
    if (filter == 'Semua') return _items.length;
    return _items.where((e) => e['status'] == filter).length;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final results = _filteredItems;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        title: Text(
          'Pencarian',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SEARCH BAR
                    Container(
                      decoration: modernCardDecoration(context, radius: 16),
                      child: TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari nama barang atau lokasi...',
                          hintStyle: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryBlue,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: _searchController.clear,
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: colorScheme.onSurfaceVariant,
                                    size: 20,
                                  ),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // FILTER CHIPS
                    SizedBox(
                      height: 42,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          _filterButton('Semua'),
                          const SizedBox(width: 10),
                          _filterButton('Hilang'),
                          const SizedBox(width: 10),
                          _filterButton('Ditemukan'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // HEADER HASIL
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Hasil Pencarian',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${results.length} barang',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    if (results.isEmpty)
                      _emptyResult(context)
                    else
                      ...results.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _itemCard(item),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ReClaimBottomNav(
        currentIndex: 1,
        onReportAdded: _loadUserReports,
      ),
    );
  }

  Widget _filterButton(String title) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = _selectedFilter == title;
    final count = _countForFilter(title);

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = title;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : colorScheme.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : colorScheme.outlineVariant,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : colorScheme.onSurface,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.22)
                    : colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(Map<String, dynamic> item) {
    final colorScheme = Theme.of(context).colorScheme;
    final status = (item['status'] ?? 'Hilang').toString();
    final isLost = status.toLowerCase() == 'hilang';
    final imagePath = item['image']?.toString() ?? '';
    final imageData = item['imageData']?.toString() ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showItemDetail(item),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: modernCardDecoration(context, radius: 20),
          child: Row(
            children: [
              ReportImage(
                imageData: imageData,
                imagePath: imagePath,
                isLost: isLost,
                width: 80,
                height: 80,
                borderRadius: 15,
                iconSize: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item['name'] ?? 'Barang',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(label: status),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            item['location'] ?? 'Lokasi tidak tersedia',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 13.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item['time'] ?? '',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyResult(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),
      decoration: modernCardDecoration(context, radius: 22),
      child: Column(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: AppColors.primaryBlue.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              size: 36,
              color: AppColors.primaryBlue,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Barang tidak ditemukan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Coba gunakan kata kunci lain atau ubah filter pencarian.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _showItemDetail(Map<String, dynamic> item) {
    final colorScheme = Theme.of(context).colorScheme;
    final imagePath = item['image']?.toString() ?? '';
    final imageData = item['imageData']?.toString() ?? '';
    final status = (item['status'] ?? 'Tidak diketahui').toString();
    final isLost = status.toLowerCase() == 'hilang';

    showModalBottomSheet(
      context: context,
      backgroundColor: colorScheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 30),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                ReportImage(
                  imageData: imageData,
                  imagePath: imagePath,
                  isLost: isLost,
                  width: 156,
                  height: 156,
                  borderRadius: 22,
                  iconSize: 48,
                ),
                const SizedBox(height: 16),
                StatusBadge(
                  label: status,
                  fontSize: 12.5,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  item['name'] ?? 'Barang',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primaryBlue,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              item['location'] ?? 'Lokasi tidak tersedia',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            color: colorScheme.onSurfaceVariant,
                            size: 15,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item['time'] ?? '',
                            style: TextStyle(
                              color: colorScheme.onSurfaceVariant,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                GradientButton(
                  label: 'Lihat Detail',
                  icon: Icons.open_in_new_rounded,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailItemScreen(item: item),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
