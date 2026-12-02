# Timed Exam & GHC Error Log

Use this log during **Checkpoints** ([Day 11](days/day-11.md), [Day 17](days/day-17.md), [Day 24](days/day-24.md)) and **Mock Exams** ([Day 26](days/day-26.md), [Day 28](days/day-28.md)) so [Day 27 — Weak-Spot Deep Repair](days/day-27.md) targets real bottlenecks rather than guesswork.

---

## Score Summary

| Assessment | Date | Time Used | Score / 100 | `-Wall` Warnings | Top 1–2 Weaknesses |
|---|---|---:|---:|---:|---|
| [Checkpoint 1 (Day 11)](days/day-11.md) | | / 60 min | / 100 | | |
| [Checkpoint 2 (Day 17)](days/day-17.md) | | / 60 min | / 100 | | |
| [Checkpoint 3 (Day 24)](days/day-24.md) | | / 60 min | / 100 | | |
| [Mock Exam #1 (Day 26)](days/day-26.md) | | / 120 min | / 100 | | |
| [Mock Exam #2 (Day 28)](days/day-28.md) | | / 120 min | / 100 | | |

---

## Detailed Mistake & Compiler Friction Log

Copy a row whenever a bug costs you more than **3 minutes** or you fail an edge case:

| Day / Task | Symptom (GHC Error or Wrong Output) | Root Cause | Fix & Rule for Next Time | Resolved? |
|---|---|---|---|---|
| *Example: Day 10 / Q2* | *`goUp` swapped subtrees on `LeftCrumb`* | *Put focus `t` on right instead of left* | *Mnemonic: `LeftCrumb` means went left $\Rightarrow$ `Node x t r`* | [x] |
| | | | | [ ] |
| | | | | [ ] |
| | | | | [ ] |
| | | | | [ ] |
| | | | | [ ] |
| | | | | [ ] |

---

## Day 27 Repair Plan

Pick your slowest or lowest-scoring **3 modules** from the table above before starting [Day 27](days/day-27.md):

1. **Module 1:** ______________________ (Target: clean compile + pass tests in < 15 min)
2. **Module 2:** ______________________ (Target: clean compile + pass tests in < 15 min)
3. **Module 3:** ______________________ (Target: clean compile + pass tests in < 15 min)
