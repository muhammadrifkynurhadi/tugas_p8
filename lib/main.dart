import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simpan Nama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF5B5BD6),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _keyNama = 'nama_pengguna';

  final TextEditingController _controller = TextEditingController();
  String? _namaTersimpan;
  bool _isLoading = true;
  bool _storageError = false;

  @override
  void initState() {
    super.initState();
    _muatNama();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Membaca nama saat aplikasi dibuka.
  // try/catch/finally memastikan loading SELALU berhenti.
  Future<void> _muatNama() async {
    try {
      final prefs = await SharedPreferences.getInstance().timeout(
        const Duration(seconds: 5),
      );
      _namaTersimpan = prefs.getString(_keyNama);
    } catch (e) {
      debugPrint('Gagal memuat SharedPreferences: $e');
      _storageError = true;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _simpanNama() async {
    final nama = _controller.text.trim();

    if (nama.isEmpty) {
      _tampilkanPesan('Nama tidak boleh kosong', isError: true);
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyNama, nama);
      _storageError = false;
    } catch (e) {
      debugPrint('Gagal menyimpan: $e');
      _storageError = true;
    }

    if (!mounted) return;
    setState(() => _namaTersimpan = nama);
    _controller.clear();
    FocusManager.instance.primaryFocus?.unfocus();

    _tampilkanPesan(
      _storageError
          ? 'Penyimpanan bermasalah, nama hanya tersimpan sementara'
          : 'Nama berhasil disimpan',
      isError: _storageError,
    );
  }

  Future<void> _hapusNama() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyNama);
    } catch (e) {
      debugPrint('Gagal menghapus: $e');
    }
    if (!mounted) return;
    setState(() => _namaTersimpan = null);
    _tampilkanPesan('Nama dihapus');
  }

  void _tampilkanPesan(String pesan, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(pesan),
          behavior: SnackBarBehavior.floating,
          backgroundColor: isError ? Colors.red.shade600 : null,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  String _sapaan() {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat pagi';
    if (jam < 15) return 'Selamat siang';
    if (jam < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primary, scheme.tertiary],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: _buildCard(scheme),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard(ColorScheme scheme) {
    final adaNama = _namaTersimpan != null;

    return Card(
      elevation: 8,
      shadowColor: Colors.black38,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Avatar
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: CircleAvatar(
                  key: ValueKey(_namaTersimpan),
                  radius: 44,
                  backgroundColor: scheme.primaryContainer,
                  child: adaNama
                      ? Text(
                          _namaTersimpan![0].toUpperCase(),
                          style: TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: scheme.onPrimaryContainer,
                          ),
                        )
                      : Icon(
                          Icons.person_outline,
                          size: 44,
                          color: scheme.onPrimaryContainer,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Teks sapaan
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Column(
                key: ValueKey(_namaTersimpan),
                children: [
                  Text(
                    adaNama ? _sapaan() : 'Selamat datang',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    adaNama ? _namaTersimpan! : 'Belum ada nama tersimpan',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Input nama
            TextField(
              controller: _controller,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              onSubmitted: (_) => _simpanNama(),
              decoration: InputDecoration(
                labelText: 'Masukkan nama',
                hintText: 'Contoh: Budi Santoso',
                prefixIcon: const Icon(Icons.badge_outlined),
                filled: true,
                fillColor: scheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: scheme.primary, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol simpan
            FilledButton.icon(
              onPressed: _simpanNama,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Simpan Nama'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            // Tombol hapus
            if (adaNama) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _hapusNama,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Nama'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: scheme.error,
                  side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],

            // Peringatan jika penyimpanan bermasalah
            if (_storageError) ...[
              const SizedBox(height: 16),
              Text(
                'Penyimpanan lokal tidak tersedia. Hentikan aplikasi lalu jalankan ulang.',
                textAlign: TextAlign.center,
                style: TextStyle(color: scheme.error, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
