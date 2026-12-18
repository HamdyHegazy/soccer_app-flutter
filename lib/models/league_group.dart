import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/models/match_model.dart';

/// One league's matches for a day, as listed on the Fixtures screen.
class LeagueGroup {
  LeagueGroup(this.leagueId, this.first);

  final String leagueId;
  final MatchModel first;
  final List<MatchModel> matches = [];

  League? get league => leagueById(leagueId);

  String get name => league?.name ?? first.leagueName;
  String? get logo => league?.logo ?? first.leagueLogo ?? first.countryLogo;

  /// Key used to save the league as a favourite (null for unknown leagues).
  String? get code => league?.code;

  /// Groups matches by league: favourites first, then in the order of
  /// [footballLeagues]. Matches keep their (kick-off) order inside a group.
  static List<LeagueGroup> from(
    List<MatchModel> matches,
    Set<String> favoriteCodes,
  ) {
    final byId = <String, LeagueGroup>{};
    for (final m in matches) {
      final key = m.leagueId.isNotEmpty ? m.leagueId : m.leagueName;
      byId.putIfAbsent(key, () => LeagueGroup(key, m)).matches.add(m);
    }

    int rank(LeagueGroup g) {
      final i = footballLeagues.indexWhere((l) => l.matchesId(g.leagueId));
      final int order = i < 0 ? 999 : i;
      final bool fav = favoriteCodes.contains(g.code);
      return fav ? order : order + 1000;
    }

    final list = byId.values.toList();
    list.sort((a, b) => rank(a).compareTo(rank(b)));
    return list;
  }
}
