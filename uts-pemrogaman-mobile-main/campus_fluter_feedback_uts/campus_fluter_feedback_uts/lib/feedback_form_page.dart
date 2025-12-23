import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/feedback_item.dart';
import 'feedback_list_page.dart';

class FeedbackFormPage extends StatefulWidget {
  const FeedbackFormPage({super.key});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _pesanController = TextEditingController();

  // Dropdown fields
  String _selectedFakultas = 'Fakultas Tarbiyah dan Keguruan';
  String? _selectedProdi;
  String _selectedSemester = 'Semester 1';
  String _selectedAngkatan = '2025';

  // Dropdown data
  final List<String> _semesterList =
  List.generate(16, (i) => 'Semester ${i + 1}');

  final List<String> _angkatanList =
  List.generate(21, (i) => '${2010 + i}'); // 2010–2030

  final List<String> _fakultasList = [
    'Fakultas Tarbiyah dan Keguruan',
    'Fakultas Syariah',
    'Fakultas Ushuludin dan Studi Agama',
    'Fakultas Adab dan Humaniora',
    'Fakultas Ekonomi dan Bisnis Islam',
    'Fakultas Sains dan Teknologi',
    'Fakultas Dakwah',
  ];

  final Map<String, List<String>> _prodiByFakultas = {
    'Fakultas Tarbiyah dan Keguruan': [
      'Pendidikan Agama Islam',
      'Pendidikan Bahasa Arab',
      'Pendidikan Guru Madrasah Ibtidaiyah',
      'Manajemen Pendidikan Islam',
      'Pendidikan Islam Anak Usia Dini (PIAUD)',
      'Tadris Bahasa Inggris',
      'Tadris Biologi',
      'Tadris Fisika',
      'Tadris Matematika',
      'Pendidikan Profesi Guru (PPG)',
    ],
    'Fakultas Syariah': [
      'Perbandingan Mazhab',
      'Ilmu Pemerintahan',
      'Hukum Tatanegara',
      'Hukum Pidana Islam',
      'Hukum Keluarga Islam',
      'Hukum Ekonomi Syariah',
    ],
    'Fakultas Ushuludin dan Studi Agama': [
      'Pemikiran Politik Islam',
      'Ilmu Al-Quran dan Tafsir',
      'Aqidah dan Filsafat Islam',
      'Ilmu Hadis',
      'Studi Agama-Agama',
    ],
    'Fakultas Adab dan Humaniora': [
      'Sastra Inggris',
      'Bahasa dan Sastra Arab',
      'Sejarah Peradaban Islam',
      'Ilmu Perpustakaan',
    ],
    'Fakultas Ekonomi dan Bisnis Islam': [
      'Ekonomi Syariah',
      'Perbankan Syariah',
      'Akuntansi Syariah',
      'Manajemen Keuangan Syariah',
    ],
    'Fakultas Sains dan Teknologi': [
      'Kimia',
      'Fisika',
      'Sistem Informasi',
      'Biologi',
      'Statistika',
      'Arsitektur',
    ],
    'Fakultas Dakwah': [
      'Komunikasi dan Penyiaran Islam (KPI)',
      'Bimbingan Penyuluhan Islam (BPI)',
      'Jurnalistik Islam (JI)',
      'Manajemen Dakwah (MD)',
    ],
  };

  final Map<String, bool> _fasilitas = {
    'Perpustakaan': false,
    'Laboratorium': false,
    'Ruang Kelas': false,
    'Fasilitas Kampus': false,
  };

  double _rating = 3; // kepuasan
  String _jenis = 'Saran';
  bool _setuju = false;

  Future<void> _saveToLocal(FeedbackItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('feedback_list') ?? [];
    existing.add(jsonEncode(item.toJson()));
    await prefs.setStringList('feedback_list', existing);
  }

