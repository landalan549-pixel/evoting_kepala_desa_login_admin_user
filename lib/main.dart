import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'models/calon_kepala_desa.dart';
import 'models/pemilih.dart';
import 'services/voting_service.dart';

void main() {
  runApp(const EVotingKepalaDesaApp());
}

enum UserRole {
  admin,
  user,
}

class EVotingKepalaDesaApp extends StatelessWidget {
  const EVotingKepalaDesaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'E-Voting Kepala Desa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF020617),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF38BDF8),
          brightness: Brightness.dark,
        ),
      ),
      home: const AppShell(),
    );
  }
}

enum MenuTab {
  dashboard,
  pemilih,
  calon,
  voting,
  hasil,
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final VotingService service = VotingService();

  UserRole? currentRole;
  Pemilih? currentPemilih;

  @override
  void initState() {
    super.initState();

    service.tambahPemilih(nama: 'Ahmad Saputra', nik: '3201010101010001');
    service.tambahPemilih(nama: 'Siti Aminah', nik: '3201010101010002');
    service.tambahPemilih(nama: 'Budi Santoso', nik: '3201010101010003');
    service.tambahPemilih(nama: 'Dewi Lestari', nik: '3201010101010004');
    service.tambahPemilih(nama: 'Rudi Hartono', nik: '3201010101010005');

    service.tambahCalon(
      nama: 'Arya Kusuma',
      nomorUrut: '1',
      visiMisi:
          'Membangun desa yang modern, transparan, maju dalam pelayanan, dan mendukung ekonomi warga.',
      fotoAsset: 'assets/images/arya_kusuma.jpg',
    );

    service.tambahCalon(
      nama: 'Merlanda',
      nomorUrut: '2',
      visiMisi:
          'Mewujudkan desa yang aman, bersih, sejahtera, serta meningkatkan fasilitas dan kegiatan masyarakat.',
      fotoAsset: 'assets/images/merlanda.jpg',
    );
  }

  void loginAsAdmin() {
    setState(() {
      currentRole = UserRole.admin;
      currentPemilih = null;
    });
  }

  void loginAsUser(Pemilih pemilih) {
    setState(() {
      currentRole = UserRole.user;
      currentPemilih = pemilih;
    });
  }

