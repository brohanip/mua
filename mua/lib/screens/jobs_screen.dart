import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/ad_manager.dart';

import '../models/job_entry.dart';
import '../services/job_storage.dart';

class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  final JobStorage _storage = JobStorage();
  List<JobEntry> _jobs = <JobEntry>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final List<JobEntry> items = await _storage.loadJobs();
    setState(() {
      _jobs = items;
      _loading = false;
    });
  }

  Future<void> _save() => _storage.saveJobs(_jobs);

  Future<void> _createNew() async {
    try {
      await AdManager.instance.showInterstitialAndWait();
    } catch (_) {}
    await _openEditor();
  }

  Future<void> _openEditor({JobEntry? existing}) async {
    final JobEntry? result = await Navigator.push<JobEntry>(
      context,
      MaterialPageRoute<JobEntry>(
        builder: (_) => _JobEditor(entry: existing),
      ),
    );
    if (result == null) return;
    setState(() {
      _jobs.removeWhere((JobEntry e) => e.id == result.id);
      _jobs.add(result);
      _jobs.sort((JobEntry a, JobEntry b) => b.dateMillis.compareTo(a.dateMillis));
    });
    await _save();
  }

  Future<void> _delete(JobEntry e) async {
    setState(() {
      _jobs.removeWhere((JobEntry j) => j.id == e.id);
    });
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boking'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Premium',
            icon: const Icon(Icons.workspace_premium_rounded),
            onPressed: () => Navigator.pushNamed(context, '/premium'),
          ),
        ],
      ),
      body: _jobs.isEmpty
          ? const Center(child: Text('Belum ada catatan. Tekan + untuk menambah.'))
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _jobs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (BuildContext context, int i) {
                final JobEntry e = _jobs[i];
                final DateTime d = DateTime.fromMillisecondsSinceEpoch(e.dateMillis);
                final List<Widget> chips = <Widget>[];
                if (e.fee != null) {
                  chips.add(Chip(label: Text('Rp ${e.fee}')));
                }
                String timeLabel = '';
                if (e.startMinutes != null) {
                  final int h = (e.startMinutes! ~/ 60) % 24;
                  final int m = e.startMinutes! % 60;
                  timeLabel = ' • ${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
                }
                return Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 1.5,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _openEditor(existing: e),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: <Widget>[
                          _StatusDot(done: e.done),
                          const SizedBox(width: 10),
                          _Thumb(path: e.beforeImagePath),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text('${d.toLocal().toString().split(' ').first} • ${e.location}$timeLabel',
                                    style: TextStyle(color: Colors.grey[700])),
                                if (e.phone != null && e.phone!.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 4),
                                  Row(children: <Widget>[
                                    Icon(Icons.phone_rounded, size: 16, color: Colors.green[700]),
                                    const SizedBox(width: 6),
                                    Text(e.phone!),
                                  ]),
                                ],
                                if (e.notes != null && e.notes!.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 6),
                                  Text(e.notes!, maxLines: 2, overflow: TextOverflow.ellipsis),
                                ],
                                if (chips.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 8),
                                  Wrap(spacing: 6, runSpacing: -8, children: chips),
                                ]
                              ],
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Switch(
                                value: e.done,
                                onChanged: (bool v) async {
                                  setState(() {
                                    _jobs[i] = JobEntry(
                                      id: e.id,
                                      dateMillis: e.dateMillis,
                                      location: e.location,
                                      title: e.title,
                                      notes: e.notes,
                                      fee: e.fee,
                                      beforeImagePath: e.beforeImagePath,
                                      afterImagePath: e.afterImagePath,
                                      done: v,
                                    );
                                  });
                                  await _save();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => _delete(e),
                                tooltip: 'Hapus',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNew,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.path});
  final String? path;
  @override
  Widget build(BuildContext context) {
    if (path == null) return const CircleAvatar(child: Icon(Icons.image_not_supported_rounded));
    final File file = File(path!);
    if (!file.existsSync()) return const CircleAvatar(child: Icon(Icons.image_rounded));
    return CircleAvatar(backgroundImage: FileImage(file));
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.done});
  final bool done;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: done ? Colors.green : Colors.red,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _JobEditor extends StatefulWidget {
  const _JobEditor({this.entry});
  final JobEntry? entry;
  @override
  State<_JobEditor> createState() => _JobEditorState();
}

