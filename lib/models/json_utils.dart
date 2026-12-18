/// Small helpers for reading loosely-typed JSON.
String asString(dynamic v) => (v ?? '').toString();

bool hasText(dynamic v) => asString(v).trim().isNotEmpty;

int asInt(dynamic v) => int.tryParse(asString(v).trim()) ?? 0;

bool asBool(dynamic v) {
  if (v is bool) return v;
  final s = asString(v).toLowerCase();
  return s == '1' || s == 'true' || s == 'yes';
}

/// The `data` field of a GOAL API response (null if it isn't there).
dynamic dataOf(dynamic json) => json is Map ? json['data'] : null;
