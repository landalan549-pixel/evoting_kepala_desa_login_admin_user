import 'dart:typed_data';

class CalonKepalaDesa {
  final String id;
  final String nama;
  final String nomorUrut;
  final String visiMisi;
  final String? fotoAsset;
  final Uint8List? fotoBytes;
  int jumlahSuara;

  CalonKepalaDesa({
    required this.id,
    required this.nama,
    required this.nomorUrut,
    required this.visiMisi,
    this.fotoAsset,
    this.fotoBytes,
    this.jumlahSuara = 0,
  });
}
