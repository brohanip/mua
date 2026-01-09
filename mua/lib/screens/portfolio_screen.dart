import 'dart:io';

import 'package:flutter/material.dart';
import '../services/job_storage.dart';
import '../models/job_entry.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final JobStorage _storage = JobStorage();
  List<_Pair> _pairs = <_Pair>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<JobEntry> jobs = await _storage.loadJobs();
    final List<_Pair> pairs = jobs
        .map((JobEntry e) => _Pair(title: e.title, before: e.beforeImagePath, after: e.afterImagePath))
        .where((_) => true)
        .where(( _Pair p) => p.afterPathExists)
        .toList();
    setState(() {
      _pairs = pairs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio'),
        actions: <Widget>[
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded), tooltip: 'Muat ulang'),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_pairs.isEmpty
              ? const Center(child: Text('Belum ada foto after. Tambah di Catatan.'))
              : LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final int columns = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 600 ? 3 : 2);
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        childAspectRatio: 3 / 4,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                      ),
                      itemCount: _pairs.length,
                      itemBuilder: (BuildContext context, int index) {
                        final _Pair p = _pairs[index];
                        return GestureDetector(
                          onTap: () => Navigator.pushNamed(context, '/beforeAfter', arguments: p),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                Image.file(File(p.after!), fit: BoxFit.cover),
                                Align(
                                  alignment: Alignment.bottomLeft,
                                  child: Container(
                                    margin: const EdgeInsets.all(6),
                                    padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.black54,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      p.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                )),
    );
  }
}

class _Pair {
  _Pair({required this.title, this.before, this.after});
  final String title;
  final String? before;
  final String? after;
  bool get afterPathExists => after != null && File(after!).existsSync();
}


