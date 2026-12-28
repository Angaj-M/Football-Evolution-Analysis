# European Football Evolution (2015/16 - 2024/25)

An end-to-end sports analytics project examining **10 seasons and 18,011 matches** across Europe's top five domestic leagues-**Bundesliga, Premier League, Serie A, Ligue 1, and La Liga**-built with **Python**, **SQLite (`european_football.db`)**, and an interactive **5-page Power BI dashboard**.

---

## Executive Snapshot

Across 18,011 league matches (36,022 club appearances, 50,136 goals), the data highlights clear league identities, a measurable home-turf edge that collapsed in empty `20/21` stadiums, and sharply different officiating cultures.

| Metric | All 5 Leagues | Highest | Lowest |
| :--- | ---: | :--- | :--- |
| **Total Matches** | 18,011 | Premier League / Serie A / La Liga (3,800) | Bundesliga (3,060) |
| **Avg Goals / Match** | 2.784 | Bundesliga (3.056) | La Liga (2.623) |
| **Avg Shots / Match** | 24.62 | Bundesliga (25.77) | La Liga (23.63) |
| **Goal Conversion %** | 11.31% | Bundesliga (11.86%) | La Liga (11.10%) |
| **More-Shots Win %** | 48.47% | Premier League (52.44%) | La Liga (45.64%) |
| **Home Win % / Draw % / Away Win %** | 44.08% / 25.06% / 30.86% | La Liga Home (45.42%) | Serie A Home (42.66%) |
| **Home Advantage Gap (Home − Away)** | +13.22 pp | La Liga (+17.03 pp) | Serie A (+10.74 pp) |
| **Avg Fouls / Match** | 24.92 | La Liga (26.67) | Premier League (21.45) |
| **Avg Yellow Cards / Match** | 4.09 | La Liga (4.95) | Premier League (3.44) |
| **Avg Red Cards / Match** | 0.199 | Ligue 1 (0.257) | Premier League (0.120) |
| **Referee Strictness (Yellows / Foul)** | 0.164 | La Liga (0.185) | Ligue 1 (0.147) |

---

## Key Analytical Findings

* **Home advantage is real even below 50%:** Because draws account for **25.06%** of matches, the neutral baseline is around 37.4%, not 50%. Home teams win **44.08%** vs. **30.86%** away (**+13.22 pp**), taking **58.82%** of decisive matches.
* **Empty stadiums erased the crowd effect (`2020/21`):** During `COVID Empty (20/21)`, the Home Advantage Gap flipped negative in the **Premier League (-2.4 pp, down from +15.4 pp)** and **Ligue 1 (-0.3 pp, down from +17.4 pp)**, while falling sharply in Serie A (+12.9 → +7.1 pp), Bundesliga (+13.7 → +10.8 pp), and La Liga (+18.5 → +11.8 pp), before rebounding post-COVID.
* **Volume doesn't guarantee conversion:** In Serie A, **away** shot conversion (**11.41%**) narrowly edged **home** conversion (**11.37%**), yet home teams still out-won away teams **42.7% to 31.9%**-pointing to territorial control and shot volume rather than finishing efficiency.
* **Ligue 1's discipline paradox:** Ligue 1 ranks **4th in fouls** (25.31), **4th in yellow cards** (3.72), and **lowest in referee strictness** (0.147), yet leads Europe in **red cards at 0.257/match**-more than double the Premier League (**0.120/match**).
* **Elite club attacking benchmarks (min. 150 matches):** **Bayern Munich** leads in goals per match (**2.74**, 930 goals in 340 matches; 78.24% home win rate), followed by **Paris SG** (**2.52**, 16.20% conversion, 73.13% overall win rate), **Barcelona** (**2.39**), and **Man City** (**2.36**).

---

## Dashboard Tour (5 Pages)

All five pages share a locked 16:9 navigation header and synchronized **`League`**, **`Era`**, and **`Season`** slicers, with a **`Team`** slicer isolated to Page 5 to prevent cross-page filter conflicts.

### 1. Overview & League DNA
Weighted KPI strip, 10-year goals-per-match ranking, and a 12-metric League DNA heatmap matrix comparing all five leagues side by side.

