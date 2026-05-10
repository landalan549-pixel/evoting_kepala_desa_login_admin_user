import 'package:flutter_test/flutter_test.dart';
import 'package:evoting_kepala_desa/services/voting_service.dart';

void main() {
  test(
    'Integration Test E-Voting Kepala Desa: PASS untuk input pemilih, voting, dan hasil akhir',
    () {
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

      final vote1 = service.voting(pemilihId: 'P1', calonId: 'C1');
      final vote2 = service.voting(pemilihId: 'P2', calonId: 'C2');

      final hasil = service.hitungHasil();

      expect(vote1, true);
      expect(vote2, true);
      expect(service.totalSuara(), 2);
      expect(hasil.length, 2);

      print('Integration Test E-Voting Kepala Desa: PASS');
    },
  );
}
