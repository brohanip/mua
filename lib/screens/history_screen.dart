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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Orderan')),
        body: Center(
          child: CircularProgressIndicator(color: scheme.primary),
        ),
      );
    }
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
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  scheme.primaryContainer,
                  scheme.secondaryContainer,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _month,
                    items: List<DropdownMenuItem<int>>.generate(
                      12,
                      (int i) => DropdownMenuItem<int>(
                        value: i + 1,
                        child: Text(_bulan[i]),
                      ),
                    ),
                    onChanged: (int? v) => setState(() => _month = v),
                    decoration: InputDecoration(
                      labelText: 'Bulan',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _year,
                    items: years
                        .map((int y) => DropdownMenuItem<int>(
                              value: y,
                              child: Text(y.toString()),
                            ))
                        .toList(),
                    onChanged: (int? v) => setState(() => _year = v),
                    decoration: InputDecoration(
                      labelText: 'Tahun',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Total',
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '$total',
                          style: TextStyle(
                            color: scheme.onPrimaryContainer,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'Selesai',
                          style: TextStyle(
                            color: Colors.green[900],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '$doneCount',
                          style: TextStyle(
                            color: Colors.green[900],
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: current.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.history_rounded,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada orderan di bulan ini',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: current.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int i) {
                      final JobEntry e = current[i];
                      final DateTime d = DateTime.fromMillisecondsSinceEpoch(e.dateMillis);
                      return TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 300 + (i * 50)),
                        curve: Curves.easeOut,
                        builder: (BuildContext context, double value, Widget? child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: Opacity(
                              opacity: value,
                              child: child,
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: e.done
                                    ? Colors.green[100]
                                    : Colors.orange[100],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                e.done
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked,
                                color: e.done ? Colors.green[700] : Colors.orange[700],
                                size: 24,
                              ),
                            ),
                            title: Text(
                              e.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: e.done ? scheme.primary : Colors.black87,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.calendar_today_rounded,
                                        size: 14,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        d.toLocal().toString().split(' ').first,
                                        style: TextStyle(
                                          color: Colors.grey[700],
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.location_on_rounded,
                                        size: 14,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          e.location,
                                          style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            trailing: e.fee != null
                                ? Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Rp ${e.fee}',
                                      style: TextStyle(
                                        color: scheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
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


