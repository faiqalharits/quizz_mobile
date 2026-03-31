import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────────────────────
// GLOBAL THEME COLORS (Samain dengan halaman sebelumnya)
// ─────────────────────────────────────────────────────────────────────────────
class AppColors {
  static const Color primaryDark = Color(0xFF0D2422); // Emerald Gelap
  static const Color primaryLight = Color(0xFF1A3A38); // Emerald Terang
  static const Color gold = Color(0xFFD4AF6A); // Emas Utama
  static const Color goldDark = Color(0xFF8B6A2F); // Emas Gelap
  static const Color card = Color(0xFF161B1B); // Warna Card
  static const Color inputBg = Color(0xFF1E2626); // Background Input
  static const Color divider = Color(0xFF2C3636); // Garis Pemisah
  static const Color textHigh = Color(0xFFF5F5F5); // Putih Terang
  static const Color textMid = Color(0xFFA0A0A0); // Abu-abu Text
}

// ─────────────────────────────────────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────────────────────────────────────
class PrayerSchedule {
  final String imsak, subuh, terbit, dhuha, dzuhur, ashar, maghrib, isya, tanggalLengkap, hari;

  const PrayerSchedule({
    required this.imsak, required this.subuh, required this.terbit,
    required this.dhuha, required this.dzuhur, required this.ashar,
    required this.maghrib, required this.isya, required this.tanggalLengkap,
    required this.hari,
  });

  factory PrayerSchedule.fromJson(Map<String, dynamic> json) {
    return PrayerSchedule(
      imsak: json['imsak'] ?? '-', subuh: json['subuh'] ?? '-',
      terbit: json['terbit'] ?? '-', dhuha: json['dhuha'] ?? '-',
      dzuhur: json['dzuhur'] ?? '-', ashar: json['ashar'] ?? '-',
      maghrib: json['maghrib'] ?? '-', isya: json['isya'] ?? '-',
      tanggalLengkap: json['tanggal_lengkap'] ?? '', hari: json['hari'] ?? '',
    );
  }
}

class _PrayerInfo {
  final String name;
  final IconData icon;
  final String Function(PrayerSchedule) timeGetter;
  const _PrayerInfo({required this.name, required this.icon, required this.timeGetter});
}

final List<_PrayerInfo> _prayerList = [
  _PrayerInfo(name: 'Imsak', icon: Icons.nights_stay_outlined, timeGetter: (s) => s.imsak),
  _PrayerInfo(name: 'Subuh', icon: Icons.wb_twilight_rounded, timeGetter: (s) => s.subuh),
  _PrayerInfo(name: 'Terbit', icon: Icons.wb_sunny_outlined, timeGetter: (s) => s.terbit),
  _PrayerInfo(name: 'Dhuha', icon: Icons.light_mode_outlined, timeGetter: (s) => s.dhuha),
  _PrayerInfo(name: 'Dzuhur', icon: Icons.wb_sunny_rounded, timeGetter: (s) => s.dzuhur),
  _PrayerInfo(name: 'Ashar', icon: Icons.cloud_outlined, timeGetter: (s) => s.ashar),
  _PrayerInfo(name: 'Maghrib', icon: Icons.wb_twilight_outlined, timeGetter: (s) => s.maghrib),
  _PrayerInfo(name: 'Isya', icon: Icons.dark_mode_outlined, timeGetter: (s) => s.isya),
];

// ─────────────────────────────────────────────────────────────────────────────
// PRAYER BODY
// ─────────────────────────────────────────────────────────────────────────────
class PrayerTimesBody extends StatefulWidget {
  const PrayerTimesBody({super.key});
  @override
  State<PrayerTimesBody> createState() => _PrayerTimesBodyState();
}

class _PrayerTimesBodyState extends State<PrayerTimesBody> {
  bool _isLoading = true;
  bool _hasError = false;
  PrayerSchedule? _todaySchedule;
  String _kabkota = 'Kota Depok';
  String _provinsi = 'Jawa Barat';
  List<String> _provinsiList = [];
  List<String> _kabkotaList = [];
  bool _loadingProvinsi = false;
  bool _loadingKabkota = false;
  String? _nextPrayerName, _nextPrayerTime;
  Duration? _timeUntilNext;

  @override
  void initState() {
    super.initState();
    _fetchProvinsi();
    _fetchSchedule();
  }

