-- European Top 5 Football Leagues Evolution Analysis (2015/16 - 2024/25)
-- Dialect:  SQLite 3
-- Database: Data/Processed/european_football.db
-- Table:    matches (18,011 rows across Premier League, La Liga,
--           Bundesliga, Serie A, and Ligue 1)
--
-- Data Notes:
--   * Bundesliga uses 18 teams (306 matches/season).
--   * Ligue 1 had 279 matches in 19/20 (COVID curtailment) and 306 matches
--     in 23/24 and 24/25 (switch to 18 teams).
--   * Two matches have NULL in-game stats (shots/SOT/corners/fouls/cards):
--       1. Union Berlin 0-2 Bochum  (Bundesliga, 24/25, 14/12/2024)
--       2. Bastia 0-3 Lyon          (Ligue 1,    16/17, 16/04/17)
--   * Ratios aggregate sums first (SUM(a) / NULLIF(SUM(b), 0)) across
--     matched non-NULL rows so missing stats do not skew rates.
-- ============================================================================


-- ============================================================================
-- 1. DATA AUDIT (COVERAGE & MISSING VALUES)
-- ============================================================================

-- 1a. Match counts per league and season
SELECT
    league,
    season,
    COUNT(*) AS total_matches
FROM matches
GROUP BY league, season
ORDER BY league, season;

-- 1b. Missing (NULL) value audit by league
SELECT
    league,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN total_goals IS NULL OR match_outcome IS NULL THEN 1 ELSE 0 END) AS missing_goals_outcome,
    SUM(CASE WHEN home_shots IS NULL OR away_shots IS NULL THEN 1 ELSE 0 END) AS missing_shots,
    SUM(CASE WHEN home_shots_on_target IS NULL OR away_shots_on_target IS NULL THEN 1 ELSE 0 END) AS missing_sot,
    SUM(CASE WHEN home_corners IS NULL OR away_corners IS NULL THEN 1 ELSE 0 END) AS missing_corners,
    SUM(CASE WHEN home_fouls IS NULL OR away_fouls IS NULL THEN 1 ELSE 0 END) AS missing_fouls,
    SUM(CASE WHEN home_yellow_cards IS NULL OR away_yellow_cards IS NULL THEN 1 ELSE 0 END) AS missing_yellow,
    SUM(CASE WHEN home_red_cards IS NULL OR away_red_cards IS NULL THEN 1 ELSE 0 END) AS missing_red
FROM matches
GROUP BY league
ORDER BY league;

-- 1c. Inspect specific matches missing in-game statistics
SELECT
    league, season, date, home_team, away_team,
    home_goals, away_goals, match_outcome,
    home_shots, home_fouls, home_yellow_cards
FROM matches
WHERE home_shots IS NULL
   OR away_shots IS NULL
   OR home_fouls IS NULL
   OR away_fouls IS NULL
   OR home_yellow_cards IS NULL
   OR away_yellow_cards IS NULL
ORDER BY league, season, date;


-- ============================================================================
-- 2. CORE ANALYTICAL VIEWS
-- ============================================================================

-- 2a. Goals Evolution
DROP VIEW IF EXISTS v_goals_summary;
CREATE VIEW v_goals_summary AS
SELECT
    league,
    season,
    COUNT(*) AS total_matches,
    SUM(total_goals) AS total_goals,
    ROUND(AVG(total_goals), 3) AS avg_goals_per_match,
    ROUND(AVG(home_goals), 3) AS avg_home_goals,
    ROUND(AVG(away_goals), 3) AS avg_away_goals
FROM matches
GROUP BY league, season
ORDER BY league, season;

