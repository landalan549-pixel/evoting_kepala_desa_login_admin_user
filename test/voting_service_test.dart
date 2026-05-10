import 'package:flutter_test/flutter_test.dart';
import 'package:evoting_kepala_desa/services/voting_service.dart';

void main() {
  group('Unit Test E-Voting Pemilihan Kepala Desa', () {
    test('Unit Test Voting: PASS jika pemilih berhasil memilih satu kali', () {
      final service = VotingService();

      service.tambahPemilih(nama: 'Ahmad', nik: '3201010101010001');

      service.tambahCalon(
        nama: 'Arya Kusuma',
        nomorUrut: '1',
        visiMisi: 'Desa maju',
        fotoAsset: 'assets/images/arya_kusuma.jpg',
      );

      final hasilVoting = service.voting(pemilihId: 'P1', calonId: 'C1');

      expect(hasilVoting, true);
      expect(service.calonList.first.jumlahSuara, 1);

      print('Unit Test Voting: PASS');
    });

    test('Unit Test Voting Duplikasi: PASS jika suara kedua ditolak', () {
      final service = VotingService();

      service.tambahPemilih(nama: 'Ahmad', nik: '3201010101010001');

      service.tambahCalon(
        nama: 'Arya Kusuma',
        nomorUrut: '1',
        visiMisi: 'Desa maju',
        fotoAsset: 'assets/images/arya_kusuma.jpg',
      );

      service.tambahCalon(
        nama: 'Merlanda',
        nomorUrut: '2',
        visiMisi: 'Desa sejahtera',
        fotoAsset: 'assets/images/merlanda.jpg',
      );

      final votingPertama = service.voting(pemilihId: 'P1', calonId: 'C1');
      final votingKedua = service.voting(pemilihId: 'P1', calonId: 'C2');

      expect(votingPertama, true);
      expect(votingKedua, false);
      expect(service.totalSuara(), 1);

      print('Unit Test Voting Duplikasi: PASS');
    });

    test('Unit Test Hitung Suara: PASS jika hasil suara benar', () {
      final service = VotingService();

      service.tambahPemilih(nama: 'Ahmad', nik: '3201010101010001');
      service.tambahPemilih(nama: 'Siti', nik: '3201010101010002');

      service.tambahCalon(
        nama: 'Arya Kusuma',
        nomorUrut: '1',
        visiMisi: 'Desa maju',
        fotoAsset: 'assets/images/arya_kusuma.jpg',
      );

      service.tambahCalon(
        nama: 'Merlanda',
        nomorUrut: '2',
        visiMisi: 'Desa sejahtera',
        fotoAsset: 'assets/images/merlanda.jpg',
      );

      service.voting(pemilihId: 'P1', calonId: 'C2');
      service.voting(pemilihId: 'P2', calonId: 'C2');

      final hasil = service.hitungHasil();

      expect(hasil.first.nama, 'Merlanda');
      expect(hasil.first.jumlahSuara, 2);
      expect(service.totalSuara(), 2);

      print('Unit Test Hitung Suara: PASS');
    });
  });
}
