class Pemilih {
  final String id;
  final String nama;
  final String nik;
  bool sudahMemilih;

  Pemilih({
    required this.id,
    required this.nama,
    required this.nik,
    this.sudahMemilih = false,
  });
}
