import 'package:final_whistle_app/models/json_utils.dart';

class LineupPlayer {
  const LineupPlayer({
    required this.name,
    required this.number,
    required this.order,
    required this.position,
    this.image,
  });

  final String name;
  final String number;

  /// 1-11 for starters (goalkeeper first).
  final int order;

  /// "Goalkeepers", "Defenders", "Midfielders" or "Forwards".
  final String position;
  final String? image;

  /// Last word of the name ("Bukayo Saka" -> "Saka").
  String get shortName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.length > 1 ? parts.last : name.trim();
  }

  /// "GK", "DF", "MF" or "FW".
  String get positionShort {
    switch (position) {
      case 'Goalkeepers':
        return 'GK';
      case 'Defenders':
        return 'DF';
      case 'Midfielders':
        return 'MF';
      case 'Forwards':
        return 'FW';
      default:
        return '';
    }
  }

  factory LineupPlayer.fromJson(Map<String, dynamic> p) => LineupPlayer(
        name: asString(p['lineupPlayer']),
        number: asString(p['lineupNumber']),
        order: asInt(p['lineupPosition']),
        position: asString(p['playerPosition']),
        image: p['playerImage'] as String?,
      );
}

class TeamLineup {
  const TeamLineup({
    required this.formation,
    required this.starters,
    required this.subs,
  });

  const TeamLineup.empty()
      : formation = '',
        starters = const [],
        subs = const [];

  final String formation;
  final List<LineupPlayer> starters;
  final List<LineupPlayer> subs;

  factory TeamLineup.fromJson(dynamic side, dynamic formation) {
    final Map<String, dynamic> m =
        side is Map ? Map<String, dynamic>.from(side) : {};

    List<LineupPlayer> players(dynamic list) => [
          if (list is List)
            for (final p in list)
              if (p is Map) LineupPlayer.fromJson(Map<String, dynamic>.from(p)),
        ];

    final starters = players(m['startingLineups'])
      ..sort((a, b) => a.order.compareTo(b.order));
    return TeamLineup(
      formation: asString(formation),
      starters: starters,
      subs: players(m['substitutes']),
    );
  }

  /// Rows from the goalkeeper up to the attackers. Uses the formation
  /// ("4-3-3" -> 1 + 4 + 3 + 3) when it adds up, otherwise groups players by
  /// position.
  List<List<LineupPlayer>> get pitchRows {
    if (starters.isEmpty) return [];

    final counts =
        formation.split('-').map((s) => int.tryParse(s.trim())).toList();
    if (starters.length == 11 &&
        counts.isNotEmpty &&
        counts.every((c) => c != null) &&
        counts.fold<int>(0, (a, b) => a + b!) == 10) {
      final rows = <List<LineupPlayer>>[
        [starters[0]],
      ];
      int i = 1;
      for (final c in counts) {
        rows.add(starters.sublist(i, i + c!));
        i += c;
      }
      return rows;
    }

    List<LineupPlayer> pick(String p) =>
        starters.where((s) => s.position == p).toList();
    return [
      pick('Goalkeepers'),
      pick('Defenders'),
      pick('Midfielders'),
      pick('Forwards'),
    ].where((r) => r.isNotEmpty).toList();
  }
}

/// Both teams' lineups from GET /fixtures/:id/lineups.
class MatchLineups {
  const MatchLineups({
    required this.available,
    required this.home,
    required this.away,
  });

  final bool available;
  final TeamLineup home;
  final TeamLineup away;

  bool get hasPlayers => home.starters.isNotEmpty || away.starters.isNotEmpty;

  factory MatchLineups.fromJson(dynamic json) {
    final data = dataOf(json);
    if (data is! Map) {
      return const MatchLineups(
        available: false,
        home: TeamLineup.empty(),
        away: TeamLineup.empty(),
      );
    }
    return MatchLineups(
      available: data['hasLineups'] == true,
      home: TeamLineup.fromJson(data['home'], data['homeFormation']),
      away: TeamLineup.fromJson(data['away'], data['awayFormation']),
    );
  }
}
