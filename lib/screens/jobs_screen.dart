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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Boking')),
        body: Center(
          child: CircularProgressIndicator(color: scheme.primary),
        ),
      );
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
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.event_note_rounded,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Belum ada catatan',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tekan + untuk menambah',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _jobs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int i) {
                final JobEntry e = _jobs[i];
                final DateTime d = DateTime.fromMillisecondsSinceEpoch(e.dateMillis);
                final List<Widget> chips = <Widget>[];
                if (e.fee != null) {
                  chips.add(
                    Chip(
                      label: Text(
                        'Rp ${e.fee}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      backgroundColor: scheme.primaryContainer,
                      labelStyle: TextStyle(color: scheme.onPrimaryContainer),
                    ),
                  );
                }
                String timeLabel = '';
                if (e.startMinutes != null) {
                  final int h = (e.startMinutes! ~/ 60) % 24;
                  final int m = e.startMinutes! % 60;
                  timeLabel = ' • ${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
                }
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
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _openEditor(existing: e),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: e.done
                              ? LinearGradient(
                                  colors: <Color>[
                                    Colors.white,
                                    scheme.primaryContainer.withOpacity(0.1),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: <Widget>[
                            _StatusDot(done: e.done),
                            const SizedBox(width: 12),
                            _Thumb(path: e.beforeImagePath),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          e.title,
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                            color: e.done
                                                ? scheme.primary
                                                : Colors.black87,
                                          ),
                                        ),
                                      ),
                                      if (e.done)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          size: 20,
                                          color: Colors.green[600],
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: <Widget>[
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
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
                                      if (timeLabel.isNotEmpty)
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Icon(
                                              Icons.access_time_rounded,
                                              size: 14,
                                              color: Colors.grey[600],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              timeLabel.replaceAll(' • ', ''),
                                              style: TextStyle(
                                                color: Colors.grey[700],
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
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
                                  if (e.phone != null && e.phone!.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 6),
                                    Row(
                                      children: <Widget>[
                                        Icon(
                                          Icons.phone_rounded,
                                          size: 16,
                                          color: Colors.green[700],
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          e.phone!,
                                          style: TextStyle(
                                            color: Colors.green[700],
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                  if (e.notes != null && e.notes!.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        e.notes!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: Colors.grey[800],
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (chips.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: chips,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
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
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.red[400],
                                  ),
                                  onPressed: () => _delete(e),
                                  tooltip: 'Hapus',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createNew,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah'),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.path});
  final String? path;
  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    if (path == null) {
      return CircleAvatar(
        radius: 30,
        backgroundColor: scheme.primaryContainer,
        child: Icon(
          Icons.photo_camera_rounded,
          color: scheme.onPrimaryContainer,
          size: 24,
        ),
      );
    }
    final File file = File(path!);
    if (!file.existsSync()) {
      return CircleAvatar(
        radius: 30,
        backgroundColor: scheme.secondaryContainer,
        child: Icon(
          Icons.broken_image_rounded,
          color: scheme.onSecondaryContainer,
          size: 24,
        ),
      );
    }
    return CircleAvatar(
      radius: 30,
      backgroundImage: FileImage(file),
      backgroundColor: Colors.grey[200],
      onBackgroundImageError: (Object exception, StackTrace? stackTrace) {
        // Handle error jika gambar tidak bisa dimuat
      },
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.done});
  final bool done;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: done ? Colors.green : Colors.orange,
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (done ? Colors.green : Colors.orange).withOpacity(0.5),
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Tambah Catatan' : 'Edit Catatan'),
        actions: <Widget>[
          IconButton(
            onPressed: _save,
            icon: const Icon(Icons.check_rounded),
            tooltip: 'Simpan',
          ),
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
                decoration: InputDecoration(
                  labelText: 'Nama Klien / Acara',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person_rounded),
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _location,
                decoration: InputDecoration(
                  labelText: 'Lokasi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.location_on_rounded),
                ),
                validator: (String? v) => (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.calendar_today_rounded),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  child: Text(_date.toLocal().toString().split(' ').first),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fee,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Fee (opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.attach_money_rounded),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'No. WhatsApp (opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.phone_rounded),
                ),
              ),
              const SizedBox(height: 16),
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
                        decoration: InputDecoration(
                          labelText: 'Jam (opsional)',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.access_time_rounded),
                          filled: true,
                          fillColor: Colors.white,
                        ),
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
                      decoration: InputDecoration(
                        labelText: 'Durasi (menit)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        prefixIcon: const Icon(Icons.timer_rounded),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notes,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.note_rounded),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SwitchListTile(
                  value: _done,
                  onChanged: (bool v) => setState(() => _done = v),
                  title: const Text('Selesai', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(_done ? 'Job selesai' : 'Belum selesai'),
                  secondary: Icon(
                    _done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                    color: _done ? Colors.green : Colors.orange,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Foto',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Before',
                            style: TextStyle(
                              color: scheme.onPrimaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        AspectRatio(
                          aspectRatio: 1,
                          child: InkWell(
                            onTap: () => _pickImage(true),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                                image: _beforePath != null
                                    ? DecorationImage(
                                        image: FileImage(File(_beforePath!)),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: _beforePath == null
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: <Widget>[
                                        Icon(
                                          Icons.add_a_photo_rounded,
                                          size: 40,
                                          color: Colors.grey[400],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Tambah Foto',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    )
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
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'After',
                            style: TextStyle(
                              color: scheme.onSecondaryContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        AspectRatio(
                          aspectRatio: 1,
                          child: InkWell(
                            onTap: () => _pickImage(false),
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 2,
                                ),
                                image: _afterPath != null
                                    ? DecorationImage(
                                        image: FileImage(File(_afterPath!)),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: _afterPath == null
                                  ? Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: <Widget>[
                                        Icon(
                                          Icons.add_a_photo_rounded,
                                          size: 40,
                                          color: Colors.grey[400],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Tambah Foto',
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}


