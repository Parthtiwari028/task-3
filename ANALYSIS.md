# Shiptivitas Task 3 — Analytics findings

## Objective
Measure daily active users (DAU) before and after the Kanban Board release and count actual status changes per card.

## Dataset and method
- Source: supplied `shiptivity.db` / `shiptivity.dump` from the task repository.
- Release date specified in the project README: **2018-06-02**.
- Login records: **4060**.
- Cards: **200**.
- Card history rows: **486**.
- Login observation window: **2018-02-03 to 2019-02-01** (364 calendar days).
- DAU is the count of distinct `user_id` values with at least one login on a calendar day. Days without logins are included as zero.
- Status changes exclude the 200 initial card-creation history rows whose `oldStatus` is NULL.

## 1. Daily active users

| Period | Calendar days | Average DAU |
|---|---:|---:|
| Before release (2018-02-03 to 2018-06-01) | 119 | 3.35 |
| On/after release (2018-06-02 to 2019-02-01) | 245 | 11.79 |

Average DAU increased from **3.35** to **11.79**, a relative increase of **251.7%**.

![Daily active users before and after Kanban release](dau_before_after.svg)

Interpretation: the dataset shows a substantial increase in average DAU after the release. This is a before/after association, not proof that the Kanban release caused the increase. Seasonality, acquisition, marketing, and other product changes could also contribute. A controlled experiment or cohort analysis would be needed to estimate causality.

## 2. Status changes by card

- Card records: **200**
- Actual status-change events: **286**
- Cards with at least one status change: **162**
- Cards with no recorded status changes: **38**

![Top 20 cards by number of status changes](card_status_changes_top20.svg)

Status transition breakdown:
- `backlog -> in-progress`: **167**
- `in-progress -> complete`: **103**
- `complete -> in-progress`: **5**
- `in-progress -> backlog`: **11**

The most frequently changed card is **Kutch-Mueller** (card ID 187), with **5** status changes. Frequent changes can indicate active work, unclear requirements, or cards moving back and forth; inspect the underlying card context before treating this as a problem.

## 3. Three actionable product ideas

### Idea 1 — Stale-card reminders
- **Hypothesis:** Users are more likely to return and complete work when they receive a timely reminder about a card that has not moved.
- **Expected impact:** Target a 10% increase in the share of in-progress cards moved to complete within seven days of a reminder. This is a proposed experiment target, not a measured result.
- **Feature:** Let users opt in to reminders when a card remains in the same status for a configurable period (for example, three days). Include a direct link to the card and avoid repeated notifications.

### Idea 2 — Card activity timeline and change reason
- **Hypothesis:** Making status history and the reason for a change visible will reduce avoidable back-and-forth movements.
- **Expected impact:** Target a 15% reduction in status reversals (for example, complete → in-progress or in-progress → backlog) over four weeks. This is a proposed experiment target.
- **Feature:** Add a chronological activity panel showing old status, new status, timestamp, actor, and an optional short reason for each change.

### Idea 3 — Personalized daily work digest
- **Hypothesis:** A concise daily summary of assigned and recently changed cards gives users a reason to revisit the product.
- **Expected impact:** Target a 5% increase in 7-day returning users among users who opt in. This is a proposed experiment target.
- **Feature:** Provide an in-app or email digest of overdue cards, cards awaiting action, recent completions, and high-priority work. Allow users to choose delivery frequency.

## 4. Files
- `answer.sql`: SQLite queries for daily DAU, period averages, and status changes by card.
- `dau_daily.csv`: daily DAU values used in the first graph.
- `card_status_changes.csv`: status-change count for all cards, including zero-change cards.
- `dau_before_after.svg`: DAU time-series graph with release marker.
- `card_status_changes_top20.svg`: graph of the 20 cards with the most status changes.

## Reproduction
From the repository root, run:

```bash
sqlite3 shiptivity.db < answer.sql
```

The first query returns daily DAU, the second returns the two period averages, and the third returns status-change counts for every card.