![Overview and League DNA](Power_BI/Screenshots/01_overview_dna.png)

### 2. Goals, Attacking & Shot Dominance
Season-by-season goals and shots trend lines (with SOT, accuracy, and corners on hover), an animated `Play Axis` scatter plot comparing shot volume vs. conversion, and a `More-Shots Win %` chart anchored to a 50% benchmark.

![Goals and Attacking](Power_BI/Screenshots/02_goals_attacking.png)

### 3. Home Advantage & COVID-19 (`2020/21`)
Tracks home win trends across 10 seasons, isolates the Pre-COVID / COVID Empty / Post-COVID advantage gap, splits league outcomes into Home/Draw/Away shares, and compares home vs. away finishing efficiency.

![Home Advantage and COVID-19](Power_BI/Screenshots/03_home_advantage.png)

### 4. Discipline & Officiating
Monitors referee strictness (yellows per foul) by season alongside descending league rankings for fouls, yellow cards, and red cards per match.

![Discipline and Officiating](Power_BI/Screenshots/04_discipline.png)

### 5. Club Explorer
Interactive club profiler with a searchable `Team` slicer, six club-level KPI cards, a league-colored **Top 15 Attacking Clubs** chart (`min. 150 matches`), and a sortable **Club Leaderboard** covering all clubs matching active filters.

![Club Explorer](Power_BI/Screenshots/05_club_explorer.png)

---

## Architecture & Data Model

* **Data Processing & Validation (Python / Jupyter):** Cleaned 10 seasons of match-level records, engineered era labels (`Pre-COVID 15/16–19/20`, `COVID Empty 20/21`, `Post-COVID 21/22–24/25`), and verified aggregations before loading.
* **Relational Database (`european_football.db`):** SQLite database powering match-level and club-level views imported into Power BI.
* **Power BI Semantic Model (`Power_BI/European_Football_Evolution.pbix`):**
  * Dimension tables: `dim_league` (including custom `league_order` & `brand_color` hex codes), `dim_season` (`season_order` & `era_order`).
  * Fact tables: `matches_clean` (18,011 match rows for Pages 1-4) and `team_matches` (36,022 team-match rows for Page 5).
  * Organized `_Measures` table with **Match Metrics** and **Club Metrics** folders-all averages and percentages are match-weighted via `DIVIDE(...)` rather than averages of averages.

---

## Repository Contents

* `Data/` - Cleaned dataset and database files
* `Notebooks/` - Python data cleaning and exploration notebooks
* `SQL/` - SQL queries and analytical validation scripts
* `Visuals/` - Supporting charts and reports
* `Power_BI/European_Football.pbix` - Interactive Power BI Desktop report
* `Power_BI/European_Football_Evolution.pdf` - Static 5-page PDF export
* `Power_BI/Screenshots/` - High-resolution dashboard page images (`01`–`05`)
* `requirements.txt` - Python dependencies

To explore interactively, open `Power_BI/European_Football_Evolution.pbix` in Power BI Desktop (no external gateway required; use the **Team** dropdown search bar on Page 5 for quick club lookups).

---

## Data Notes & Edge Cases

* **Uneven league schedules:** The Bundesliga runs 18 teams (306 matches/season); Ligue 1 recorded 279 matches in `19/20` (curtailed season) and 306 matches in `23/24` and `24/25` after shifting to 18 teams.
* **Missing in-game stats (2 of 18,011 matches):** *Union Berlin 0-2 Bochum* (`24/25`) and *Bastia 0-3 Lyon* (`16/17`) lack shot/foul/card stats and are excluded safely from rate denominators.
* **Sample threshold:** The **Top 15 Attacking Clubs** bar chart filters to clubs with at least **150 matches** in the active window so single-season outliers do not skew multi-season rankings; the adjacent **Club Leaderboard** and KPI cards display all filtered clubs with no threshold.
* **Rounding note:** Weighted outcome segments rounded to 1 decimal place (e.g., Bundesliga `44.2% + 24.7% + 31.0%`) can visually sum to `99.9%` despite underlying unrounded shares totaling `100%`.
