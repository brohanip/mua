class JobEntry {
  JobEntry({
    required this.id,
    required this.dateMillis,
    required this.location,
    required this.title,
    this.notes,
    this.fee,
    this.beforeImagePath,
    this.afterImagePath,
    this.done = false,
    this.phone,
    this.startMinutes,
    this.durationMinutes,
  });

  final String id; // unique id
  final int dateMillis; // store as epoch millis for simplicity
  final String location;
  final String title; // client or event name
  final String? notes;
  final int? fee; // optional in IDR
  final String? beforeImagePath;
  final String? afterImagePath;
  final bool done;
  final String? phone; // WhatsApp number
  final int? startMinutes; // minutes from midnight
  final int? durationMinutes; // in minutes

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'dateMillis': dateMillis,
        'location': location,
        'title': title,
        'notes': notes,
        'fee': fee,
        'beforeImagePath': beforeImagePath,
        'afterImagePath': afterImagePath,
        'done': done,
        'phone': phone,
        'startMinutes': startMinutes,
        'durationMinutes': durationMinutes,
      };

  static JobEntry fromJson(Map<String, Object?> json) {
    return JobEntry(
      id: json['id']! as String,
      dateMillis: json['dateMillis']! as int,
      location: json['location']! as String,
      title: json['title']! as String,
      notes: json['notes'] as String?,
      fee: json['fee'] as int?,
      beforeImagePath: json['beforeImagePath'] as String?,
      afterImagePath: json['afterImagePath'] as String?,
      done: (json['done'] as bool?) ?? false,
      phone: json['phone'] as String?,
      startMinutes: json['startMinutes'] as int?,
      durationMinutes: json['durationMinutes'] as int?,
    );
  }
}


