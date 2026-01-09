import 'package:flutter/material.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> services = <Map<String, String>>[
      <String, String>{'name': 'Engagement Look', 'price': 'Rp 750.000'},
      <String, String>{'name': 'Wedding Premium', 'price': 'Rp 2.500.000'},
      <String, String>{'name': 'Photoshoot Natural', 'price': 'Rp 600.000'},
      <String, String>{'name': 'Graduation Simple', 'price': 'Rp 450.000'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Layanan')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: services.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          final Map<String, String> s = services[index];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.brush_rounded)),
              title: Text(s['name']!),
              subtitle: Text(s['price']!),
              trailing: ElevatedButton.icon(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Ditambahkan: ${s['name']}')),
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded),
                label: const Text('Tambah'),
              ),
            ),
          );
        },
      ),
    );
  }
}