-- 2b. Attacking Volume, Corners & Goal Conversion Efficiency
DROP VIEW IF EXISTS v_attacking_summary;
CREATE VIEW v_attacking_summary AS
SELECT
    league,
    season,
    ROUND(AVG(total_shots), 2) AS avg_shots_per_match,
    ROUND(AVG(total_shots_on_target), 2) AS avg_sot_per_match,
    ROUND(AVG(home_corners + away_corners), 2) AS avg_corners_per_match,
    ROUND(
        100.0 * SUM(CASE WHEN home_shots IS NOT NULL AND away_shots IS NOT NULL THEN total_goals END) /
        NULLIF(SUM(CASE WHEN home_shots IS NOT NULL AND away_shots IS NOT NULL THEN total_shots END), 0),
        2
    ) AS goal_conversion_pct,
    ROUND(
        100.0 * SUM(CASE WHEN home_shots_on_target IS NOT NULL AND away_shots_on_target IS NOT NULL THEN total_goals END) /
        NULLIF(SUM(CASE WHEN home_shots_on_target IS NOT NULL AND away_shots_on_target IS NOT NULL THEN total_shots_on_target END), 0),
        2
    ) AS sot_conversion_pct,
    ROUND(
        100.0 * SUM(CASE WHEN home_shots IS NOT NULL AND away_shots IS NOT NULL AND home_shots_on_target IS NOT NULL AND away_shots_on_target IS NOT NULL THEN total_shots_on_target END) /
        NULLIF(SUM(CASE WHEN home_shots IS NOT NULL AND away_shots IS NOT NULL AND home_shots_on_target IS NOT NULL AND away_shots_on_target IS NOT NULL THEN total_shots END), 0),
        2
    ) AS shot_accuracy_pct
FROM matches
GROUP BY league, season
ORDER BY league, season;

-- 2c. Home Advantage & Home vs. Away Goal Conversion
DROP VIEW IF EXISTS v_home_advantage;
CREATE VIEW v_home_advantage AS
SELECT
    league,
    season,
    COUNT(match_outcome) AS total_matches,
    SUM(CASE WHEN match_outcome = 'Home Win' THEN 1 ELSE 0 END) AS home_wins,
    SUM(CASE WHEN match_outcome = 'Away Win' THEN 1 ELSE 0 END) AS away_wins,
    SUM(CASE WHEN match_outcome = 'Draw' THEN 1 ELSE 0 END) AS draws,
    ROUND(100.0 * SUM(CASE WHEN match_outcome = 'Home Win' THEN 1 ELSE 0 END) / NULLIF(COUNT(match_outcome), 0), 2) AS home_win_pct,
    ROUND(100.0 * SUM(CASE WHEN match_outcome = 'Away Win' THEN 1 ELSE 0 END) / NULLIF(COUNT(match_outcome), 0), 2) AS away_win_pct,
    ROUND(100.0 * SUM(CASE WHEN match_outcome = 'Draw' THEN 1 ELSE 0 END) / NULLIF(COUNT(match_outcome), 0), 2) AS draw_pct,
    ROUND(AVG(home_goals), 3) AS avg_home_goals,
    ROUND(AVG(away_goals), 3) AS avg_away_goals,
    ROUND(AVG(goal_difference), 3) AS avg_home_goal_diff,
    ROUND(
        100.0 * SUM(CASE WHEN home_shots IS NOT NULL THEN home_goals END) /
        NULLIF(SUM(home_shots), 0),
        2
    ) AS home_conversion_pct,
    ROUND(
        100.0 * SUM(CASE WHEN away_shots IS NOT NULL THEN away_goals END) /
        NULLIF(SUM(away_shots), 0),
        2
    ) AS away_conversion_pct
FROM matches
GROUP BY league, season
ORDER BY league, season;

-- 2d. Discipline & Referee Strictness (Yellow Cards per Foul)
DROP VIEW IF EXISTS v_discipline;
CREATE VIEW v_discipline AS
SELECT
    league,
    season,
    ROUND(AVG(home_fouls + away_fouls), 2) AS avg_fouls_per_match,
    ROUND(AVG(home_yellow_cards + away_yellow_cards), 2) AS avg_yellow_cards,
    ROUND(AVG(home_red_cards + away_red_cards), 3) AS avg_red_cards,
    ROUND(AVG(home_yellow_cards + away_yellow_cards + home_red_cards + away_red_cards), 2) AS avg_total_cards,
    ROUND(
        1.0 * SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_yellow_cards IS NOT NULL AND away_yellow_cards IS NOT NULL THEN home_yellow_cards + away_yellow_cards END) /
        NULLIF(SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_yellow_cards IS NOT NULL AND away_yellow_cards IS NOT NULL THEN home_fouls + away_fouls END), 0),
        3
    ) AS referee_strictness_ratio,
    ROUND(
        100.0 * SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_yellow_cards IS NOT NULL AND away_yellow_cards IS NOT NULL THEN home_yellow_cards + away_yellow_cards END) /
        NULLIF(SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_yellow_cards IS NOT NULL AND away_yellow_cards IS NOT NULL THEN home_fouls + away_fouls END), 0),
        2
    ) AS yellow_per_100_fouls,
    ROUND(
        100.0 * SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_red_cards IS NOT NULL AND away_red_cards IS NOT NULL THEN home_red_cards + away_red_cards END) /
        NULLIF(SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_red_cards IS NOT NULL AND away_red_cards IS NOT NULL THEN home_fouls + away_fouls END), 0),
        2
    ) AS red_per_100_fouls
