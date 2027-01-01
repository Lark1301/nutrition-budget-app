/// Profile identity stamped into an export (fix26.70, A15).
///
/// GY ruling 2027-01-01: importing a backup exported from a
/// different profile must warn before anything is written. The
/// stamp is advisory only — restoring onto a new device or a
/// freshly created profile legitimately has a different id, so a
/// mismatch warns and lets the user decide, never blocks.
///
/// Backups written before this stamp existed carry no identity;
/// those import as [BackupProfileMatch.unknown] and the import
/// confirmation says the source profile cannot be verified,
/// instead of silently pretending it matched.
class BackupProfileIdentity {
  final String id;
  final String name;

  const BackupProfileIdentity({required this.id, required this.name});

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  /// Tolerant parse: a missing or malformed stamp is "unknown",
  /// not a corrupt backup — the identity is advisory, the data
  /// rows keep their own strict validation.
  static BackupProfileIdentity? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final name = raw['name'];
    return BackupProfileIdentity(id: id, name: name is String ? name : '');
  }

  @override
  bool operator ==(Object other) =>
      other is BackupProfileIdentity && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

enum BackupProfileMatch {
  /// Stamp present and id equals the active profile.
  same,

  /// Stamp present, id differs from the active profile.
  different,

  /// No usable stamp (legacy backup) — cannot verify.
  unknown,
}

/// Assess [backup] against the currently active profile.
BackupProfileMatch assessBackupProfile(
  BackupProfileIdentity? backup,
  BackupProfileIdentity? active,
) {
  if (backup == null || active == null) return BackupProfileMatch.unknown;
  return backup.id == active.id
      ? BackupProfileMatch.same
      : BackupProfileMatch.different;
}

/// Zip entry carrying the stamp, beside goal_settings.json and
/// the tracked-day boundary record. Older builds ignore unknown
/// zip entries on import, so stamping is backward compatible.
const backupProfileJsonFileName = 'profile.json';
