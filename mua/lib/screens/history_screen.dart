import 'package:flutter/material.dart';

import '../models/job_entry.dart';
import '../services/job_storage.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final JobStorage _storage = JobStorage();
  List<JobEntry> _all = <JobEntry>[];
  bool _loading = true;

  int? _month; // 1..12
  int? _year; // e.g., 2025

  static const List<String> _bulan = <String>[
    'Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<JobEntry> jobs = await _storage.loadJobs();
    setState(() {
      _all = jobs;
      _loading = false;
      final DateTime now = DateTime.now();
      _month ??= now.month;
      _year ??= now.year;
      // If no items in current month, default to the month of latest job
      if (_filtered(jobs, _month!, _year!).isEmpty && jobs.isNotEmpty) {
        final JobEntry latest = jobs.first;
        final DateTime d = DateTime.fromMillisecondsSinceEpoch(latest.dateMillis);
        _month = d.month;
        _year = d.year;
      }
    });
  }

  List<JobEntry> _filtered(List<JobEntry> src, int month, int year) {
    return src.where((JobEntry e) {
      final DateTime d = DateTime.fromMillisecondsSinceEpoch(e.dateMillis);
      return d.month == month && d.year == year;
    }).toList()
      ..sort((JobEntry a, JobEntry b) => b.dateMillis.compareTo(a.dateMillis));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final List<int> years = _all
        .map((JobEntry e) => DateTime.fromMillisecondsSinceEpoch(e.dateMillis).year)
        .toSet()
        .toList()
      ..sort((int a, int b) => b.compareTo(a));
    if (!years.contains(_year)) years.insert(0, _year!);

    final List<JobEntry> current = _filtered(_all, _month!, _year!);
    final int doneCount = current.where((JobEntry e) => e.done).length;
    final int total = current.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Orderan')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _month,
                    items: List<DropdownMenuItem<int>>.generate(
                      12,
                      (int i) => DropdownMenuItem<int>(value: i + 1, child: Text(_bulan[i])),
                    ),
                    onChanged: (int? v) => setState(() => _month = v),
                    decoration: const InputDecoration(labelText: 'Bulan', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _year,
                    items: years
                        .map((int y) => DropdownMenuItem<int>(value: y, child: Text(y.toString())))
                        .toList(),
                    onChanged: (int? v) => setState(() => _year = v),
                    decoration: const InputDecoration(labelText: 'Tahun', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                Chip(label: Text('Total: $total')),
                const SizedBox(width: 8),
                Chip(label: Text('Selesai: $doneCount')),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: current.isEmpty
                ? const Center(child: Text('Tidak ada orderan di bulan ini'))
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: current.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (BuildContext context, int i) {
                      final JobEntry e = current[i];
                      final DateTime d = DateTime.fromMillisecondsSinceEpoch(e.dateMillis);
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 1.5,
                        child: ListTile(
                          leading: Icon(e.done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                              color: e.done ? Colors.green : Colors.red),
                          title: Text(e.title),
                          subtitle: Text('${d.toLocal().toString().split(' ').first} • ${e.location}'),
                          trailing: e.fee != null ? Text('Rp ${e.fee}') : null,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}