FROM matches
GROUP BY league, season
ORDER BY league, season;

-- 2e. Shot Dominance Over 10 Years (Outshooting Team Outcomes by Season)
DROP VIEW IF EXISTS v_shot_dominance_by_season;
CREATE VIEW v_shot_dominance_by_season AS
WITH match_flags AS (
    SELECT
        league,
        season,
        CASE
            WHEN home_shots > away_shots AND full_time_result = 'H' THEN 'Won'
            WHEN away_shots > home_shots AND full_time_result = 'A' THEN 'Won'
            WHEN home_shots > away_shots AND full_time_result = 'D' THEN 'Drew'
            WHEN away_shots > home_shots AND full_time_result = 'D' THEN 'Drew'
            WHEN home_shots > away_shots AND full_time_result = 'A' THEN 'Lost'
            WHEN away_shots > home_shots AND full_time_result = 'H' THEN 'Lost'
            ELSE 'Equal'
        END AS shot_dom_outcome
    FROM matches
    WHERE home_shots IS NOT NULL
      AND away_shots IS NOT NULL
      AND full_time_result IS NOT NULL
)
SELECT
    league,
    season,
    COUNT(*) AS valid_shot_matches,
    SUM(CASE WHEN shot_dom_outcome = 'Equal' THEN 1 ELSE 0 END) AS equal_shot_matches,
    SUM(CASE WHEN shot_dom_outcome != 'Equal' THEN 1 ELSE 0 END) AS outshot_matches,
    ROUND(
        100.0 * SUM(CASE WHEN shot_dom_outcome = 'Won' THEN 1 ELSE 0 END) /
        NULLIF(SUM(CASE WHEN shot_dom_outcome != 'Equal' THEN 1 ELSE 0 END), 0),
        2
    ) AS more_shots_win_pct,
    ROUND(
        100.0 * SUM(CASE WHEN shot_dom_outcome = 'Drew' THEN 1 ELSE 0 END) /
        NULLIF(SUM(CASE WHEN shot_dom_outcome != 'Equal' THEN 1 ELSE 0 END), 0),
        2
    ) AS more_shots_draw_pct,
    ROUND(
        100.0 * SUM(CASE WHEN shot_dom_outcome = 'Lost' THEN 1 ELSE 0 END) /
        NULLIF(SUM(CASE WHEN shot_dom_outcome != 'Equal' THEN 1 ELSE 0 END), 0),
        2
    ) AS more_shots_loss_pct
FROM match_flags
GROUP BY league, season
ORDER BY league, season;


-- ============================================================================
-- 3. 10-YEAR WEIGHTED LEAGUE SCORECARD
-- ============================================================================

