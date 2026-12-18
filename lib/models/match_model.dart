import 'package:intl/intl.dart';
import 'package:final_whistle_app/models/json_utils.dart';
import 'package:final_whistle_app/models/league.dart';

enum MatchStatus { scheduled, live, halfTime, finished, postponed }

/// One fixture, parsed from a GOAL API fixture object.
class MatchModel {
  const MatchModel({
    required this.id,
    required this.leagueId,
    required this.leagueName,
    required this.countryName,
    required this.round,
    required this.stadium,
    required this.homeName,
    required this.awayName,
    required this.status,
    required this.minute,
    required this.timeText,
    required this.dateText,
    required this.sortKey,
    this.leagueLogo,
    this.countryLogo,
    this.homeLogo,
    this.awayLogo,
    this.homeScore,
    this.awayScore,
  });

  final String id;
  final String leagueId;
  final String leagueName;
  final String countryName;
  final String? leagueLogo;
  final String? countryLogo;
  final String round;
  final String stadium;
  final String homeName;
  final String awayName;
  final String? homeLogo;
  final String? awayLogo;
  final int? homeScore;
  final int? awayScore;
  final MatchStatus status;

  /// Live minute as the API sends it ("20", "45+"); empty when not live.
  final String minute;

  /// Kick-off in the phone's local time.
  final String timeText;
  final String dateText;
  final String sortKey;

  bool get isLive =>
      status == MatchStatus.live || status == MatchStatus.halfTime;
  bool get isFinished => status == MatchStatus.finished;
  bool get isScheduled => status == MatchStatus.scheduled;
  bool get isPostponed => status == MatchStatus.postponed;

  bool get hasScore => homeScore != null && awayScore != null;
  String get scoreText => hasScore ? '$homeScore - $awayScore' : '';
  int get totalGoals => (homeScore ?? 0) + (awayScore ?? 0);

  /// Text of the live pill: "LIVE 64'", "HT" or just "LIVE".
  String get liveBadge {
    if (status == MatchStatus.halfTime) return 'HT';
    return minute.isEmpty ? 'LIVE' : "LIVE $minute'";
  }

  /// "64'", "HT" or "LIVE" while the match is on.
  String get liveLabel {
    if (status == MatchStatus.halfTime) return 'HT';
    return minute.isEmpty ? 'LIVE' : "$minute'";
  }

  /// The league as defined in the app (null for an unknown league).
  League? get league => leagueById(leagueId);

  factory MatchModel.fromJson(Map<String, dynamic> f) {
    final String raw = asString(f['matchStatus']).toUpperCase();
    final String period = asString(f['matchPeriod']).toUpperCase();
    final bool liveFlag = asBool(f['matchLive']);

    final bool finished =
        raw.contains('FINISHED') || raw.startsWith('AFTER') || raw == 'FT';
    final bool called = raw.contains('POSTPONED') ||
        raw.contains('CANCEL') ||
        raw.contains('ABANDON') ||
        raw.contains('SUSPEND');

    MatchStatus status;
    if (finished) {
      status = MatchStatus.finished;
    } else if (raw == 'HALF_TIME' || period == 'HALF_TIME') {
      status = MatchStatus.halfTime;
    } else if (liveFlag) {
      status = MatchStatus.live;
    } else if (called) {
      status = MatchStatus.postponed;
    } else {
      status = MatchStatus.scheduled;
    }

    // kickoffUtc is the field GOAL API recommends; show it in local time.
    final DateTime? kickoff =
        DateTime.tryParse(asString(f['kickoffUtc']))?.toLocal();
    final String time = kickoff != null
        ? DateFormat('HH:mm').format(kickoff)
        : asString(f['matchTime']);
    final String date = kickoff != null
        ? DateFormat('yyyy-MM-dd').format(kickoff)
        : asString(f['matchDate']);
    final String sortKey = kickoff != null
        ? kickoff.toUtc().toIso8601String()
        : '${asString(f['matchDate'])} ${asString(f['matchTime'])}';

    final Map<String, dynamic> homeTeam = _map(f['homeTeam']);
    final Map<String, dynamic> awayTeam = _map(f['awayTeam']);
    final Map<String, dynamic> league = _map(f['league']);

    String pick(dynamic a, dynamic b) => hasText(a) ? asString(a) : asString(b);

    return MatchModel(
      id: asString(f['id']),
      leagueId: asString(f['leagueId']),
      leagueName: pick(f['leagueName'], league['name']),
      leagueLogo: (f['leagueLogo'] ?? league['logo']) as String?,
      countryName: asString(f['countryName']),
      countryLogo: f['countryLogo'] as String?,
      round: asString(f['matchRound']),
      stadium: asString(f['matchStadium']),
      homeName: pick(f['homeTeamName'], homeTeam['name']),
      awayName: pick(f['awayTeamName'], awayTeam['name']),
      homeLogo: (f['teamHomeBadge'] ?? homeTeam['badge']) as String?,
      awayLogo: (f['teamAwayBadge'] ?? awayTeam['badge']) as String?,
      homeScore: hasText(f['homeTeamScore']) ? asInt(f['homeTeamScore']) : null,
      awayScore: hasText(f['awayTeamScore']) ? asInt(f['awayTeamScore']) : null,
      status: status,
      minute:
          status == MatchStatus.live ? asString(f['matchMinute']).trim() : '',
      timeText: time,
      dateText: date,
      sortKey: sortKey,
    );
  }

  static Map<String, dynamic> _map(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

  /// /fixtures/date can return other leagues too, so keep only ours (by
  /// league id, falling back to league name + country).
  static bool isTracked(Map<String, dynamic> f) {
    final league = f['league'];
    final ids = <String>[
      asString(f['leagueId']),
      if (league is Map) asString(league['id']),
    ];
    if (ids.any((id) => id.isNotEmpty && leagueById(id) != null)) return true;
    final byName = '${asString(f['leagueName'])}|${asString(f['countryName'])}'
        .toLowerCase();
    return footballLeagues
        .any((l) => '${l.name}|${l.country}'.toLowerCase() == byName);
  }

  /// All fixtures in a `data` list, tracked leagues only.
  static List<MatchModel> listFromJson(dynamic json) {
    final data = dataOf(json);
    if (data is! List) return [];
    return [
      for (final f in data)
        if (f is Map && isTracked(Map<String, dynamic>.from(f)))
          MatchModel.fromJson(Map<String, dynamic>.from(f)),
    ];
  }
}
