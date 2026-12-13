import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';
import '../widgets/reclaim_widgets.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  List<Map<String, dynamic>> _provinces = [];
  List<Map<String, dynamic>> _cities = [];

  String? _provinceId;
  String? _provinceName;
  String? _cityName;

  double? _latitude;
  double? _longitude;

  bool _loadingProvinces = true;
  bool _loadingCities = false;
  bool _gettingLocation = false;
  bool _saving = false;

  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProvinces();
  }

  Future<void> _loadProvinces() async {
    setState(() {
      _loadingProvinces = true;
      _error = null;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://www.emsifa.com/api-wilayah-indonesia/api/provinces.json',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil data provinsi.');
      }

      final data = jsonDecode(response.body) as List;

      if (!mounted) return;

      setState(() {
        _provinces = data.map((e) => Map<String, dynamic>.from(e)).toList();
        _loadingProvinces = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loadingProvinces = false;
        _error = 'Data provinsi gagal dimuat. Periksa koneksi internet.';
      });
    }
  }

  Future<void> _loadCities(String provinceId) async {
    setState(() {
      _cities = [];
      _cityName = null;
      _loadingCities = true;
    });

    try {
      final response = await http.get(
        Uri.parse(
          'https://www.emsifa.com/api-wilayah-indonesia/api/regencies/$provinceId.json',
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal mengambil data kabupaten/kota.');
      }

      final data = jsonDecode(response.body) as List;

      if (!mounted) return;

      setState(() {
        _cities = data.map((e) => Map<String, dynamic>.from(e)).toList();
        _loadingCities = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _loadingCities = false;
        _error = 'Data kabupaten/kota gagal dimuat.';
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _gettingLocation = true;
      _error = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Aktifkan GPS atau layanan lokasi HP terlebih dahulu.');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Izin lokasi belum diberikan.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Izin lokasi ditolak permanen. Aktifkan melalui Pengaturan HP.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      if (!mounted) return;

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _gettingLocation = false);
      }
    }
  }

  Future<void> _continueToHome() async {
    if (_saving) return;

    if (_provinceName == null || _cityName == null) {
      setState(() {
        _error = 'Pilih provinsi dan kabupaten/kota terlebih dahulu.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('user_province', _provinceName!);
      await prefs.setString('user_city', _cityName!);

      if (_latitude != null && _longitude != null) {
        await prefs.setDouble('user_latitude', _latitude!);
        await prefs.setDouble('user_longitude', _longitude!);
        await prefs.setBool('gps_location_available', true);
      } else {
        await prefs.remove('user_latitude');
        await prefs.remove('user_longitude');
        await prefs.setBool('gps_location_available', false);
      }

      if (!mounted) return;

      Navigator.pushReplacementNamed(context, '/home');
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _error = 'Lokasi gagal disimpan. Coba kembali.';
        _saving = false;
      });
    }
  }

  InputDecoration _decoration(
    BuildContext context,
    String label,
    IconData icon,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      prefixIcon: Icon(
        icon,
        color: AppColors.primaryBlue,
        size: 20,
      ),
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppColors.primaryBlue,
          width: 1.6,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Pilih Lokasi',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HERO HEADER CARD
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
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        size: 34,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Di mana lokasi kamu?',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Atur wilayah agar pencarian barang hilang lebih relevan.',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white70,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // MANUAL SELECTION CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: modernCardDecoration(context, radius: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.map_outlined,
                            color: AppColors.primaryBlue,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Pilih Wilayah Secara Manual',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    if (_loadingProvinces)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_provinces.isEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _loadProvinces,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Muat ulang data wilayah'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _provinceId,
                        decoration: _decoration(
                          context,
                          'Provinsi',
                          Icons.map_outlined,
                        ),
                        hint: const Text('Pilih provinsi'),
                        items: _provinces.map((province) {
                          return DropdownMenuItem<String>(
                            value: province['id'].toString(),
                            child: Text(province['name'].toString()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value == null) return;

                          final province = _provinces.firstWhere(
                            (item) => item['id'].toString() == value,
                          );

                          setState(() {
                            _provinceId = value;
                            _provinceName = province['name'].toString();
                            _cityName = null;
                            _latitude = null;
                            _longitude = null;
                          });

                          _loadCities(value);
                        },
                      ),

                    const SizedBox(height: 14),

                    DropdownButtonFormField<String>(
                      key: ValueKey('city_$_provinceId'),
                      isExpanded: true,
                      initialValue: _cityName,
                      decoration: _decoration(
                        context,
                        'Kabupaten/Kota',
                        Icons.location_city_outlined,
                      ),
                      hint: Text(
                        _provinceId == null
                            ? 'Pilih provinsi terlebih dahulu'
                            : 'Pilih kabupaten/kota',
                      ),
                      items: _cities.map((city) {
                        return DropdownMenuItem<String>(
                          value: city['name'].toString(),
                          child: Text(city['name'].toString()),
                        );
                      }).toList(),
                      onChanged: _provinceId == null || _loadingCities
                          ? null
                          : (value) {
                              setState(() {
                                _cityName = value;
                                _latitude = null;
                                _longitude = null;
                                _error = null;
                              });
                            },
                    ),

                    if (_loadingCities) ...[
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: const LinearProgressIndicator(minHeight: 3.5),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // GPS CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: modernCardDecoration(context, radius: 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.foundAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.my_location_rounded,
                            color: AppColors.foundAccent,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Koordinat GPS (Opsional)',
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                              Text(
                                'Deteksi titik lokasi akurat perangkat Anda',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: _gettingLocation ? null : _getCurrentLocation,
                      icon: _gettingLocation
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.gps_fixed_rounded, size: 20),
                      label: Text(
                        _gettingLocation
                            ? 'Mendeteksi lokasi...'
                            : 'Gunakan Lokasi Saya (GPS)',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        foregroundColor: AppColors.primaryBlue,
                        side: BorderSide(
                          color: AppColors.primaryBlue.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),

                    if (_latitude != null && _longitude != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.foundAccent.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.foundAccent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.foundAccent,
                              size: 22,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Lokasi GPS berhasil didapatkan',
                                    style: TextStyle(
                                      color: AppColors.foundAccent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Lat: ${_latitude!.toStringAsFixed(5)}  •  Long: ${_longitude!.toStringAsFixed(5)}',
                                    style: TextStyle(
                                      color: colorScheme.onSurface,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              if (_error != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.lostAccent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.lostAccent.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.lostAccent,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            color: AppColors.lostAccent,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 24),

              GradientButton(
                label: _saving ? 'Menyimpan...' : 'Lanjutkan ke Beranda',
                isLoading: _saving,
                icon: Icons.arrow_forward_rounded,
                onPressed: _saving ? null : _continueToHome,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