  void _trySave() async {
    if (!_setuju) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Perhatian'),
          content: const Text('Anda harus menyetujui syarat & ketentuan sebelum menyimpan.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
          ],
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      final fasilitasDipilih = _fasilitas.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      // BAGIAN INI YANG DIPERBAIKI
      final item = FeedbackItem(
        name: _nameController.text.trim(),
        nim: _nimController.text.trim(),
        fakultas: _selectedFakultas,
        programStudi: _selectedProdi ?? '-',
        semester: _selectedSemester,
        tahunAngkatan: _selectedAngkatan,
        fasilitas: fasilitasDipilih,
        nilai: _rating,
        jenis: _jenis,
        pesan: _pesanController.text.trim(),
        setuju: _setuju,
      );

      await _saveToLocal(item);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Feedback berhasil disimpan!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      setState(() {
        _nameController.clear();
        _nimController.clear();
        _pesanController.clear();
        _selectedFakultas = 'Fakultas Tarbiyah dan Keguruan';
        _selectedProdi = null;
        _selectedSemester = 'Semester 1';
        _selectedAngkatan = '2025';
        _fasilitas.updateAll((key, value) => false);
        _rating = 3;
        _jenis = 'Saran';
        _setuju = false;
      });

      Future.delayed(const Duration(milliseconds: 800), () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FeedbackListPage()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Feedback Mahasiswa'),
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Card(
          elevation: 6,
          shadowColor: colorScheme.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Nama
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Mahasiswa',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.isEmpty) ? 'Nama harus diisi' : null,
                  ),
                  const SizedBox(height: 12),

                  // NIM
                  TextFormField(
                    controller: _nimController,
                    decoration: const InputDecoration(
                      labelText: 'NIM',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'NIM harus diisi';
                      if (!RegExp(r'^\d+$').hasMatch(v.trim())) return 'NIM harus berupa angka';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),

                  // Fakultas
                  DropdownButtonFormField<String>(
                    value: _selectedFakultas,
                    items: _fakultasList
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedFakultas = v!;
                        _selectedProdi = null;
                      });
                    },
                    decoration: const InputDecoration(
                      labelText: 'Fakultas',
                      prefixIcon: Icon(Icons.school_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Prodi
                  DropdownButtonFormField<String>(
                    value: _selectedProdi,
                    hint: const Text('Pilih Program Studi'),
                    items: (_prodiByFakultas[_selectedFakultas] ?? [])
                        .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedProdi = v),
                    decoration: const InputDecoration(
                      labelText: 'Program Studi',
                      prefixIcon: Icon(Icons.menu_book_outlined),
                    ),
                    validator: (v) => v == null ? 'Prodi harus dipilih' : null,
                  ),
                  const SizedBox(height: 12),

                  // Semester
                  DropdownButtonFormField<String>(
                    value: _selectedSemester,
                    items: _semesterList
                        .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedSemester = v!),
                    decoration: const InputDecoration(
                      labelText: 'Semester',
                      prefixIcon: Icon(Icons.timeline_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Tahun Angkatan
                  DropdownButtonFormField<String>(
                    value: _selectedAngkatan,
                    items: _angkatanList
                        .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedAngkatan = v!),
                    decoration: const InputDecoration(
                      labelText: 'Tahun Angkatan',
                      prefixIcon: Icon(Icons.calendar_month_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Fasilitas
                  const Text('Fasilitas yang Dinilai:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ..._fasilitas.keys.map((key) {
                    return CheckboxListTile(
                      title: Text(key),
                      value: _fasilitas[key],
                      onChanged: (val) => setState(() => _fasilitas[key] = val!),
                    );
                  }),
                  const SizedBox(height: 16),

                  // Rating kepuasan
                  const Text('Nilai Kepuasan (1-5):', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < _rating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                        onPressed: () => setState(() => _rating = index + 1.0),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),

                  // Jenis feedback
                  const Text('Jenis Feedback:', style: TextStyle(fontWeight: FontWeight.bold)),
                  Wrap(
                    spacing: 10,
                    children: [
                      ChoiceChip(
                        label: const Text('Saran'),
                        selected: _jenis == 'Saran',
                        onSelected: (_) => setState(() => _jenis = 'Saran'),
                        selectedColor: Colors.green,
                      ),
                      ChoiceChip(
                        label: const Text('Keluhan'),
                        selected: _jenis == 'Keluhan',
                        onSelected: (_) => setState(() => _jenis = 'Keluhan'),
                        selectedColor: Colors.redAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Pesan tambahan
                  TextFormField(
                    controller: _pesanController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Pesan Tambahan (opsional)',
                      prefixIcon: Icon(Icons.message_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Persetujuan
                  SwitchListTile(
                    title: const Text('Setuju Syarat & Ketentuan'),
                    value: _setuju,
                    onChanged: (v) => setState(() => _setuju = v),
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton.icon(
                    onPressed: _trySave,
                    icon: const Icon(Icons.save),
                    label: const Text('Simpan Feedback'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}