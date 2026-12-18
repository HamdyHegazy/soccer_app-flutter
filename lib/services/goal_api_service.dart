import 'package:dio/dio.dart';
import 'package:final_whistle_app/core/network/api_exception.dart';
import 'package:final_whistle_app/core/network/dio_helper.dart';
import 'package:final_whistle_app/models/goal_event.dart';
import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/models/lineup.dart';
import 'package:final_whistle_app/models/match_model.dart';
import 'package:final_whistle_app/models/match_stat.dart';
import 'package:final_whistle_app/models/standing_row.dart';

/// All calls to GOAL API. Returns models and throws [ApiException] with a
/// message that can be shown to the user.
///
/// API facts this relies on:
///  * /fixtures/date/:date accepts a `leagueId` filter (without it, it returns
///    ~1000 matches a day), so a day is loaded with one small request per
///    league.
///  * /fixtures/live returns every live match in one request.
class GoalApiService {
  const GoalApiService();

  Future<dynamic> _get(String path, {Map<String, dynamic>? params}) async {
    try {
      final res = await DioHelper.get(path, params: params);
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// One league's matches for a day (`yyyy-MM-dd`, UTC date).
  Future<List<MatchModel>> leagueFixtures(String dayKey, League league) async {
    final json = await _get(
      '/v1/fixtures/date/$dayKey',
      params: {'leagueId': league.id, 'limit': 100},
    );
    return MatchModel.listFromJson(json);
  }

  Future<List<MatchModel>> liveFixtures() async =>
      MatchModel.listFromJson(await _get('/v1/fixtures/live'));

  Future<List<StandingRow>> standings(League league) async =>
      StandingRow.tableFromJson(await _get('/v1/standings/${league.id}'));

  Future<List<GoalEvent>> goals(String matchId) async =>
      GoalEvent.listFromJson(await _get('/v1/fixtures/$matchId/events'));

  Future<List<MatchStat>> statistics(String matchId) async =>
      MatchStat.listFromJson(await _get('/v1/fixtures/$matchId/statistics'));

  Future<MatchLineups> lineups(String matchId) async =>
      MatchLineups.fromJson(await _get('/v1/fixtures/$matchId/lineups'));
}
