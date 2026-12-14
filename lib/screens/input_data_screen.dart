import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/student_input.dart';
import '../services/auth_service.dart';
import '../services/kampus_service.dart';
import '../services/penilaian_service.dart';
import '../widgets/centered_content.dart';
import '../widgets/page_transition.dart';
import 'dashboard_screen.dart';
import 'result_screen.dart';

class _RupiahTextInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final formatted = _formatRibuan(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  String _formatRibuan(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

class InputDataScreen extends StatefulWidget {
  const InputDataScreen({super.key});

  @override
  State<InputDataScreen> createState() => _InputDataScreenState();
}

class _InputDataScreenState extends State<InputDataScreen> {
  final nilaiController = TextEditingController();
  final pendapatanController = TextEditingController();
  final tanggunganController = TextEditingController();
  final jurusanController = TextEditingController();
  final biayaController = TextEditingController();

  final List<int?> jawabanMinat = List<int?>.filled(15, null);
  String pilihanJadwal = 'reguler';
  bool bersediaKsk = false;
  bool memproses = false;

  // Daftar prodi dari DB untuk dropdown Jurusan Diminati, supaya user
  // hanya memilih prodi yang memang ada datanya (dan cocok dengan
  // pencocokan FC05). Kalau gagal dimuat, _daftarProdi kosong dan
  // field kembali jadi teks bebas (jurusanController).
  List<String> _daftarProdi = [];
  String? _jurusanTerpilih;

  @override
  void initState() {
    super.initState();
    KampusService().daftarProgramStudi().then((prodi) {
      if (!mounted) return;
      setState(() {
        _daftarProdi = prodi;
      });
    }).catchError((_) {
      // Biarkan _daftarProdi kosong: field jadi teks bebas.
    });
  }

  final Color primaryColor = const Color(0xFF3157C8);
  final Color backgroundColor = const Color(0xFFF5F6FF);
  final Color darkNavy = const Color(0xFF1B2A52);
  final Color badgeColor = const Color(0xFFEAF1FF);
  final Color fieldColor = const Color(0xFFF0F3FF);

  double? _parseRupiah(String text) {
    final bersih = text.replaceAll('.', '').replaceAll(',', '').replaceAll(' ', '').trim();
    if (bersih.isEmpty) return null;
    return double.tryParse(bersih);
  }

  double _parseSkor(String text) {
    return double.tryParse(text.replaceAll(',', '.').trim()) ?? -1;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  int get _jumlahTerjawab {
    return jawabanMinat.where((jawaban) => jawaban != null).length;
  }

  double? get _rataRataMinat {
    final terjawab = jawabanMinat.whereType<int>().toList();
    if (terjawab.isEmpty) return null;
    return terjawab.reduce((a, b) => a + b) / terjawab.length;
  }

  String get _teksRataRataMinat {
    final rataRata = _rataRataMinat;
    if (rataRata == null) {
      return 'Rata-rata skor minat: - (0/15 terjawab)';
    }
    final teks = rataRata.toStringAsFixed(2).replaceAll('.', ',');
    return 'Rata-rata skor minat: $teks ($_jumlahTerjawab/15 terjawab)';
  }

  // Validasi form lalu simpan penilaian lewat PenilaianService backend
  // (satu transaksi: input_penilaian + jawaban_minat + hasil_fuzzy +
  // rekomendasi), kemudian buka layar Hasil dengan HasilPenilaian yang
  // dikembalikan. Jarak kampus maksimum sudah dihapus dari form, jadi
  // dikirim null dan jarak tidak lagi jadi syarat lolos penuh FC05.
  Future<void> _lihatHasil() async {
    if (memproses) return;
    final nama = AuthService.currentUserName ?? '';
    final nilaiRaport = _parseSkor(nilaiController.text);
    final pendapatanGabungan = _parseRupiah(pendapatanController.text);
    final tanggungan = int.tryParse(tanggunganController.text.trim());
    // Jurusan dari dropdown kalau ada; kalau daftar prodi gagal dimuat,
    // pakai teks bebas jurusanController.
    final jurusan = _jurusanTerpilih ?? jurusanController.text.trim();
    final biaya = _parseRupiah(biayaController.text);

    if (_jumlahTerjawab < 15) {
      _showError('Semua pernyataan kuesioner minat harus dijawab!');
      return;
    }

    if (nilaiRaport < 0 || nilaiRaport > 100) {
      _showError('Nilai raport harus diisi dengan angka 0 sampai 100!');
      return;
    }

    if (pendapatanGabungan == null || pendapatanGabungan <= 0) {
      _showError('Pendapatan gabungan orang tua harus diisi dengan angka lebih dari 0!');
      return;
    }

    if (tanggungan == null || tanggungan < 1 || tanggungan > 7) {
      _showError('Jumlah tanggungan harus diisi dengan angka 1 sampai 7!');
      return;
    }

    if (jurusan.isEmpty) {
      _showError('Jurusan/program studi yang diminati harus diisi!');
      return;
    }

    if (biaya == null || biaya <= 0) {
      _showError('Kemampuan biaya per semester harus diisi dengan angka lebih dari 0!');
      return;
    }

    final input = StudentInput(
      nama: nama,
      jawabanMinat: jawabanMinat.whereType<int>().toList(),
      nilaiRaport: nilaiRaport,
      pendapatanGabungan: pendapatanGabungan,
      jumlahTanggungan: tanggungan,
      jurusanDiminati: jurusan,
      kemampuanBiaya: biaya,
      pilihanJadwal: pilihanJadwal,
      bersediaKsk: bersediaKsk,
    );

    final usersId = AuthService.currentUserId;
    if (usersId == null) {
      _showError('Sesi login habis, silakan login ulang.');
      return;
    }

    // jawaban: pertanyaan_id 1-15 -> skor Likert 1-5.
    final jawaban = <int, int>{
      for (var i = 0; i < 15; i++) i + 1: jawabanMinat[i]!,
    };

    setState(() {
      memproses = true;
    });
    try {
      final hasil = await PenilaianService().prosesPenilaian(
        usersId: usersId,
        jawaban: jawaban,
        nilaiRaport: nilaiRaport,
        pendapatanAsli: pendapatanGabungan.round(),
        jumlahTanggungan: tanggungan,
        jurusanDiminati: jurusan,
        jarakMaksKm: null,
        kemampuanBiaya: biaya.round(),
        pilihanJadwal: pilihanJadwal,
        bersediaKsk: bersediaKsk,
      );
      if (!mounted) return;
      Navigator.push(
        context,
        slideRoute(ResultScreen(input: input, hasil: hasil)),
      );
    } catch (e) {
      if (!mounted) return;
      _showError('Gagal menyimpan hasil analisis: $e');
    } finally {
      if (mounted) {
        setState(() {
          memproses = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nilaiController.dispose();
    pendapatanController.dispose();
    tanggunganController.dispose();
    jurusanController.dispose();
    biayaController.dispose();
    super.dispose();
  }

  // Header biru gradasi dengan sudut bawah membulat, tombol kembali,
  // judul, dan tombol beranda (sesuai mockup).
  Widget _header() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2F6BFF), Color(0xFF3157C8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Stack(
        children: [
          // Lingkaran dekoratif kanan atas.
          Positioned(
            top: -70,
            right: -70,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            top: true,
            bottom: false,
            child: SizedBox(
              height: 56,
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Input Data Siswa',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.home, color: Colors.white),
                    tooltip: 'Beranda',
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        slideRoute(const DashboardScreen()),
                        (route) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kartu seksi putih: badge lingkaran biru muda + garis vertikal + judul.
  // trailing tidak nullable (default kotak kosong) supaya tidak perlu
  // cek null di Row — sintaks null-aware element '?' tidak didukung
  // versi Dart proyek ini.
  Widget _sectionCard({
    required IconData icon,
    required String title,
    Widget trailing = const SizedBox.shrink(),
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: badgeColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: primaryColor, size: 26),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 1,
                  height: 44,
                  color: const Color(0xFFE0E0E0),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkNavy,
                    ),
                  ),
                ),
                trailing,
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  // Label field: ikon + teks.
  // Label field: ikon + teks. Ukuran dibuat ringkas agar label panjang
  // seperti "Jumlah Tanggungan" muat satu baris di kolom dua, sehingga
  // kotak input di bawahnya sejajar (tidak turun sedikit).
  Widget _fieldLabel(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 16),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: darkNavy,
            ),
          ),
        ),
      ],
    );
  }

  // Kotak input abu-abu muda (sesuai mockup).
  Widget _input(
    TextEditingController controller, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: fieldColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 1.5),
        ),
      ),
    );
  }

  // Satu kolom field: label di atas, kotak input di bawah.
  Widget _fieldColumn({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(icon, label),
        const SizedBox(height: 8),
        _input(
          controller,
          hint: hint,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
        ),
      ],
    );
  }

  // Dropdown Jurusan Diminati: sumbernya tabel program_studi di DB.
  // Gaya kotaknya disamakan dengan _input (abu-abu muda, radius 12).
  // Kalau daftar prodi belum/gagal dimuat, kembali jadi teks bebas
  // (jurusanController) supaya form tetap bisa dipakai.
  Widget _dropdownJurusan() {
    if (_daftarProdi.isEmpty) {
      return _fieldColumn(
        icon: Icons.school_outlined,
        label: 'Jurusan Diminati',
        controller: jurusanController,
        hint: 'Sistem Informasi',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(Icons.school_outlined, 'Jurusan Diminati'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _jurusanTerpilih,
          isExpanded: true,
          decoration: InputDecoration(
            hintText: 'Pilih jurusan',
            filled: true,
            fillColor: fieldColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primaryColor, width: 1.5),
            ),
          ),
          items: _daftarProdi
              .map(
                (prodi) => DropdownMenuItem<String>(
                  value: prodi,
                  child: Text(
                    prodi,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _jurusanTerpilih = value;
            });
          },
        ),
      ],
    );
  }

  // Baris data (Kartu A): ikon + label + ":" + nilai read-only.
  // Nama lengkap diambil otomatis dari akun yang login, jadi tidak
  // bisa diubah dari form ini; gayanya disamakan dengan kotak input.
  Widget _dataRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: primaryColor, size: 20),
        const SizedBox(width: 10),
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: darkNavy,
            ),
          ),
        ),
        Text(
          ':',
          style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              color: fieldColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value.isEmpty ? '-' : value,
              style: TextStyle(fontSize: 16, color: darkNavy),
            ),
          ),
        ),
      ],
    );
  }

  // Progress kuesioner: "x / 15" + bar.
  Widget _progressKuesioner() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '$_jumlahTerjawab / 15',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: darkNavy,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 80,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: _jumlahTerjawab / 15,
              backgroundColor: const Color(0xFFE0E7F5),
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              minHeight: 6,
            ),
          ),
        ),
      ],
    );
  }

  // Tombol pill 1-5 untuk kuesioner Likert (sesuai mockup).
  Widget _pillButton({
    required int nilai,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? primaryColor : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? primaryColor : const Color(0xFFD0D7E8),
            ),
          ),
          child: Text(
            '$nilai',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: selected ? Colors.white : darkNavy,
            ),
          ),
        ),
      ),
    );
  }

  Widget _pernyataanMinat(int nomor, String pernyataan) {
    final index = nomor - 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pernyataan,
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: darkNavy,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (int i = 0; i < 5; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                _pillButton(
                  nilai: i + 1,
                  selected: jawabanMinat[index] == i + 1,
                  onTap: () {
                    setState(() {
                      jawabanMinat[index] = i + 1;
                    });
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _kelompokKuesioner(String judul, List<String> pernyataan, int mulai) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: darkNavy,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(pernyataan.length, (i) {
          return _pernyataanMinat(mulai + i, pernyataan[i]);
        }),
      ],
    );
  }

  // Kontrol segmented 2 pilihan (sesuai mockup: yang dipilih biru penuh).
  Widget _segmented({
    required List<String> options,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    return Row(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              onTap: () => onChanged(options[i]),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: options[i] == selected
                      ? primaryColor
                      : fieldColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  options[i],
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color:
                        options[i] == selected ? Colors.white : darkNavy,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // Tombol bawah gradasi biru (sesuai mockup), selalu terlihat.
  Widget _bottomButton() {
    return Container(
      color: backgroundColor,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2F6BFF), Color(0xFF3157C8)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.35),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: memproses ? null : _lihatHasil,
            child: SizedBox(
              height: 56,
              child: memproses
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 3,
                        ),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'LIHAT HASIL ANALISIS',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, color: Colors.white, size: 20),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        children: [
          _header(),
          Expanded(
            child: CenteredContent(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Data Siswa
                    _sectionCard(
                      icon: Icons.person_outline,
                      title: 'A. Data Siswa',
                      children: [
                        _dataRow(
                          icon: Icons.person_outline,
                          label: 'Nama Lengkap',
                          value: AuthService.currentUserName ?? '',
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // B. Kuesioner Minat
                    _sectionCard(
                      icon: Icons.assignment_outlined,
                      title: 'B. Kuesioner Minat',
                      trailing: _progressKuesioner(),
                      children: [
                        Text(
                          'Skala: 1 = Sangat Tidak Setuju, 2 = Tidak Setuju, '
                          '3 = Netral, 4 = Setuju, 5 = Sangat Setuju',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _teksRataRataMinat,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        _kelompokKuesioner(
                          'A. Keinginan untuk berprestasi',
                          const [
                            'Saya berusaha meraih prestasi belajar yang tinggi agar lebih mudah diterima di perguruan tinggi.',
                            'Saya mempunyai target belajar sampai ke perguruan tinggi karena hal itu merupakan prestasi tersendiri.',
                            'Saya belajar lebih giat, termasuk mengikuti bimbingan/les persiapan seleksi masuk perguruan tinggi.',
                            'Saya mengembangkan kemampuan non-akademik untuk menunjang prestasi saya.',
                          ],
                          1,
                        ),
                        const SizedBox(height: 8),
                        _kelompokKuesioner(
                          'B. Keinginan untuk mencapai cita-cita',
                          const [
                            'Saya yakin melanjutkan pendidikan ke perguruan tinggi akan memudahkan saya mencapai cita-cita.',
                            'Saya memilih jurusan di perguruan tinggi yang sesuai dengan cita-cita saya.',
                            'Saya mempersiapkan diri untuk mengikuti seleksi masuk perguruan tinggi.',
                            'Saya mengikuti berbagai try out seleksi masuk perguruan tinggi.',
                          ],
                          5,
                        ),
                        const SizedBox(height: 8),
                        _kelompokKuesioner(
                          'C. Adanya perasaan senang',
                          const [
                            'Saya merasa senang bila diterima di perguruan tinggi pada jurusan yang saya inginkan.',
                            'Saya senang mengikuti kegiatan sosialisasi dari perguruan tinggi.',
                            'Saya senang berdiskusi tentang perguruan tinggi dengan orang tua dan teman-teman.',
                          ],
                          9,
                        ),
                        const SizedBox(height: 8),
                        _kelompokKuesioner(
                          'D. Ketertarikan terhadap informasi perguruan tinggi',
                          const [
                            'Saya tertarik mencari informasi tentang tata cara masuk perguruan tinggi.',
                            'Saya tertarik mencari informasi tentang peluang masuk jurusan yang saya inginkan di perguruan tinggi.',
                            'Saya mengikuti perkembangan informasi tentang pendidikan di perguruan tinggi.',
                            'Saya mengikuti expo perguruan tinggi untuk mengetahui karakteristik perguruan tinggi.',
                          ],
                          12,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // C. Data Penilaian
                    _sectionCard(
                      icon: Icons.school_outlined,
                      title: 'C. Data Penilaian',
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _fieldColumn(
                                icon: Icons.bar_chart_outlined,
                                label: 'Nilai Rapor',
                                controller: nilaiController,
                                hint: '89.50',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _fieldColumn(
                                icon: Icons.group_outlined,
                                label: 'Jumlah Tanggungan',
                                controller: tanggunganController,
                                hint: '5',
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Jumlah anak yang masih menjadi tanggungan orang tua (termasuk kamu).',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 14),
                        _fieldColumn(
                          icon: Icons.money_outlined,
                          label: 'Pendapatan Gabungan Orang Tua (Rp/bulan)',
                          controller: pendapatanController,
                          hint: '3.500.000',
                          keyboardType: TextInputType.number,
                          inputFormatters: [_RupiahTextInputFormatter()],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // D. Data Pendukung
                    _sectionCard(
                      icon: Icons.description_outlined,
                      title: 'D. Data Pendukung',
                      children: [
                        _dropdownJurusan(),
                        const SizedBox(height: 14),
                        _fieldColumn(
                          icon: Icons.money_outlined,
                          label: 'Kemampuan Biaya per Semester (Rp)',
                          controller: biayaController,
                          hint: '5.000.000',
                          keyboardType: TextInputType.number,
                          inputFormatters: [_RupiahTextInputFormatter()],
                        ),
                        const SizedBox(height: 14),
                        _fieldLabel(
                          Icons.calendar_today_outlined,
                          'Pilihan Kuliah',
                        ),
                        const SizedBox(height: 8),
                        _segmented(
                          options: const ['Reguler', 'Fleksibel'],
                          selected: pilihanJadwal == 'reguler'
                              ? 'Reguler'
                              : 'Fleksibel',
                          onChanged: (label) {
                            setState(() {
                              pilihanJadwal = label.toLowerCase();
                            });
                          },
                        ),
                        const SizedBox(height: 14),
                        _fieldLabel(
                          Icons.work_outline,
                          'Kesediaan Kuliah Sambil Kerja',
                        ),
                        const SizedBox(height: 8),
                        _segmented(
                          options: const ['Ya', 'Tidak'],
                          selected: bersediaKsk ? 'Ya' : 'Tidak',
                          onChanged: (label) {
                            setState(() {
                              bersediaKsk = label == 'Ya';
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
          _bottomButton(),
        ],
      ),
    );
  }
}
