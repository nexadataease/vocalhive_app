// Shared contest/judging widgets: StageTimeline, VoteButton, LeaderboardList, Scorecard.
// Figma: C03 · Eight-Stage Journey (206:6917), C44 Leaderboard (213:12712),
// C50 · Judges' Scorecard (214:13627).
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../theme/app_tokens.dart';
import 'vh_inputs.dart';

class StageInfo {
  const StageInfo({
    required this.number,
    required this.code,
    required this.title,
    required this.dates,
    required this.description,
    this.status = 'upcoming',
  });

  final int number;

  /// Figma frame code (C04-C11) when the stage has one.
  final String code;
  final String title;
  final String dates;
  final String description;

  /// done | active | upcoming.
  final String status;
}

class LeadershipEntry {
  const LeadershipEntry({
    required this.id,
    required this.name,
    required this.title,
    required this.score,
    this.votes = 0,
    this.avatarAsset,
  });

  final String id;
  final String name;
  final String title;
  final double score;
  final int votes;
  final String? avatarAsset;
}

class StageTimeline extends StatelessWidget {
  const StageTimeline({
    super.key,
    required this.stages,
    required this.currentStage,
    this.onTap,
  });

  final List<StageInfo> stages;
  final int currentStage;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        for (final stage in stages)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: stage.number == currentStage ? vh.bgSurfaceBlue : vh.bgBase,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: stage.number == currentStage ? vh.brandBlue : vh.border,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap == null ? null : () => onTap!(stage.number),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: switch (stage.status) {
                            'done' => vh.successGreen,
                            'active' => vh.brandBlue,
                            _ => vh.bgSurfaceBlue,
                          },
                        ),
                        alignment: Alignment.center,
                        child: stage.status == 'done'
                            ? Icon(Icons.check, color: vh.white, size: 20)
                            : Text(
                                '${stage.number}',
                                style: VhTypography.cardTitle(
                                  stage.status == 'active' ? vh.white : vh.textSecondary,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${stage.code} · ${stage.title}',
                              style: VhTypography.bodyStrong(vh.textPrimary),
                            ),
                            const SizedBox(height: 2),
                            Text(stage.dates, style: VhTypography.caption(vh.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: stage.status == 'active'
                              ? vh.brandBlue
                              : vh.bgSurfaceBlue,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          stage.status == 'done'
                              ? 'Done'
                              : stage.status == 'active'
                                  ? 'Active'
                                  : 'Stage ${stage.number}',
                          style: VhTypography.badge(
                            stage.status == 'active' ? vh.white : vh.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class VoteButton extends StatelessWidget {
  const VoteButton({
    super.key,
    required this.voted,
    required this.votes,
    required this.onTap,
    this.enabled = true,
  });

  final bool voted;
  final int votes;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Semantics(
      button: true,
      label: voted ? 'Voted, $votes votes' : 'Vote, $votes votes',
      child: Opacity(
        opacity: enabled ? 1 : 0.55,
        child: Material(
          color: voted ? vh.brandBlue : vh.bgSurfaceBlue,
          shape: const StadiumBorder(),
          child: InkWell(
            onTap: enabled && !voted ? onTap : null,
            customBorder: const StadiumBorder(),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    voted ? Icons.how_to_vote : Icons.how_to_vote_outlined,
                    size: 18,
                    color: voted ? vh.white : vh.brandBlue,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    voted ? 'Voted · $votes' : 'Vote · $votes',
                    style: VhTypography.caption(voted ? vh.white : vh.brandBlue)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LeaderboardList extends StatelessWidget {
  const LeaderboardList({
    super.key,
    required this.entries,
    this.highlightId,
    this.showVotes = true,
    this.showScores = true,
  });

  final List<LeadershipEntry> entries;
  final String? highlightId;
  final bool showVotes;
  final bool showScores;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: highlightId == entries[i].id ? vh.bgSurfaceBlue : vh.bgBase,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: highlightId == entries[i].id ? vh.brandBlue : vh.border,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '#${i + 1}',
                      style: VhTypography.cardTitle(
                        i < 3 ? vh.brandOrange : vh.textSecondary,
                      ),
                    ),
                  ),
                  VhAvatar(
                    image: entries[i].avatarAsset,
                    initials: entries[i].name,
                    size: 40,
                    ring: i == 0,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entries[i].name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VhTypography.bodyStrong(vh.textPrimary),
                        ),
                        Text(
                          entries[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: VhTypography.caption(vh.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (showScores)
                        Text(
                        entries[i].score.toStringAsFixed(1),
                        style: VhTypography.cardTitle(vh.brandBlue),
                      ),
                      if (showVotes)
                        Text(
                          '${entries[i].votes} votes',
                          style: VhTypography.caption(vh.textMuted).copyWith(fontSize: 11),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class ScorecardCriterion {
  const ScorecardCriterion(this.key, this.label, {this.max = 10});
  final String key;
  final String label;
  final int max;
}

class Scorecard extends StatelessWidget {
  const Scorecard({
    super.key,
    required this.criteria,
    required this.scores,
    required this.onChanged,
    this.enabled = true,
  });

  final List<ScorecardCriterion> criteria;
  final Map<String, int?> scores;
  final void Function(String key, int? value) onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final vh = context.vh;
    return Column(
      children: [
        for (final c in criteria)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: vh.bgBase,
                borderRadius: BorderRadius.circular(VhRadii.lg),
                border: Border.all(color: vh.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(c.label, style: VhTypography.bodyStrong(vh.textPrimary)),
                      ),
                      Text(
                        scores[c.key] == null ? 'Not scored' : '${scores[c.key]} / ${c.max}',
                        style: VhTypography.label(
                          scores[c.key] == null ? vh.textMuted : vh.brandBlue,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (var v = 0; v <= c.max; v++)
                        Semantics(
                          button: true,
                          selected: scores[c.key] == v,
                          label: '${c.label} $v',
                          child: InkWell(
                            onTap: enabled ? () => onChanged(c.key, v) : null,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: scores[c.key] == v ? vh.brandBlue : vh.bgSurfaceBlue,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$v',
                                style: VhTypography.caption(
                                  scores[c.key] == v ? vh.white : vh.textPrimary,
                                ).copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
