import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/job_entry.dart';

class JobStorage {
  static const String _key = 'jobs_storage_v1';

  Future<List<JobEntry>> loadJobs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return <JobEntry>[];
    final List<dynamic> list = jsonDecode(raw) as List<dynamic>;
    return list
        .whereType<Map<String, dynamic>>()
        .map<JobEntry>((Map<String, dynamic> m) => JobEntry.fromJson(m))
        .toList()
      ..sort((JobEntry a, JobEntry b) => b.dateMillis.compareTo(a.dateMillis));
  }

  Future<void> saveJobs(List<JobEntry> jobs) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String raw = jsonEncode(jobs.map((JobEntry j) => j.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}


