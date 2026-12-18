import 'package:flutter/material.dart';
import 'package:final_whistle_app/core/theme/theme_extensions.dart';
import 'package:final_whistle_app/core/theme/zone_colors.dart';
import 'package:final_whistle_app/models/league.dart';
import 'package:final_whistle_app/models/standing_row.dart';
import 'package:final_whistle_app/widgets/crest_avatar.dart';

const double _barW = 3.5;
const double _posW = 30;
const double _numW = 24;
const double _gdW = 32;
const double _ptsW = 34;

/// Rounded card league table: header row + team rows with left zone bars.
class StandingsTable extends StatelessWidget {
  const StandingsTable({super.key, required this.rows, required this.league});

  final List<StandingRow> rows;
  final League league;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.border),
      ),
      child: Column(
        children: [
          const _HeaderRow(),
          for (final row in rows) _TeamRow(row: row, zone: row.zoneIn(league)),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    final style = context.ts(
      10.5,
      color: context.palette.muted,
      weight: FontWeight.w700,
      letterSpacing: 0.5,
    );

    Widget cell(String text, double width, {bool bold = false}) => SizedBox(
          width: width,
          child: Center(
            child: Text(
              text,
              style: bold
                  ? style.copyWith(color: context.colors.onSurface)
                  : style,
            ),
          ),
        );

    return Container(
      height: 36,
      color: context.palette.chip.withAlpha(140),
      child: Row(
        children: [
          const SizedBox(width: _barW),
          SizedBox(
            width: _posW,
            child: Center(child: Text('#', style: style)),
          ),
          Expanded(child: Text('TEAM', style: style)),
          cell('P', _numW),
          cell('W', _numW),
          cell('D', _numW),
          cell('L', _numW),
          cell('GD', _gdW),
          cell('PTS', _ptsW, bold: true),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.row, required this.zone});

  final StandingRow row;
  final StandingZone? zone;

  @override
  Widget build(BuildContext context) {
    final Color? zoneTint =
        zone == null ? null : zoneColor(context, zone!.kind);

    final Color gdColor = row.goalDiff > 0
        ? context.colors.primary
        : (row.goalDiff < 0 ? context.palette.red : context.palette.muted);

    Widget cell(
      Object value,
      double width, {
      bool bold = false,
      Color? color,
    }) =>
        SizedBox(
          width: width,
          child: Center(
            child: Text(
              '$value',
              style: bold
                  ? context.ts(13.5, weight: FontWeight.w800)
                  : context.ts(
                      12.5,
                      weight: color != null ? FontWeight.w600 : FontWeight.w400,
                      color: color ?? context.palette.muted,
                    ),
            ),
          ),
        );

    return Container(
      height: 46,
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: _barW, color: zoneTint ?? Colors.transparent),
          SizedBox(
            width: _posW,
            child: Center(
              child: Text(
                '${row.position}',
                style: context.ts(
                  12.5,
                  weight: FontWeight.w700,
                  color: zoneTint ?? context.palette.muted,
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                CrestAvatar(url: row.crest, size: 22, padding: 3),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    row.team,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.ts(13, weight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          cell(row.played, _numW),
          cell(row.wins, _numW),
          cell(row.draws, _numW),
          cell(row.losses, _numW),
          cell(row.goalDiffText, _gdW, color: gdColor),
          cell(row.points, _ptsW, bold: true),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}
