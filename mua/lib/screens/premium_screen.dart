import 'package:flutter/material.dart';

import '../services/premium_service.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  final TextEditingController _code = TextEditingController();
  bool _isPremium = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final bool p = await PremiumService.instance.isPremium();
    setState(() => _isPremium = p);
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    final String input = _code.text.trim();
    // Simple offline unlock code, adjust as needed
    const String valid = 'MUA-30K';
    if (input.toUpperCase() == valid) {
      await PremiumService.instance.setPremium(true);
      if (!mounted) return;
      setState(() => _isPremium = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Premium aktif. Iklan dimatikan.')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kode tidak valid')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Premium')), 
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Hilangkan iklan selamanya', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            const Text('Biaya satu kali: Rp 30.000'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const <Widget>[
                    Text('Pembayaran disarankan via QRIS (kirimkan QR Anda ke saya untuk ditaruh di sini).'),
                    SizedBox(height: 4),
                    Text('Setelah bayar, masukkan kode premium untuk aktivasi offline.'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isPremium)
              const Chip(label: Text('Status: Premium aktif'))
            else
              const Chip(label: Text('Status: Belum premium')),
            const SizedBox(height: 12),
            TextField(
              controller: _code,
              decoration: const InputDecoration(labelText: 'Masukkan Kode Premium', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isPremium ? null : _activate,
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('Aktifkan Premium'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