class _JobEditorState extends State<_JobEditor> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _title = TextEditingController();
  final TextEditingController _location = TextEditingController();
  final TextEditingController _notes = TextEditingController();
  final TextEditingController _fee = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _duration = TextEditingController();
  DateTime _date = DateTime.now();
  String? _beforePath;
  String? _afterPath;
  bool _done = false;
  TimeOfDay? _time;

  @override
  void initState() {
    super.initState();
    final JobEntry? e = widget.entry;
    if (e != null) {
      _title.text = e.title;
      _location.text = e.location;
      _notes.text = e.notes ?? '';
      _fee.text = e.fee?.toString() ?? '';
      _phone.text = e.phone ?? '';
      _duration.text = e.durationMinutes?.toString() ?? '';
      _date = DateTime.fromMillisecondsSinceEpoch(e.dateMillis);
      if (e.startMinutes != null) {
        _time = TimeOfDay(hour: (e.startMinutes! ~/ 60) % 24, minute: e.startMinutes! % 60);
      }
      _beforePath = e.beforeImagePath;
      _afterPath = e.afterImagePath;
      _done = e.done;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _notes.dispose();
    _fee.dispose();
    _phone.dispose();
    _duration.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
      initialDate: _date,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickImage(bool before) async {
    final ImagePicker picker = ImagePicker();
    final XFile? x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (x == null) return;
    setState(() {
      if (before) {
        _beforePath = x.path;
      } else {
        _afterPath = x.path;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final String id = widget.entry?.id ?? UniqueKey().toString();
    final int? fee = int.tryParse(_fee.text.replaceAll('.', '').replaceAll(',', ''));
    final int? duration = int.tryParse(_duration.text);
    final int? startMinutes = _time == null ? null : _time!.hour * 60 + _time!.minute;
    final JobEntry e = JobEntry(
      id: id,
      dateMillis: _date.millisecondsSinceEpoch,
      location: _location.text.trim(),
      title: _title.text.trim(),
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      fee: fee,
      beforeImagePath: _beforePath,
      afterImagePath: _afterPath,
      done: _done,
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      startMinutes: startMinutes,
      durationMinutes: duration,
    );
    Navigator.pop(context, e);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Tambah Catatan' : 'Edit Catatan'),
        actions: <Widget>[
          IconButton(onPressed: _save, icon: const Icon(Icons.check_rounded), tooltip: 'Simpan'),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Nama Klien / Acara', border: OutlineInputBorder()),
                validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(labelText: 'Lokasi', border: OutlineInputBorder()),
                validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Tanggal', border: OutlineInputBorder()),
                  child: Text(_date.toLocal().toString().split(' ').first),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _fee,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Fee (opsional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'No. WhatsApp (opsional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: InkWell(
                      onTap: () async {
                        final TimeOfDay initial = _time ?? const TimeOfDay(hour: 9, minute: 0);
                        final TimeOfDay? picked = await showTimePicker(context: context, initialTime: initial);
                        if (picked != null) setState(() => _time = picked);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Jam (opsional)', border: OutlineInputBorder()),
                        child: Text(_time == null
                            ? 'Pilih jam'
                            : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _duration,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Durasi (menit)', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _done,
                onChanged: (bool v) => setState(() => _done = v),
                title: const Text('Selesai'),
                subtitle: Text(_done ? 'Job selesai' : 'Belum selesai'),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('Before'),
                        const SizedBox(height: 8),
                        AspectRatio(
                          aspectRatio: 1,
                          child: InkWell(
                            onTap: () => _pickImage(true),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                                image: _beforePath != null
                                    ? DecorationImage(image: FileImage(File(_beforePath!)), fit: BoxFit.cover)
                                    : null,
                              ),
                              child: _beforePath == null
                                  ? const Center(child: Icon(Icons.add_a_photo_rounded))
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('After'),
                        const SizedBox(height: 8),
                        AspectRatio(
                          aspectRatio: 1,
                          child: InkWell(
                            onTap: () => _pickImage(false),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                                image: _afterPath != null
                                    ? DecorationImage(image: FileImage(File(_afterPath!)), fit: BoxFit.cover)
                                    : null,
                              ),
                              child: _afterPath == null
                                  ? const Center(child: Icon(Icons.add_a_photo_rounded))
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


