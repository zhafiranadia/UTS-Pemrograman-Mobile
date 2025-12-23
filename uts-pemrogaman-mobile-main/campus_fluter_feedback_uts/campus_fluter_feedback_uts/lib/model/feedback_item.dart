class FeedbackItem {
  final String name;
  final String nim;
  final String fakultas;
  final String programStudi;
  final String semester;
  final String tahunAngkatan;
  final List<String> fasilitas;
  final double nilai;
  final String jenis;
  final String pesan;
  final bool setuju;

  FeedbackItem({
    required this.name,
    required this.nim,
    required this.fakultas,
    required this.programStudi,
    required this.semester,
    required this.tahunAngkatan,
    required this.fasilitas,
    required this.nilai,
    required this.jenis,
    required this.pesan,
    required this.setuju,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'nim': nim,
    'fakultas': fakultas,
    'programStudi': programStudi,
    'semester': semester,
    'tahunAngkatan': tahunAngkatan,
    'fasilitas': fasilitas,
    'nilai': nilai,
    'jenis': jenis,
    'pesan': pesan,
    'setuju': setuju,
  };

  factory FeedbackItem.fromJson(Map<String, dynamic> json) => FeedbackItem(
    name: json['name'] ?? '',
    nim: json['nim'] ?? '',
    fakultas: json['fakultas'] ?? '',
    programStudi: json['programStudi'] ?? '-',
    semester: json['semester'] ?? '-',
    tahunAngkatan: json['tahunAngkatan'] ?? '-',
    fasilitas: List<String>.from(json['fasilitas'] ?? []),
    nilai: (json['nilai'] as num?)?.toDouble() ?? 0.0,
    jenis: json['jenis'] ?? '',
    pesan: json['pesan'] ?? '',
    setuju: json['setuju'] ?? false,
  );
}