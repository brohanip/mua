import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(radius: 32, backgroundColor: scheme.primary, child: const Icon(Icons.person, color: Colors.white, size: 32)),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('MUA by MUA Studio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text('Spesialis Wedding • Photoshoot • Event'),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 24),
          const Text('Tentang Kami', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'Tim MUA profesional berpengalaman siap membuat tampilan terbaik Anda untuk momen spesial. ' 
            'Kami mengutamakan komunikasi, kebersihan, dan kualitas produk.',
          ),
          const SizedBox(height: 24),
          const Text('Kontak', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: const <Widget>[
                ListTile(leading: Icon(Icons.phone_rounded), title: Text('+62 812-3456-7890')),
                Divider(height: 1),
                ListTile(leading: Icon(Icons.location_on_rounded), title: Text('Jakarta, Indonesia')),
                Divider(height: 1),
                ListTile(leading: Icon(Icons.alternate_email_rounded), title: Text('muastudio@example.com')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


