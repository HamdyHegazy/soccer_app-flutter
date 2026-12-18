/// What a coloured range of table positions means. The colour itself comes
/// from the theme (see `zone_colors.dart`).
enum ZoneKind { champions, europa, conference, playoff, relegation }

class StandingZone {
  const StandingZone(this.from, this.to, this.kind, this.label);

  final int from;
  final int to;
  final ZoneKind kind;
  final String label;
}

// Zones read from the API's own text (`overallPromotion`, e.g.
// "Promotion - Champions League (League phase)").
const StandingZone zoneChampions =
    StandingZone(0, 0, ZoneKind.champions, 'Champions League');
const StandingZone zoneEuropa =
    StandingZone(0, 0, ZoneKind.europa, 'Europa League');
const StandingZone zoneConference =
    StandingZone(0, 0, ZoneKind.conference, 'Conference League');
const StandingZone zonePlayoff =
    StandingZone(0, 0, ZoneKind.playoff, 'Play-offs');
const StandingZone zoneRelegation =
    StandingZone(0, 0, ZoneKind.relegation, 'Relegation');

/// Maps the API's `overallPromotion` text to a zone (null = no zone).
StandingZone? zoneFromPromotion(String? text) {
  final t = (text ?? '').toLowerCase();
  if (t.trim().isEmpty) return null;
  if (t.contains('relegation')) return zoneRelegation;
  if (t.contains('champions league')) return zoneChampions;
  if (t.contains('conference')) return zoneConference;
  if (t.contains('europa')) return zoneEuropa;
  if (t.contains('play')) return zonePlayoff;
  return null;
}

class League {
  const League({
    required this.code,
    required this.id,
    required this.apiId,
    required this.name,
    required this.country,
    this.short,
    this.logo,
    this.showStandings = true,
    this.useApiZones = true,
    this.zones = const [],
  });

  /// Short key used inside the app (cache keys, saved favourites...).
  final String code;

  /// GOAL API league ids (`id` is the long one, `apiId` the short one).
  final String id;
  final String apiId;

  /// Name/country exactly as GOAL API returns them in fixtures.
  final String name;
  final String country;

  /// Label for the small tiles on the Standings screen.
  final String? short;
  String get shortName => short ?? name;

  final String? logo;

  /// false for cups / group tournaments (no single league table).
  final bool showStandings;

  /// true: colour the table from the API's promotion/relegation text and use
  /// [zones] only where the API says nothing. false: use [zones] only.
  final bool useApiZones;
  final List<StandingZone> zones;

  StandingZone? zoneFor(int position) {
    for (final z in zones) {
      if (position >= z.from && position <= z.to) return z;
    }
    return null;
  }

  bool matchesId(String leagueId) => leagueId == id || leagueId == apiId;
}

// Fallback zones: approximations of the usual qualification/relegation spots.
const List<StandingZone> _top4Relegation3 = [
  StandingZone(1, 4, ZoneKind.champions, 'Champions League'),
  StandingZone(5, 5, ZoneKind.europa, 'Europa League'),
  StandingZone(18, 20, ZoneKind.relegation, 'Relegation'),
];

const List<StandingZone> _leaguePhaseZones = [
  StandingZone(1, 8, ZoneKind.champions, 'Round of 16'),
  StandingZone(9, 24, ZoneKind.europa, 'Knockout play-off'),
  StandingZone(25, 36, ZoneKind.relegation, 'Eliminated'),
];

const String _logos = 'https://media.goal-api.com/badges/logo_leagues';

/// Leagues the app shows. To add one, search it with
/// GET /v1/leagues?search=... and add an entry with its ids and name.
const List<League> footballLeagues = [
  League(
    code: 'PL',
    id: 'cmr77dvkr005nrx06lp7rvp49',
    apiId: '152',
    name: 'Premier League',
    short: 'Premier L.',
    country: 'England',
    logo: '$_logos/152_premier-league.png',
    zones: _top4Relegation3,
  ),
  League(
    code: 'PD',
    id: 'cmr77dvnt006nrx063v3w622e',
    apiId: '302',
    name: 'La Liga',
    country: 'Spain',
    logo: '$_logos/302_la-liga.png',
    zones: _top4Relegation3,
  ),
  League(
    code: 'SA',
    id: 'cmr77dvpd006yrx06zig7907g',
    apiId: '207',
    name: 'Serie A',
    country: 'Italy',
    logo: '$_logos/207_serie-a.png',
    zones: _top4Relegation3,
  ),
  League(
    code: 'BL1',
    id: 'cmr77dvgm0002rx06rt2uqxii',
    apiId: '175',
    name: 'Bundesliga',
    country: 'Germany',
    logo: '$_logos/175_bundesliga.png',
    zones: [
      StandingZone(1, 4, ZoneKind.champions, 'Champions League'),
      StandingZone(5, 5, ZoneKind.europa, 'Europa League'),
      StandingZone(16, 16, ZoneKind.playoff, 'Relegation play-off'),
      StandingZone(17, 18, ZoneKind.relegation, 'Relegation'),
    ],
  ),
  League(
    code: 'FL1',
    id: 'cmr77dvqg007crx06q1kaceyo',
    apiId: '168',
    name: 'Ligue 1',
    country: 'France',
    logo: '$_logos/168_ligue-1.png',
    zones: [
      StandingZone(1, 3, ZoneKind.champions, 'Champions League'),
      StandingZone(4, 4, ZoneKind.europa, 'Europa League'),
      StandingZone(16, 16, ZoneKind.playoff, 'Relegation play-off'),
      StandingZone(17, 18, ZoneKind.relegation, 'Relegation'),
    ],
  ),
  League(
    code: 'CL',
    id: 'cmr77dw3900f5rx06j05wgzv4',
    apiId: '3',
    name: 'UEFA Champions League',
    short: 'Champions L.',
    country: 'Europe',
    logo: '$_logos/3_uefa-champions-league.png',
    useApiZones: false,
    zones: _leaguePhaseZones,
  ),
  League(
    code: 'EL',
    id: 'cmr77dw3900f6rx06tuqwft2d',
    apiId: '4',
    name: 'UEFA Europa League',
    short: 'Europa L.',
    country: 'Europe',
    logo: '$_logos/4_uefa-europa-league.png',
    useApiZones: false,
    zones: _leaguePhaseZones,
  ),
  // Cups / group tournaments: shown in Fixtures only (no standings tile).
  League(
    code: 'CDR',
    id: 'cmr77dvnt006mrx06cxed28bn',
    apiId: '300',
    name: 'Copa del Rey',
    country: 'Spain',
    logo: '$_logos/300_copa-del-rey.png',
    showStandings: false,
  ),
  League(
    code: 'CAFCL',
    id: 'cmr77dvhg0016rx06xwyoefu1',
    apiId: '346',
    name: 'CAF Champions League',
    country: 'intl',
    logo: '$_logos/346_caf-champions-league.png',
    showStandings: false,
  ),
  League(
    code: 'AFCON',
    id: 'cmr77dvhf0015rx069i57rsbo',
    apiId: '29',
    name: 'CAF Africa Cup of Nations',
    country: 'intl',
    logo: '$_logos/29_africa-cup-of-nations-qualification.png',
    showStandings: false,
  ),
];

/// Leagues that get a tile on the Standings screen.
final List<League> standingsLeagues =
    footballLeagues.where((l) => l.showStandings).toList();

League? leagueByCode(String code) {
  for (final l in footballLeagues) {
    if (l.code == code) return l;
  }
  return null;
}

League? leagueById(String id) {
  for (final l in footballLeagues) {
    if (l.matchesId(id)) return l;
  }
  return null;
}
