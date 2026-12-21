import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/beasiswa_model.dart';
import '../models/kampus_model.dart';
import '../services/beasiswa_service.dart';
import '../services/kampus_service.dart';
import '../utils/badge.dart';
import '../widgets/centered_content.dart';

class MasterDataScreen extends StatefulWidget {
  const MasterDataScreen({super.key});

  @override
  State<MasterDataScreen> createState() => _MasterDataScreenState();
}

class _MasterDataScreenState extends State<MasterDataScreen> {
  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);

  // Data master dari SQLite lokal (backend Ade).
  // Catatan: DB hanya punya 2 program studi (Teknik Informatika dan
  // Sistem Informasi) — 6 prodi statis lama dihapus karena tidak ada
  // di DB. Beasiswa juga tidak punya kolom jenjang, jadi badge di tab
  // Beasiswa menampilkan jenis (Pemerintah/Swasta).
  List<Kampus> _daftarKampus = [];
  List<Map<String, dynamic>> _daftarProdi = [];
  List<Beasiswa> _daftarBeasiswa = [];
  bool _memuat = true;
  String? _galat;

  @override
  void initState() {
    super.initState();
    _muatDataMaster();
  }

  Future<void> _muatDataMaster() async {
    try {
      final hasil = await Future.wait([
        KampusService().semuaKampus(),
        DatabaseHelper.instance.daftarProgramStudi(),
        BeasiswaService().semuaBeasiswa(),
      ]);
      if (!mounted) return;
      setState(() {
        _daftarKampus = hasil[0] as List<Kampus>;
        _daftarProdi = hasil[1] as List<Map<String, dynamic>>;
        _daftarBeasiswa = hasil[2] as List<Beasiswa>;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _galat = 'Gagal memuat data master: $e';
        _memuat = false;
      });
    }
  }

  String _labelJenisBeasiswa(Beasiswa beasiswa) {
    final jenis = (beasiswa.jenis ?? '').toLowerCase();
    return jenis.startsWith('pemerintah') ? 'Pemerintah' : 'Swasta';
  }

  void _tampilkanSegeraTersedia(BuildContext context, String fitur) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Fitur $fitur segera tersedia')),
    );
  }

  Widget _kartu({
    required Widget isi,
    required BuildContext context,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: isi),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                color: primaryColor,
                onPressed: () => _tampilkanSegeraTersedia(context, 'edit'),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Colors.red,
                onPressed: () => _tampilkanSegeraTersedia(context, 'hapus'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badgeInisial(String inisial, Color warna) {
    return CircleAvatar(
      radius: 28,
      backgroundColor: warna,
      child: Text(
        inisial,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _badgeJenjang(String jenjang) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE8EDFB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        jenjang,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
    );
  }

  Widget _teksSekunder(String teks) {
    return Text(
      teks,
      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
    );
  }

  Widget _tabKampus(BuildContext context) {
    if (_daftarKampus.isEmpty) {
      return const Center(child: Text('Belum ada data kampus.'));
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._daftarKampus.map(
          (kampus) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _kartu(
              context: context,
              isi: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _badgeInisial(
                    inisialDariNama(kampus.namaKampus),
                    warnaBadge(kampus.id),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          kampus.namaKampus,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        _teksSekunder(kampus.kota ?? '-'),
                        const SizedBox(height: 4),
                        _teksSekunder(
                          kampus.akreditasi == null
                              ? 'Akreditasi belum tersedia'
                              : 'Akreditasi ${kampus.akreditasi}',
                        ),
                        const SizedBox(height: 4),
                        Text(
                          kampus.labelBiaya,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tabProdi(BuildContext context) {
    if (_daftarProdi.isEmpty) {
      return const Center(child: Text('Belum ada data program studi.'));
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._daftarProdi.map(
          (prodi) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _kartu(
              context: context,
              isi: Row(
                children: [
                  Expanded(
                    child: Text(
                      prodi['nama_prodi'] as String,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _badgeJenjang((prodi['jenjang'] as String?) ?? '-'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tabBeasiswa(BuildContext context) {
    if (_daftarBeasiswa.isEmpty) {
      return const Center(child: Text('Belum ada data beasiswa.'));
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ..._daftarBeasiswa.map(
          (beasiswa) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _kartu(
              context: context,
              isi: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _badgeInisial(
                    inisialDariNama(beasiswa.namaBeasiswa),
                    warnaBadge(beasiswa.id),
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
                                beasiswa.namaBeasiswa,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _badgeJenjang(
                              _labelJenisBeasiswa(beasiswa),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _teksSekunder(
                          (beasiswa.penyelenggara ?? '').trim().isEmpty
                              ? 'Penyelenggara belum tersedia'
                              : beasiswa.penyelenggara ?? '',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          title: const Text('Data Master'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(text: 'Kampus'),
              Tab(text: 'Program Studi'),
              Tab(text: 'Beasiswa'),
            ],
          ),
        ),
        body: SafeArea(
          child: CenteredContent(
            child: _memuat
                ? const Center(child: CircularProgressIndicator())
                : _galat != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            _galat ?? 'Gagal memuat data master.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : TabBarView(
                        children: [
                          _tabKampus(context),
                          _tabProdi(context),
                          _tabBeasiswa(context),
                        ],
                      ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: primaryColor,
          onPressed: () => _tampilkanSegeraTersedia(context, 'tambah'),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}