  void logout() {
    setState(() {
      currentRole = null;
      currentPemilih = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (currentRole == null) {
      return LoginPage(
        service: service,
        onAdminLogin: loginAsAdmin,
        onUserLogin: loginAsUser,
      );
    }

    return HomePage(
      service: service,
      role: currentRole!,
      currentPemilih: currentPemilih,
      onLogout: logout,
    );
  }
}

class LoginPage extends StatefulWidget {
  final VotingService service;
  final VoidCallback onAdminLogin;
  final void Function(Pemilih pemilih) onUserLogin;

  const LoginPage({
    super.key,
    required this.service,
    required this.onAdminLogin,
    required this.onUserLogin,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nikController = TextEditingController();

  bool loginAdmin = true;

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    nikController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFFDC2626),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  void prosesLogin() {
    if (loginAdmin) {
      if (usernameController.text.trim() == 'admin' &&
          passwordController.text.trim() == 'admin123') {
        widget.onAdminLogin();
      } else {
        showMessage('Username atau password admin salah');
      }
    } else {
      final pemilih = widget.service.cariPemilihByNik(nikController.text);

      if (pemilih == null) {
        showMessage('NIK tidak ditemukan. Hubungi admin.');
      } else {
        widget.onUserLogin(pemilih);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 850;

    return Scaffold(
      body: SizedBox.expand(
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.2,
              colors: [
                Color(0xFF0E7490),
                Color(0xFF0F172A),
                Color(0xFF020617),
              ],
            ),
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: wide
                    ? Row(
                        children: [
                          Expanded(child: loginHero()),
                          const SizedBox(width: 24),
                          SizedBox(width: 430, child: loginCard()),
                        ],
                      )
                    : Column(
                        children: [
                          loginHero(),
                          const SizedBox(height: 20),
                          loginCard(),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget loginHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: darkCard(),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.account_balance_rounded, size: 64, color: Color(0xFF67E8F9)),
          SizedBox(height: 20),
          Text(
            'E-Voting Kepala Desa',
            style: TextStyle(
              fontSize: 38,
              height: 1.1,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Sistem voting digital dengan role Admin dan User. Admin mengelola data, User melakukan pemilihan kepala desa.',
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 22),
          Text(
            'Akun Admin:\\nUsername: admin\\nPassword: admin123\\n\\nLogin User:\\nGunakan NIK pemilih yang sudah didaftarkan admin.',
            style: TextStyle(
              color: Color(0xFF67E8F9),
              height: 1.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget loginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: darkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Login Aplikasi',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: roleButton(
                    title: 'Admin',
                    active: loginAdmin,
                    onTap: () {
                      setState(() => loginAdmin = true);
                    },
                  ),
                ),
                Expanded(
                  child: roleButton(
                    title: 'User',
                    active: !loginAdmin,
                    onTap: () {
                      setState(() => loginAdmin = false);
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          if (loginAdmin) ...[
            inputField(
              controller: usernameController,
              label: 'Username admin',
              icon: Icons.admin_panel_settings_rounded,
            ),
            const SizedBox(height: 12),
            inputField(
              controller: passwordController,
              label: 'Password admin',
              icon: Icons.lock_rounded,
              obscure: true,
            ),
          ] else ...[
            inputField(
              controller: nikController,
              label: 'Masukkan NIK pemilih',
              icon: Icons.credit_card_rounded,
            ),
          ],

          const SizedBox(height: 18),
          primaryButton(
            label: loginAdmin ? 'Login sebagai Admin' : 'Login sebagai User',
            icon: Icons.login_rounded,
            onPressed: prosesLogin,
          ),
        ],
      ),
    );
  }

  Widget roleButton({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [
                    Color(0xFF2563EB),
                    Color(0xFF06B6D4),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: active ? Colors.white : const Color(0xFF94A3B8),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final VotingService service;
  final UserRole role;
  final Pemilih? currentPemilih;
  final VoidCallback onLogout;

  const HomePage({
    super.key,
    required this.service,
    required this.role,
    required this.currentPemilih,
    required this.onLogout,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController namaPemilihController = TextEditingController();
  final TextEditingController nikController = TextEditingController();
  final TextEditingController namaCalonController = TextEditingController();
  final TextEditingController nomorUrutController = TextEditingController();
  final TextEditingController visiMisiController = TextEditingController();

  MenuTab selectedTab = MenuTab.dashboard;

  String? selectedPemilihId;
  String? selectedCalonId;
  String selectedFotoAsset = 'assets/images/arya_kusuma.jpg';

  Uint8List? uploadedFotoBytes;
  String? uploadedFotoName;

  bool get isAdmin => widget.role == UserRole.admin;
  bool get isUser => widget.role == UserRole.user;

  @override
  void initState() {
    super.initState();

    if (isUser) {
      selectedTab = MenuTab.voting;
      selectedPemilihId = widget.currentPemilih?.id;
    }
  }

  @override
  void dispose() {
    namaPemilihController.dispose();
    nikController.dispose();
    namaCalonController.dispose();
    nomorUrutController.dispose();
    visiMisiController.dispose();
    super.dispose();
  }

  Future<void> pilihFotoCalon() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      setState(() {
        uploadedFotoBytes = result.files.single.bytes;
        uploadedFotoName = result.files.single.name;
      });
    }
  }

  void showMessage(String message, {bool success = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            success ? const Color(0xFF059669) : const Color(0xFFDC2626),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }

  void tambahPemilih() {
    try {
      setState(() {
        widget.service.tambahPemilih(
          nama: namaPemilihController.text,
          nik: nikController.text,
        );
        namaPemilihController.clear();
        nikController.clear();
      });

      showMessage('Data pemilih berhasil ditambahkan');
    } catch (e) {
      showMessage(e.toString().replaceAll('Exception: ', ''), success: false);
    }
  }

  void tambahCalon() {
    try {
      setState(() {
        widget.service.tambahCalon(
          nama: namaCalonController.text,
          nomorUrut: nomorUrutController.text,
          visiMisi: visiMisiController.text,
          fotoAsset: uploadedFotoBytes == null ? selectedFotoAsset : null,
          fotoBytes: uploadedFotoBytes,
        );

        namaCalonController.clear();
        nomorUrutController.clear();
        visiMisiController.clear();
        selectedFotoAsset = 'assets/images/arya_kusuma.jpg';
        uploadedFotoBytes = null;
        uploadedFotoName = null;
      });

      showMessage('Calon kepala desa berhasil ditambahkan');
    } catch (e) {
      showMessage(e.toString().replaceAll('Exception: ', ''), success: false);
    }
  }

  void prosesVoting() {
    if (isUser) {
      selectedPemilihId = widget.currentPemilih?.id;
    }

    if (selectedPemilihId == null || selectedCalonId == null) {
      showMessage(
        'Pilih pemilih dan calon kepala desa terlebih dahulu',
        success: false,
      );
      return;
    }

    final berhasil = widget.service.voting(
      pemilihId: selectedPemilihId!,
      calonId: selectedCalonId!,
    );

    setState(() {
      if (isAdmin) {
        selectedPemilihId = null;
      }
      selectedCalonId = null;
    });

    if (berhasil) {
      showMessage('Voting berhasil. Suara sudah tersimpan.');
    } else {
      showMessage(
        'Voting gagal. Pemilih sudah pernah memilih.',
        success: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      body: SizedBox.expand(
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1.2,
              colors: [
                Color(0xFF075985),
                Color(0xFF0F172A),
                Color(0xFF020617),
              ],
            ),
          ),
          child: SafeArea(
            child: SizedBox.expand(
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        sidebar(),
                        Expanded(child: pageContent()),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        mobileHeader(),
                        Expanded(child: pageContent()),
                        bottomNavigation(),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget sidebar() {
    return Container(
      width: 300,
      margin: const EdgeInsets.all(18),
      padding: const EdgeInsets.all(22),
      decoration: darkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              logo(),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'E-Voting\\nKepala Desa',
                  style: TextStyle(
                    fontSize: 23,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          roleBadge(),
          const SizedBox(height: 22),
          menuItem(MenuTab.dashboard, Icons.dashboard_rounded, 'Dashboard'),
          if (isAdmin)
            menuItem(MenuTab.pemilih, Icons.groups_rounded, 'Data Pemilih'),
          if (isAdmin)
            menuItem(MenuTab.calon, Icons.badge_rounded, 'Calon Kades'),
          menuItem(MenuTab.voting, Icons.how_to_vote_rounded, 'Voting'),
          if (isAdmin)
            menuItem(MenuTab.hasil, Icons.bar_chart_rounded, 'Hasil Suara'),
          const Spacer(),
          primaryButton(
            label: 'Logout',
            icon: Icons.logout_rounded,
            onPressed: widget.onLogout,
          ),
        ],
      ),
    );
  }

  Widget mobileHeader() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      padding: const EdgeInsets.all(14),
      decoration: darkCard(),
      child: Row(
        children: [
          logo(),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isAdmin ? 'Admin E-Voting' : 'User Voting',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          IconButton(
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_rounded),
          )
        ],
      ),
    );
  }

  Widget bottomNavigation() {
    final tabs = <Widget>[
      bottomNavItem(MenuTab.dashboard, Icons.dashboard_rounded),
      if (isAdmin) bottomNavItem(MenuTab.pemilih, Icons.groups_rounded),
      if (isAdmin) bottomNavItem(MenuTab.calon, Icons.badge_rounded),
      bottomNavItem(MenuTab.voting, Icons.how_to_vote_rounded),
      if (isAdmin) bottomNavItem(MenuTab.hasil, Icons.bar_chart_rounded),
    ];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(10),
      decoration: darkCard(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: tabs,
      ),
    );
  }

  Widget bottomNavItem(MenuTab tab, IconData icon) {
    final bool active = selectedTab == tab;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        setState(() {
          selectedTab = tab;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: active
              ? const LinearGradient(
                  colors: [
                    Color(0xFF38BDF8),
                    Color(0xFF14B8A6),
                  ],
                )
              : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(
          icon,
          color: active ? Colors.white : const Color(0xFF94A3B8),
        ),
      ),
    );
  }

  Widget menuItem(MenuTab tab, IconData icon, String title) {
    final bool active = selectedTab == tab;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          setState(() {
            selectedTab = tab;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [
                      Color(0xFF2563EB),
                      Color(0xFF06B6D4),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(18),
            border: active
                ? null
                : Border.all(color: const Color(0xFF334155).withOpacity(0.6)),
          ),
          child: Row(
            children: [
              Icon(icon, color: active ? Colors.white : const Color(0xFFCBD5E1)),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  color: active ? Colors.white : const Color(0xFFCBD5E1),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget pageContent() {
    Widget page;

    switch (selectedTab) {
      case MenuTab.dashboard:
        page = dashboardPage();
        break;
      case MenuTab.pemilih:
        page = isAdmin ? pemilihPage() : votingPage();
        break;
      case MenuTab.calon:
        page = isAdmin ? calonPage() : votingPage();
        break;
      case MenuTab.voting:
        page = votingPage();
        break;
      case MenuTab.hasil:
        page = isAdmin ? hasilPage() : votingPage();
        break;
    }

    return SizedBox.expand(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: SingleChildScrollView(
          key: ValueKey('$selectedTab-${widget.role}'),
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: page,
          ),
        ),
      ),
    );
  }

  Widget dashboardPage() {
    final totalPemilih = widget.service.pemilihList.length;
    final sudahMemilih = widget.service.jumlahPemilihSudahMemilih();
    final belumMemilih = widget.service.jumlahPemilihBelumMemilih();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pageTitle(
          isAdmin ? 'Dashboard Admin' : 'Dashboard User',
          isAdmin
              ? 'Admin dapat mengelola pemilih, calon kepala desa, voting, dan hasil suara.'
              : 'Silakan pilih calon kepala desa pilihan Anda.',
        ),
        const SizedBox(height: 22),

        if (isAdmin)
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              statCard('Total Pemilih', '$totalPemilih', Icons.groups_rounded),
              statCard('Sudah Memilih', '$sudahMemilih', Icons.verified_rounded),
              statCard('Belum Memilih', '$belumMemilih', Icons.pending_actions_rounded),
              statCard('Total Suara', '${widget.service.totalSuara()}', Icons.how_to_vote_rounded),
            ],
          ),

        if (isUser)
          userInfoCard(),

        const SizedBox(height: 24),
        heroBanner(),
        const SizedBox(height: 24),
        sectionTitle('Calon Kepala Desa'),
        const SizedBox(height: 14),
        calonGrid(widget.service.calonList),
      ],
    );
  }

  Widget pemilihPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pageTitle('Data Pemilih', 'Admin dapat menambahkan calon pemilih.'),
        const SizedBox(height: 18),
        formCard(
          title: 'Tambah Calon Pemilih',
          children: [
            inputField(
              controller: namaPemilihController,
              label: 'Nama pemilih',
              icon: Icons.person_add_rounded,
            ),
            const SizedBox(height: 12),
            inputField(
              controller: nikController,
              label: 'NIK pemilih',
              icon: Icons.credit_card_rounded,
            ),
            const SizedBox(height: 14),
            primaryButton(
              label: 'Tambah Pemilih',
              icon: Icons.add_rounded,
              onPressed: tambahPemilih,
            ),
          ],
        ),
        const SizedBox(height: 22),
        listCard(
          title: 'Daftar Pemilih',
          children: widget.service.pemilihList.map(pemilihTile).toList(),
        ),
      ],
    );
  }

  Widget calonPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pageTitle(
          'Calon Kepala Desa',
          'Admin dapat menambahkan calon kepala desa dan upload foto.',
        ),
        const SizedBox(height: 18),
        formCard(
          title: 'Tambah Calon Kepala Desa',
          children: [
            inputField(
              controller: namaCalonController,
              label: 'Nama calon kepala desa',
              icon: Icons.badge_rounded,
            ),
            const SizedBox(height: 12),
            inputField(
              controller: nomorUrutController,
              label: 'Nomor urut',
              icon: Icons.format_list_numbered_rounded,
            ),
            const SizedBox(height: 12),
            inputField(
              controller: visiMisiController,
              label: 'Visi misi',
              icon: Icons.lightbulb_rounded,
            ),
            const SizedBox(height: 12),
            dropdownFotoCalon(),
            const SizedBox(height: 12),
            if (uploadedFotoBytes != null)
              Container(
                width: double.infinity,
                height: 220,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: const Color(0xFF0F172A),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.memory(
                    uploadedFotoBytes!,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: pilihFotoCalon,
              icon: const Icon(Icons.upload_file_rounded),
              label: Text(uploadedFotoName ?? 'Upload Foto dari Komputer'),
            ),
            const SizedBox(height: 14),
            primaryButton(
              label: 'Tambah Calon',
              icon: Icons.add_rounded,
              onPressed: tambahCalon,
            ),
          ],
        ),
        const SizedBox(height: 22),
        sectionTitle('Daftar Calon'),
        const SizedBox(height: 14),
        calonGrid(widget.service.calonList),
      ],
    );
  }

  Widget votingPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pageTitle(
          'Proses Voting',
          isUser
              ? 'Anda login sebagai ${widget.currentPemilih?.nama}. Pilih calon kepala desa.'
              : 'Admin dapat membantu proses voting untuk pemilih.',
        ),
        const SizedBox(height: 18),
        formCard(
          title: 'Form Voting',
          children: [
            if (isAdmin) dropdownPemilih() else userInfoCard(),
            const SizedBox(height: 12),
            dropdownCalon(),
            const SizedBox(height: 16),
            primaryButton(
              label: 'Kirim Suara',
              icon: Icons.how_to_vote_rounded,
              onPressed: prosesVoting,
            ),
          ],
        ),
        const SizedBox(height: 22),
        sectionTitle('Pilih Calon Kepala Desa'),
        const SizedBox(height: 14),
        calonGrid(widget.service.calonList),
      ],
    );
  }

  Widget hasilPage() {
    final hasil = widget.service.hitungHasil();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pageTitle('Hasil Suara', 'Admin dapat melihat ranking hasil pemilihan.'),
        const SizedBox(height: 18),
        calonGrid(hasil, showRanking: true),
      ],
    );
  }