  Future<void> _fetchProvinsi() async {
    setState(() => _loadingProvinsi = true);
    try {
      final res = await http.get(Uri.parse('https://equran.id/api/v2/shalat/provinsi'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        setState(() {
          _provinsiList = List<String>.from(data['data']);
          _loadingProvinsi = false;
        });
        await _fetchKabkota(_provinsi);
      }
    } catch (_) { if (mounted) setState(() => _loadingProvinsi = false); }
  }

  Future<void> _fetchKabkota(String provinsi) async {
    setState(() => _loadingKabkota = true);
    try {
      final res = await http.post(
        Uri.parse('https://equran.id/api/v2/shalat/kabkota'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'provinsi': provinsi}),
      );
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        if (mounted) setState(() { _kabkotaList = List<String>.from(data['data']); _loadingKabkota = false; });
      }
    } catch (_) { if (mounted) setState(() => _loadingKabkota = false); }
  }

  Future<void> _fetchSchedule() async {
    if (mounted) setState(() { _isLoading = true; _hasError = false; });
    try {
      final now = DateTime.now();
      final res = await http.post(
        Uri.parse('https://equran.id/api/v2/shalat'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'provinsi': _provinsi, 'kabkota': _kabkota,
          'bulan': now.month, 'tahun': now.year,
        }),
      );

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final jadwal = data['data']['jadwal'] as List;
        final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        final todayJson = jadwal.firstWhere((j) => j['tanggal_lengkap'] == todayStr, orElse: () => jadwal[0]);
        final schedule = PrayerSchedule.fromJson(todayJson);
        _computeNextPrayer(schedule, now);
        if (mounted) setState(() { _todaySchedule = schedule; _isLoading = false; });
      } else {
        if (mounted) setState(() { _hasError = true; _isLoading = false; });
      }
    } catch (e) { if (mounted) setState(() { _hasError = true; _isLoading = false; }); }
  }

  void _computeNextPrayer(PrayerSchedule s, DateTime now) {
    final prayers = [
      MapEntry('Subuh', s.subuh), MapEntry('Terbit', s.terbit),
      MapEntry('Dhuha', s.dhuha), MapEntry('Dzuhur', s.dzuhur),
      MapEntry('Ashar', s.ashar), MapEntry('Maghrib', s.maghrib),
      MapEntry('Isya', s.isya),
    ];

    for (final p in prayers) {
      final parts = p.value.split(':');
      if (parts.length < 2) continue;
      final prayerTime = DateTime(now.year, now.month, now.day, int.tryParse(parts[0]) ?? 0, int.tryParse(parts[1]) ?? 0);
      if (prayerTime.isAfter(now)) {
        _nextPrayerName = p.key; _nextPrayerTime = p.value;
        _timeUntilNext = prayerTime.difference(now);
        return;
      }
    }
    _nextPrayerName = 'Subuh'; _nextPrayerTime = s.subuh; _timeUntilNext = null;
  }

  void _showLocationPicker() {
    String tempProvinsi = _provinsi;
    String? tempKabkota = _kabkota;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx2, setModalState) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx2).viewInsets.bottom + 30, left: 24, right: 24, top: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 50, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 25),
              const Text('Ubah Lokasi', style: TextStyle(color: AppColors.gold, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'serif')),
              const SizedBox(height: 20),
              _buildDropdownLabel('PROVINSI'),
              _loadingProvinsi
                  ? const LinearProgressIndicator(color: AppColors.gold)
                  : _buildDropdownContainer(DropdownButton<String>(
                value: tempProvinsi, isExpanded: true, dropdownColor: AppColors.card,
                style: const TextStyle(color: AppColors.textHigh),
                items: _provinsiList.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (val) async {
                  if (val == null) return;
                  setModalState(() { tempProvinsi = val; tempKabkota = null; });
                  await _fetchKabkota(val);
                  setModalState(() {});
                },
              )),
              const SizedBox(height: 15),
              _buildDropdownLabel('KOTA / KABUPATEN'),
              _loadingKabkota
                  ? const LinearProgressIndicator(color: AppColors.gold)
                  : _buildDropdownContainer(DropdownButton<String>(
                value: _kabkotaList.contains(tempKabkota) ? tempKabkota : (_kabkotaList.isNotEmpty ? _kabkotaList[0] : null),
                isExpanded: true, dropdownColor: AppColors.card,
                style: const TextStyle(color: AppColors.textHigh),
                items: _kabkotaList.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
                onChanged: (val) => setModalState(() => tempKabkota = val),
              )),
              const SizedBox(height: 30),
              _buildApplyButton(() {
                if (tempKabkota == null) return;
                setState(() { _provinsi = tempProvinsi; _kabkota = tempKabkota!; });
                Navigator.pop(ctx2); _fetchSchedule();
              }),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.gold));
    if (_hasError) return _buildErrorState();
    return _buildMainContent();
  }

  Widget _buildMainContent() {
    final s = _todaySchedule!;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroCard(),
          const SizedBox(height: 30),
          const Text('JADWAL HARI INI', style: TextStyle(color: AppColors.textMid, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2)),
          const SizedBox(height: 15),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: AppColors.divider),
            ),
            child: Column(
              children: List.generate(_prayerList.length, (index) {
                final p = _prayerList[index];
                bool isNext = p.name == _nextPrayerName;
                return _buildPrayerItem(p.name, p.timeGetter(s), p.icon, isNext, index == _prayerList.length - 1);
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primaryDark], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.3)),
        boxShadow: [BoxShadow(color: Colors.black45, blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.access_time_filled, color: AppColors.gold, size: 16),
              const SizedBox(width: 8),
              Text('BERIKUTNYA: $_nextPrayerName', style: const TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
            ],
          ),
          const SizedBox(height: 10),
          Text(_nextPrayerTime ?? '--:--', style: const TextStyle(color: AppColors.textHigh, fontSize: 48, fontWeight: FontWeight.bold, fontFamily: 'serif')),
          if (_timeUntilNext != null)
            Text('${_timeUntilNext!.inHours} jam ${_timeUntilNext!.inMinutes.remainder(60)} menit lagi',
                style: TextStyle(color: AppColors.textHigh.withOpacity(0.6), fontSize: 14)),
          const Padding(padding: EdgeInsets.symmetric(vertical: 15), child: Divider(color: Colors.white12)),
          Row(
            children: [
              const Icon(Icons.location_on, color: AppColors.gold, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text('$_kabkota, $_provinsi', style: const TextStyle(color: AppColors.textHigh, fontSize: 13, fontWeight: FontWeight.w500))),
              GestureDetector(
                onTap: _showLocationPicker,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.gold.withOpacity(0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.gold.withOpacity(0.5))),
                  child: const Text('UBAH', style: TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildPrayerItem(String name, String time, IconData icon, bool isNext, bool isLast) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isNext ? AppColors.gold.withOpacity(0.08) : Colors.transparent,
        border: Border(bottom: BorderSide(color: isLast ? Colors.transparent : AppColors.divider)),
      ),
      child: Row(
        children: [
          Icon(icon, color: isNext ? AppColors.gold : AppColors.textMid, size: 22),
          const SizedBox(width: 15),
          Text(name, style: TextStyle(color: isNext ? AppColors.textHigh : AppColors.textMid, fontSize: 16, fontWeight: isNext ? FontWeight.bold : FontWeight.w400)),
          const Spacer(),
          Text(time, style: TextStyle(color: isNext ? AppColors.gold : AppColors.textHigh, fontSize: 17, fontWeight: isNext ? FontWeight.bold : FontWeight.w600, fontFamily: 'serif')),
        ],
      ),
    );
  }

  // Helper Widgets
  Widget _buildDropdownLabel(String label) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(label, style: const TextStyle(color: AppColors.textMid, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)));
  Widget _buildDropdownContainer(Widget child) => Container(padding: const EdgeInsets.symmetric(horizontal: 15), decoration: BoxDecoration(color: AppColors.inputBg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.divider)), child: DropdownButtonHideUnderline(child: child));
  Widget _buildApplyButton(VoidCallback onTap) => GestureDetector(onTap: onTap, child: Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.gold, AppColors.goldDark]), borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('Simpan Perubahan', style: TextStyle(color: AppColors.primaryDark, fontWeight: FontWeight.bold, fontSize: 15)))));
  Widget _buildErrorState() => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.cloud_off, color: AppColors.textMid, size: 50), const SizedBox(height: 15), const Text('Gagal Memuat Data', style: TextStyle(color: AppColors.textHigh)), TextButton(onPressed: _fetchSchedule, child: const Text('Coba Lagi', style: TextStyle(color: AppColors.gold)))]));
}