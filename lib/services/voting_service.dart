import 'dart:typed_data';

import '../models/calon_kepala_desa.dart';
import '../models/pemilih.dart';

class VotingService {
  final List<Pemilih> pemilihList = [];
  final List<CalonKepalaDesa> calonList = [];

  void tambahPemilih({
    required String nama,
    required String nik,
  }) {
    if (nama.trim().isEmpty) {
      throw Exception('Nama pemilih tidak boleh kosong');
    }

    if (nik.trim().isEmpty) {
      throw Exception('NIK pemilih tidak boleh kosong');
    }

    final nikSudahAda = pemilihList.any(
      (pemilih) => pemilih.nik == nik.trim(),
    );

    if (nikSudahAda) {
      throw Exception('NIK sudah terdaftar');
    }

    final id = 'P${pemilihList.length + 1}';

    pemilihList.add(
      Pemilih(
        id: id,
        nama: nama.trim(),
        nik: nik.trim(),
      ),
    );
  }

  void tambahCalon({
    required String nama,
    required String nomorUrut,
    required String visiMisi,
    String? fotoAsset,
    Uint8List? fotoBytes,
  }) {
    if (nama.trim().isEmpty) {
      throw Exception('Nama calon tidak boleh kosong');
    }

    if (nomorUrut.trim().isEmpty) {
      throw Exception('Nomor urut tidak boleh kosong');
    }

    final nomorSudahAda = calonList.any(
      (calon) => calon.nomorUrut == nomorUrut.trim(),
    );

    if (nomorSudahAda) {
      throw Exception('Nomor urut sudah digunakan');
    }

    final id = 'C${calonList.length + 1}';

    calonList.add(
      CalonKepalaDesa(
        id: id,
        nama: nama.trim(),
        nomorUrut: nomorUrut.trim(),
        visiMisi: visiMisi.trim().isEmpty
            ? 'Membangun desa yang maju, aman, transparan, dan sejahtera.'
            : visiMisi.trim(),
        fotoAsset: fotoAsset,
        fotoBytes: fotoBytes,
      ),
    );
  }

  bool voting({
    required String pemilihId,
    required String calonId,
  }) {
    final pemilih = pemilihList.firstWhere(
      (pemilih) => pemilih.id == pemilihId,
      orElse: () => throw Exception('Pemilih tidak ditemukan'),
    );

    final calon = calonList.firstWhere(
      (calon) => calon.id == calonId,
      orElse: () => throw Exception('Calon kepala desa tidak ditemukan'),
    );

    if (pemilih.sudahMemilih) {
      return false;
    }

    calon.jumlahSuara++;
    pemilih.sudahMemilih = true;
    return true;
  }

  Pemilih? cariPemilihByNik(String nik) {
    for (final pemilih in pemilihList) {
      if (pemilih.nik == nik.trim()) {
        return pemilih;
      }
    }
    return null;
  }

  List<CalonKepalaDesa> hitungHasil() {
    final hasil = List<CalonKepalaDesa>.from(calonList);
    hasil.sort((a, b) => b.jumlahSuara.compareTo(a.jumlahSuara));
    return hasil;
  }

  int totalSuara() {
    return calonList.fold(0, (total, calon) => total + calon.jumlahSuara);
  }

  int jumlahPemilihSudahMemilih() {
    return pemilihList.where((pemilih) => pemilih.sudahMemilih).length;
  }

  int jumlahPemilihBelumMemilih() {
    return pemilihList.where((pemilih) => !pemilih.sudahMemilih).length;
  }
}