  Widget roleBadge() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Text(
        isAdmin
            ? 'Login sebagai ADMIN'
            : 'Login sebagai USER\\n${widget.currentPemilih?.nama ?? ""}',
        style: const TextStyle(
          color: Color(0xFF67E8F9),
          fontWeight: FontWeight.w900,
          height: 1.4,
        ),
      ),
    );
  }

  Widget userInfoCard() {
    final pemilih = widget.currentPemilih;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF38BDF8).withOpacity(0.14),
            child: const Icon(Icons.person_rounded, color: Color(0xFF38BDF8)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${pemilih?.nama ?? "-"}\\nNIK: ${pemilih?.nik ?? "-"}\\nStatus: ${pemilih?.sudahMemilih == true ? "Sudah memilih" : "Belum memilih"}',
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget heroBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(MediaQuery.of(context).size.width < 420 ? 20 : 30),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0F172A),
            Color(0xFF0E7490),
            Color(0xFF115E59),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0xFF38BDF8).withOpacity(0.35)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.account_balance_rounded, color: Color(0xFF67E8F9), size: 56),
          SizedBox(height: 18),
          Text(
            'Pemilihan Kepala Desa Digital',
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Admin mengelola data, User melakukan voting. Sistem mencegah duplikasi suara.',
            style: TextStyle(
              color: Color(0xFFCBD5E1),
              height: 1.5,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget calonGrid(List<CalonKepalaDesa> calonList, {bool showRanking = false}) {
    if (calonList.isEmpty) {
      return emptyBox('Belum ada calon kepala desa.');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 850;

        return GridView.builder(
          itemCount: calonList.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWide ? 2 : 1,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: isWide ? 0.72 : 0.58,
          ),
          itemBuilder: (context, index) {
            return calonCard(
              calonList[index],
              ranking: showRanking ? index + 1 : null,
            );
          },
        );
      },
    );
  }

  Widget calonCard(CalonKepalaDesa calon, {int? ranking}) {
    return Container(
      decoration: darkCard(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 8,
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF1E3A8A),
                    Color(0xFF0F172A),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 0),
                      child: calon.fotoBytes != null
                          ? Image.memory(
                              calon.fotoBytes!,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomCenter,
                            )
                          : Image.asset(
                              calon.fotoAsset ?? 'assets/images/arya_kusuma.jpg',
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomCenter,
                            ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: labelBadge('No. ${calon.nomorUrut}', const Color(0xFF0F172A)),
                  ),
                  if (ranking != null)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: labelBadge('Ranking #$ranking', const Color(0xFFF59E0B)),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: const BoxDecoration(color: Color(0xFF0F172A)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    calon.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Text(
                      calon.visiMisi,
                      overflow: TextOverflow.fade,
                      style: const TextStyle(
                        color: Color(0xFFCBD5E1),
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: suaraBadge(calon.jumlahSuara)),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            selectedTab = MenuTab.voting;
                            selectedCalonId = calon.id;
                          });
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFF06B6D4),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.how_to_vote_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget labelBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.88),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget suaraBadge(int jumlahSuara) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF2563EB),
            Color(0xFF06B6D4),
          ],
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        'Suara: $jumlahSuara',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget pemilihTile(Pemilih pemilih) {
    final bool sudah = pemilih.sudahMemilih;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: sudah
                ? const Color(0xFF10B981).withOpacity(0.15)
                : const Color(0xFFF59E0B).withOpacity(0.15),
            child: Icon(
              sudah ? Icons.check_rounded : Icons.schedule_rounded,
              color: sudah ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pemilih.nama,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'NIK: ${pemilih.nik}',
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: sudah
                  ? const Color(0xFF10B981).withOpacity(0.15)
                  : const Color(0xFFF59E0B).withOpacity(0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              sudah ? 'Sudah memilih' : 'Belum memilih',
              style: TextStyle(
                color: sudah ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget dropdownFotoCalon() {
    return DropdownButtonFormField<String>(
      value: selectedFotoAsset,
      decoration: inputDecoration(
        label: 'Pilih foto bawaan atau upload foto',
        icon: Icons.image_rounded,
      ),
      dropdownColor: const Color(0xFF1E293B),
      items: const [
        DropdownMenuItem(
          value: 'assets/images/arya_kusuma.jpg',
          child: Text('Foto Arya Kusuma'),
        ),
        DropdownMenuItem(
          value: 'assets/images/merlanda.jpg',
          child: Text('Foto Merlanda'),
        ),
      ],
      onChanged: (value) {
        setState(() {
          selectedFotoAsset = value ?? 'assets/images/arya_kusuma.jpg';
          uploadedFotoBytes = null;
          uploadedFotoName = null;
        });
      },
    );
  }

  Widget dropdownPemilih() {
    return DropdownButtonFormField<String>(
      value: selectedPemilihId,
      decoration: inputDecoration(
        label: 'Pilih pemilih',
        icon: Icons.person_rounded,
      ),
      dropdownColor: const Color(0xFF1E293B),
      items: widget.service.pemilihList.map((pemilih) {
        return DropdownMenuItem(
          value: pemilih.id,
          enabled: !pemilih.sudahMemilih,
          child: Text(
            '${pemilih.nama} ${pemilih.sudahMemilih ? "(sudah memilih)" : ""}',
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedPemilihId = value;
        });
      },
    );
  }

  Widget dropdownCalon() {
    return DropdownButtonFormField<String>(
      value: selectedCalonId,
      decoration: inputDecoration(
        label: 'Pilih calon kepala desa',
        icon: Icons.badge_rounded,
      ),
      dropdownColor: const Color(0xFF1E293B),
      items: widget.service.calonList.map((calon) {
        return DropdownMenuItem(
          value: calon.id,
          child: Text('No. ${calon.nomorUrut} - ${calon.nama}'),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          selectedCalonId = value;
        });
      },
    );
  }

  Widget pageTitle(String title, String subtitle) {
    final bool small = MediaQuery.of(context).size.width < 420;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: small ? 24 : 34,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget statCard(String title, String value, IconData icon) {
    return Container(
      width: 225,
      padding: const EdgeInsets.all(20),
      decoration: darkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF38BDF8).withOpacity(0.14),
            child: Icon(icon, color: const Color(0xFF38BDF8)),
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget formCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: darkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(title),
          const SizedBox(height: 15),
          ...children,
        ],
      ),
    );
  }

  Widget listCard({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: darkCard(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle(title),
          const SizedBox(height: 15),
          if (children.isEmpty) emptyBox('Data masih kosong.') else ...children,
        ],
      ),
    );
  }

  Widget emptyBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: Colors.white,
      ),
    );
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscure = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: inputDecoration(label: label, icon: icon),
    );
  }

  Widget primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF06B6D4),
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget logo() {
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2563EB), Color(0xFF06B6D4), Color(0xFF14B8A6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Icon(
        Icons.how_to_vote_rounded,
        color: Colors.white,
        size: 32,
      ),
    );
  }
}

InputDecoration inputDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xFF94A3B8)),
    prefixIcon: Icon(icon, color: const Color(0xFF38BDF8)),
    filled: true,
    fillColor: const Color(0xFF1E293B),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: Color(0xFF334155)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: const BorderSide(color: Color(0xFF38BDF8), width: 2),
    ),
  );
}

Widget primaryButton({
  required String label,
  required IconData icon,
  required VoidCallback onPressed,
}) {
  return SizedBox(
    width: double.infinity,
    height: 54,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF06B6D4),
        foregroundColor: Colors.white,
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 0,
      ),
    ),
  );
}

Widget inputField({
  required TextEditingController controller,
  required String label,
  required IconData icon,
  bool obscure = false,
}) {
  return TextField(
    controller: controller,
    obscureText: obscure,
    style: const TextStyle(color: Colors.white),
    decoration: inputDecoration(label: label, icon: icon),
  );
}

BoxDecoration darkCard() {
  return BoxDecoration(
    color: const Color(0xFF0F172A).withOpacity(0.90),
    borderRadius: BorderRadius.circular(30),
    border: Border.all(color: const Color(0xFF334155).withOpacity(0.85)),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.28),
        blurRadius: 30,
        offset: const Offset(0, 18),
      ),
    ],
  );
}