WITH shot_flags AS (
    SELECT
        league,
        CASE
            WHEN (home_shots > away_shots AND full_time_result = 'H')
              OR (away_shots > home_shots AND full_time_result = 'A') THEN 'Won'
            WHEN home_shots = away_shots THEN 'Equal'
            ELSE 'NotWon'
        END AS outshot_result
    FROM matches
    WHERE home_shots IS NOT NULL
      AND away_shots IS NOT NULL
      AND full_time_result IS NOT NULL
),
shot_dom_agg AS (
    SELECT
        league,
        ROUND(
            100.0 * SUM(CASE WHEN outshot_result = 'Won' THEN 1 ELSE 0 END) /
            NULLIF(SUM(CASE WHEN outshot_result != 'Equal' THEN 1 ELSE 0 END), 0),
            2
        ) AS more_shots_win_pct
    FROM shot_flags
    GROUP BY league
)
SELECT
    m.league,
    COUNT(*) AS total_matches,
    ROUND(AVG(m.total_goals), 3) AS avg_goals,
    ROUND(AVG(m.total_shots), 2) AS avg_shots,
    ROUND(AVG(m.total_shots_on_target), 2) AS avg_sot,
    ROUND(AVG(m.home_corners + m.away_corners), 2) AS avg_corners,
    ROUND(
        100.0 * SUM(CASE WHEN m.home_shots IS NOT NULL AND m.away_shots IS NOT NULL THEN m.total_goals END) /
        NULLIF(SUM(CASE WHEN m.home_shots IS NOT NULL AND m.away_shots IS NOT NULL THEN m.total_shots END), 0),
        2
    ) AS goal_conv_pct,
    ROUND(
        100.0 * SUM(CASE WHEN m.home_shots_on_target IS NOT NULL AND m.away_shots_on_target IS NOT NULL THEN m.total_goals END) /
        NULLIF(SUM(CASE WHEN m.home_shots_on_target IS NOT NULL AND m.away_shots_on_target IS NOT NULL THEN m.total_shots_on_target END), 0),
        2
    ) AS sot_conv_pct,
    ROUND(
        100.0 * SUM(CASE WHEN m.home_shots IS NOT NULL AND m.away_shots IS NOT NULL AND m.home_shots_on_target IS NOT NULL AND m.away_shots_on_target IS NOT NULL THEN m.total_shots_on_target END) /
        NULLIF(SUM(CASE WHEN m.home_shots IS NOT NULL AND m.away_shots IS NOT NULL AND m.home_shots_on_target IS NOT NULL AND m.away_shots_on_target IS NOT NULL THEN m.total_shots END), 0),
        2
    ) AS shot_accuracy_pct,
    ROUND(100.0 * SUM(CASE WHEN m.match_outcome = 'Home Win' THEN 1 ELSE 0 END) / COUNT(m.match_outcome), 2) AS home_win_pct,
    ROUND(100.0 * SUM(CASE WHEN m.match_outcome = 'Away Win' THEN 1 ELSE 0 END) / COUNT(m.match_outcome), 2) AS away_win_pct,
    ROUND(100.0 * SUM(CASE WHEN m.match_outcome = 'Draw' THEN 1 ELSE 0 END) / COUNT(m.match_outcome), 2) AS draw_pct,
    ROUND(AVG(m.home_fouls + m.away_fouls), 2) AS avg_fouls,
    ROUND(AVG(m.home_yellow_cards + m.away_yellow_cards), 2) AS avg_yellows,
    ROUND(AVG(m.home_red_cards + m.away_red_cards), 3) AS avg_reds,
    ROUND(
        1.0 * SUM(CASE WHEN m.home_fouls IS NOT NULL AND m.away_fouls IS NOT NULL AND m.home_yellow_cards IS NOT NULL AND m.away_yellow_cards IS NOT NULL THEN m.home_yellow_cards + m.away_yellow_cards END) /
        NULLIF(SUM(CASE WHEN m.home_fouls IS NOT NULL AND m.away_fouls IS NOT NULL AND m.home_yellow_cards IS NOT NULL AND m.away_yellow_cards IS NOT NULL THEN m.home_fouls + m.away_fouls END), 0),
        3
    ) AS ref_strictness,
    s.more_shots_win_pct
FROM matches m
JOIN shot_dom_agg s ON m.league = s.league
GROUP BY m.league, s.more_shots_win_pct
ORDER BY avg_goals DESC;


-- ============================================================================
-- 4. ERA COMPARISON (PRE-COVID vs. 20/21 EMPTY STADIUMS vs. POST-COVID)
-- ============================================================================

-- 4a. League metrics split by era
SELECT
    league,
    CASE
        WHEN season IN ('15/16', '16/17', '17/18', '18/19', '19/20') THEN '1. Pre-COVID (15/16-19/20)'
        WHEN season = '20/21' THEN '2. COVID Empty (20/21)'
        ELSE '3. Post-COVID (21/22-24/25)'
    END AS era,
    COUNT(*) AS matches,
    ROUND(AVG(total_goals), 3) AS avg_goals,
    ROUND(AVG(total_shots), 2) AS avg_shots,
    ROUND(
        100.0 * SUM(CASE WHEN home_shots IS NOT NULL AND away_shots IS NOT NULL THEN total_goals END) /
        NULLIF(SUM(CASE WHEN home_shots IS NOT NULL AND away_shots IS NOT NULL THEN total_shots END), 0),
        2
    ) AS goal_conv_pct,
    ROUND(100.0 * SUM(CASE WHEN match_outcome = 'Home Win' THEN 1 ELSE 0 END) / COUNT(match_outcome), 2) AS home_win_pct,
    ROUND(100.0 * SUM(CASE WHEN match_outcome = 'Away Win' THEN 1 ELSE 0 END) / COUNT(match_outcome), 2) AS away_win_pct,
    ROUND(
        1.0 * SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_yellow_cards IS NOT NULL AND away_yellow_cards IS NOT NULL THEN home_yellow_cards + away_yellow_cards END) /
        NULLIF(SUM(CASE WHEN home_fouls IS NOT NULL AND away_fouls IS NOT NULL AND home_yellow_cards IS NOT NULL AND away_yellow_cards IS NOT NULL THEN home_fouls + away_fouls END), 0),
        3
    ) AS ref_strictness
FROM matches
GROUP BY league, era
ORDER BY league, era;

-- 4b. 10-year Home vs. Away goal conversion %
SELECT
    league,
    ROUND(100.0 * SUM(CASE WHEN home_shots IS NOT NULL THEN home_goals END) / NULLIF(SUM(home_shots), 0), 2) AS home_conv_pct,
    ROUND(100.0 * SUM(CASE WHEN away_shots IS NOT NULL THEN away_goals END) / NULLIF(SUM(away_shots), 0), 2) AS away_conv_pct
FROM matches
GROUP BY league
ORDER BY league;


-- ============================================================================
-- 5. BIGGEST SEASON-OVER-SEASON SWINGS (LAG WINDOW FUNCTION)
-- ============================================================================

WITH yoy AS (
    SELECT
        g.league,
        g.season,
        g.avg_goals_per_match,
        ROUND(g.avg_goals_per_match - LAG(g.avg_goals_per_match) OVER (PARTITION BY g.league ORDER BY g.season), 3) AS goal_yoy_diff,
        h.home_win_pct,
        ROUND(h.home_win_pct - LAG(h.home_win_pct) OVER (PARTITION BY h.league ORDER BY h.season), 2) AS home_win_yoy_diff
    FROM v_goals_summary g
    JOIN v_home_advantage h
      ON g.league = h.league AND g.season = h.season
)
SELECT *
FROM yoy
WHERE goal_yoy_diff IS NOT NULL
ORDER BY ABS(goal_yoy_diff) DESC
LIMIT 12;


-- ============================================================================
-- 6. TOP 15 ATTACKING CLUBS ACROSS THE DECADE (UNION ALL + RANK)
-- ============================================================================

WITH team_matches AS (
    SELECT
        league,
        home_team AS team,
        1 AS is_home,
        home_goals AS goals_for,
        away_goals AS goals_against,
        home_shots AS shots_for,
        home_yellow_cards AS yellows,
        home_red_cards AS reds,
        CASE WHEN full_time_result = 'H' THEN 1 ELSE 0 END AS is_win,
        CASE WHEN full_time_result = 'D' THEN 1 ELSE 0 END AS is_draw
    FROM matches
    UNION ALL
    SELECT
        league,
        away_team AS team,
        0 AS is_home,
        away_goals AS goals_for,
        home_goals AS goals_against,
        away_shots AS shots_for,
        away_yellow_cards AS yellows,
        away_red_cards AS reds,
        CASE WHEN full_time_result = 'A' THEN 1 ELSE 0 END AS is_win,
        CASE WHEN full_time_result = 'D' THEN 1 ELSE 0 END AS is_draw
    FROM matches
),
club_stats AS (
    SELECT
        league,
        team,
        COUNT(*) AS total_matches,
        SUM(goals_for) AS goals_scored,
        ROUND(AVG(goals_for), 2) AS avg_goals_for,
        ROUND(
            100.0 * SUM(CASE WHEN shots_for IS NOT NULL THEN goals_for END) /
            NULLIF(SUM(shots_for), 0),
            2
        ) AS goal_conv_pct,
        ROUND(100.0 * SUM(is_win) / COUNT(*), 2) AS win_pct,
        ROUND(100.0 * SUM(CASE WHEN is_home = 1 AND is_win = 1 THEN 1 ELSE 0 END) / NULLIF(SUM(is_home), 0), 2) AS home_win_pct,
        ROUND(AVG(yellows + reds), 2) AS avg_cards_per_match
    FROM team_matches
    GROUP BY league, team
    HAVING COUNT(*) >= 150
),
ranked AS (
    SELECT
        RANK() OVER (ORDER BY avg_goals_for DESC) AS scoring_rank,
        *
    FROM club_stats
)
SELECT *
FROM ranked
WHERE scoring_rank <= 15
ORDER BY scoring_rank;