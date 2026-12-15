# 30-Day Computer-Aided Haskell Exam Study Plan (COMP2312)

**Scope:** **Full COMP2312 (Programming III) Curriculum — Weeks 1–12** (Lectures 1–33, Labs 1–4 & 6, Practice Sheets 1–3, `CEK Machine Rules.pdf`, Week 10 Graph PDFs, and `Sample Question Paper.pdf`), including Zippers, Indexed/Cyclic/Inductive Graphs, Applicative Functors, Equational Reasoning & Structural Induction, Evaluation Strategies (CBV/CBN/Laziness/`$!`), Untyped Lambda Calculus, CEK Machine Rules (R1–R5), Functional I/O, and Monoids / `Data.Ix`.  
**Master Reference:** See [SYNTAX_AND_TECHNIQUES.md](SYNTAX_AND_TECHNIQUES.md) for the complete deduplicated reference of all syntax, operator precedence, typeclasses, laws, proof templates, CEK rules, and exam patterns.  
**Format:** 30 daily self-contained study guides (`days/day-01.md`–`day-30.md`), each containing **Reading Material** (exact `slides/` PDFs), **How It Works** (with **Key Tricks for Today's Practice**), **Practice Questions** (**Predict Before Running**, **Debug the Broken Code**, **Edge Cases to Test**, GHCi verification checks, and collapsible **Solutions**), paired with `practise/DayXX.hs` starter stubs and `tests/TestDayXX.hs` automated checks where aligned, or self-contained GHCi drills for newly realigned topics.

---

## Computer-Aided Exam Strategy

Based on [Sample Question Paper.pdf](slides/Sample%20Question%20Paper/Sample%20Question%20Paper.pdf), the COMP2312 exam is **150 minutes (2.5 hours), closed-book on lab computers**, with **10 compulsory questions × `[10]` marks (100 total)**. You submit a single `.docx` or `.txt` file containing **both your `.hs` scripts and GHCi execution transcripts** for each question.

- **Daily Session Split (1.5–2.5 hours):**
  - **20% Reading & Prediction:** Review "How It Works" (and the cited `slides/` PDFs) and answer **Predict Before Running** before touching GHCi.
  - **60% Live Coding & Traces:** Open the day's mapped `practise/` stub or write a clean `.hs` script from scratch, fix **Debug the Broken Code**, and solve every problem—including hand-written induction proofs and CEK `(C | E | K)` traces where required.
  - **20% Automated Checks & GHCi Verification:** Run `./tests/run_day.sh XX` (when mapped to a stub), inspect types/fixities with `:t` / `:i`, test edge cases in GHCi, and log mistakes in [ERROR_LOG.md](ERROR_LOG.md).
- **Golden Rule:** Never copy-paste solutions without typing and breaking them yourself. Type errors and non-exhaustive pattern warnings are cheaper to learn now than under a 150-minute clock.

---

## How `practise/` & `tests/` Map to the Realigned 30 Days

The `practise/DayXX.hs` stubs and `tests/TestDayXX.hs` suites were originally authored before the full Weeks 1–12 slide alignment (when Monadic Parsing & State Monads were mistakenly included and Week 12 CEK/Monoids were omitted). Rather than breaking existing passing tests, each day guide specifies its exact practice target:

- **Direct-Match Stubs:** Days `01`, `03`, `05` (`Day04.hs`), `07` (`Day05.hs`), `08` (`Day06.hs`), `09` (`Day07.hs`), `10` (`Day08.hs` + `Day09.hs`), `11` (`Day10.hs`), `12` (`Day11.hs`), `14` (`Day13.hs`), `15` (`Day21.hs`), `17` (`Day14.hs`), `18` (`Day15.hs`), `19` (`Day16.hs` + `Day18.hs`), `21` (`Day20.hs`), and `27` (`Day27.hs` Tracks A–C).
- **Partial / Supplemented Stubs:** Days `02` (`Day02.hs`), `04` (`Day04.hs`), `06` (`Day02.hs`), `13` (`Day12.hs` + `Data.Array`/`Data.Graph` GHCi drills), `16` (`Day17.hs` + Sample Q9–Q10 preview), `20` (`Day19.hs` closures/CPS + CEK R1–R5 trace drills), `26` (`Day26.hs` Q1–Q4 + Week 10–12 mock questions), `28` (`Day28.hs` Q1–Q4 + Week 10–12 mock questions), and `29` (`Day29.hs` Drills 2, 3, 6 + GHC triage).
- **Self-Contained Realigned Days (Legacy Stubs Out of Scope):** `Day22.hs` (Monadic Parsing), `Day23.hs` (`State` Monad), `Day24.hs`, and `Day25.hs` contain legacy parser/monad stubs outside COMP2312 Weeks 1–12. Days **22–25** instead use **self-contained `.hs` & GHCi drills** covering Week 12 (`Monoid` / `Data.Ix`), Checkpoint 3 (Weeks 11–12), and full **Sample Question Paper Q1–Q10** walkthroughs.

```bash
# Check any starter module compiles with zero warnings:
ghc -Wall -Werror -fno-code -dynamic practise/Day01.hs

# Run a stub's automated edge-case suite (pass the DayXX number from the guide):
./tests/run_day.sh 01
# (equivalent to: runghc -Wall -Werror -ipractise tests/TestDay01.hs)
```

Track checkpoint and mock exam scores in [ERROR_LOG.md](ERROR_LOG.md) so [Day 27](days/day-27.md) targets your real bottlenecks.

---

## High-Yield GHCi Cheatsheet

| Command | Purpose | When to Use in Exam |
|---|---|---|
| `:l File.hs` / `:r` | Load / reload module | After every small edit |
| `:set -Wall` | Enable compiler warnings | Catch missing pattern matches & unused variables |
| `:t expr` | Show inferred type | Check function signatures before composing |
| `:i Name` | Inspect type/class/fixity | Check precedence (`infixl`/`infixr`) and available instances |
| `:sprint x` | Inspect evaluated thunks | Check laziness (`_` = unevaluated thunk) |
| `:set +s` | Show time & memory stats | Compare tail-recursive vs naive solutions |
| `Ctrl + C` | Abort infinite output | Escape accidental infinite stream printing |

---

## 30-Day Schedule & Progress Tracker

### Phase 1: Core Foundations, Recursion, Pattern Matching & Typeclasses (Weeks 1–4)

| Day | Focus | Syllabus Mapping | Practise / Test Target | Guide | Time | Conf (1–5) | Done |
|---:|---|---|---|---|---:|---:|---|
| 1 | Setup, Haskell Scripts & Basic Types | Week 1: Course Details, Install, Lec 1–3, Lab 1, Sheets 1–2 | `Day01.hs` (`run_day.sh 01`) | [Day 01](days/day-01.md) | | | [ ] |
| 2 | Static Types, Lists, Ranges & Tuples | Week 2: Lec 4–5, Lab 2, Sheet 3 | GHCi drills + `Day02.hs` (partial) | [Day 02](days/day-02.md) | | | [ ] |
| 3 | List Comprehensions & `zip` | Week 2: Lec 6, Lab 2 | `Day03.hs` (`run_day.sh 03`) | [Day 03](days/day-03.md) | | | [ ] |
| 4 | Mathematical Induction, Recursion & Guards | Week 3: Lec 7–9, Induction PDF, Lab 3 | `Day04.hs` (part 1) + GHCi/proof drills | [Day 04](days/day-04.md) | | | [ ] |
| 5 | Mutual Recursion, Tail Recursion & Accumulators | Week 4: Lec 10, Lab 4 | `Day04.hs` (`run_day.sh 04`) + Lab 4 drills | [Day 05](days/day-05.md) | | | [ ] |
| 6 | Standard Typeclasses & Pattern Matching | Week 4: Lec 11–12, Lab 4 | `Day02.hs` (`run_day.sh 02`) + GHCi drills | [Day 06](days/day-06.md) | | | [ ] |

### Phase 2: Higher-Order Functions, ADTs, Typeclasses, Trees & Zippers (Weeks 5–8)

| Day | Focus | Syllabus Mapping | Practise / Test Target | Guide | Time | Conf (1–5) | Done |
|---:|---|---|---|---|---:|---:|---|
| 7 | Currying, Partial Application, `zipWith`, `map`, `filter` & Folds | Week 5: Lec 13–15; Week 6: Lab 6 | `Day05.hs` (`run_day.sh 05`) + Lab 6 drills | [Day 07](days/day-07.md) | | | [ ] |
| 8 | `type`, `data`, Records & Recursive Types | Week 6: Lec 16–18 | `Day06.hs` (`run_day.sh 06`) + Record/AST drills | [Day 08](days/day-08.md) | | | [ ] |
| 9 | Defining Typeclasses (`class`/`instance`/`deriving`) & Trees | Week 7: Lec 19–21 | `Day07.hs` (`run_day.sh 07`) + RB-Tree/Tree drills | [Day 09](days/day-09.md) | | | [ ] |
| 10 | Tree Folds, Tree Maps & `Functor` (Kinds & Laws) | Week 8: Lec 22 (plus Tree HOFs) | `Day08.hs` + `Day09.hs` (`run_day.sh 08`/`09`) | [Day 10](days/day-10.md) | | | [ ] |
| 11 | Zippers: Navigating & Updating Immutable Trees | Week 8: Lec 23 | `Day10.hs` (`run_day.sh 10`) | [Day 11](days/day-11.md) | | | [ ] |
| 12 | Checkpoint 1: Weeks 1–8 Integration Timed Drill | Weeks 1–8 (Lec 1–23, Labs 1–6) | `Day11.hs` (`run_day.sh 11`) | [Day 12](days/day-12.md) | | | [ ] |

### Phase 3: Graphs (Indexed, Cyclic, Inductive) & Applicatives (Weeks 9–10)

| Day | Focus | Syllabus Mapping | Practise / Test Target | Guide | Time | Conf (1–5) | Done |
|---:|---|---|---|---|---:|---:|---|
| 13 | Indexed Graphs (`Data.Array`/`Data.Graph`) & Cyclic Graphs | Week 9: Lec 24; Week 10: Cyclic Graph PDF | `Day12.hs` (`run_day.sh 12`) + `Data.Graph`/`DLList` drills | [Day 13](days/day-13.md) | | | [ ] |
| 14 | Inductive Graphs (FGL: `Context`, `embed`, `(&)`, `match`, `gmap`) | Week 10: Lec 25 + 2 Inductive Graph PDFs | `Day13.hs` (`run_day.sh 13`) | [Day 14](days/day-14.md) | | | [ ] |
| 15 | Applicative Functors (`pure`, `(<*>)`, `(<$>)`, `ZipList`) | Week 10: Lec 26 | `Day21.hs` (`run_day.sh 21`) | [Day 15](days/day-15.md) | | | [ ] |
| 16 | Checkpoint 2: Weeks 9–10 Graphs & Applicatives Drill | Weeks 9–10 Integration | `Day17.hs` (`run_day.sh 17`) + Q9–Q10 preview | [Day 16](days/day-16.md) | | | [ ] |

### Phase 4: Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids (Weeks 11–12)

| Day | Focus | Syllabus Mapping | Practise / Test Target | Guide | Time | Conf (1–5) | Done |
|---:|---|---|---|---|---:|---:|---|
| 17 | Equational Reasoning & Structural Induction (Lists, Functors, Trees) | Week 11: Lec 27 | `Day14.hs` (`run_day.sh 14`) + written proofs | [Day 17](days/day-17.md) | | | [ ] |
| 18 | Evaluation Strategies (CBV/CBN), Laziness, Streams & `($!)` | Week 11: Lec 28–29 | `Day15.hs` (`run_day.sh 15`) + redex/`$!` drills | [Day 18](days/day-18.md) | | | [ ] |
| 19 | Untyped Lambda Calculus, Encodings, $\alpha$-Conv & $\beta$-Reduction AST | Week 11: Lec 30 | `Day16.hs` + `Day18.hs` (`run_day.sh 16`/`18`) | [Day 19](days/day-19.md) | | | [ ] |
| 20 | CEK Machine Rules (R1–R5), Lexical Closures & Continuations | Week 12: `CEK Machine Rules.pdf` | Self-contained CEK traces + `Day19.hs` (`run_day.sh 19`) | [Day 20](days/day-20.md) | | | [ ] |
| 21 | Functional I/O (`do`, `<-` vs `let`, `return`, `when`, `mapM_`, `forM`) | Week 12: Lec 32 | `Day20.hs` (`run_day.sh 20`) + `Control.Monad` I/O drills | [Day 21](days/day-21.md) | | | [ ] |
| 22 | `type` vs `newtype` vs `data`, `Monoid` Laws/Instances & `Data.Ix` | Week 12: Lec 33 | Self-contained `Data.Monoid` & `Data.Ix` GHCi drills | [Day 22](days/day-22.md) | | | [ ] |
| 23 | Checkpoint 3: Weeks 11–12 Integration Drill | Weeks 11–12 Integration | Self-contained proofs/CEK/I/O/Monoid drill | [Day 23](days/day-23.md) | | | [ ] |

### Phase 5: Sample Paper Walkthroughs, Timed Mocks & Exam Polishing

| Day | Focus | Syllabus Mapping | Practise / Test Target | Guide | Time | Conf (1–5) | Done |
|---:|---|---|---|---|---:|---:|---|
| 24 | Sample Question Paper Part I (Q1–Q6: Sort, I/O, ADTs, Euclid) | `Sample Question Paper.pdf` Q1–Q6 | Self-contained `.hs` + GHCi transcript drills | [Day 24](days/day-24.md) | | | [ ] |
| 25 | Sample Question Paper Part II (Q7–Q10: `altMap`, `balanced`, Graphs) | `Sample Question Paper.pdf` Q7–Q10 | Self-contained `.hs` + GHCi transcript drills | [Day 25](days/day-25.md) | | | [ ] |
| 26 | Full Timed Mock Exam #1 (150-Min Closed-Book Simulation) | Weeks 1–12 Full Coverage | `Day26.hs` (Q1–Q4) + Week 10–12 mock questions | [Day 26](days/day-26.md) | | | [ ] |
| 27 | Weak-Spot Deep Repair (Graphs, Zippers, Induction, CEK) | Targeted Weaknesses (`ERROR_LOG.md`) | `Day27.hs` (Tracks A–C) + targeted repairs | [Day 27](days/day-27.md) | | | [ ] |
| 28 | Full Timed Mock Exam #2 (150-Min Simulation, Weeks 7–12 Focus) | Weeks 1–12 Full Coverage | `Day28.hs` (Q1–Q4) + Week 10–12 mock questions | [Day 28](days/day-28.md) | | | [ ] |
| 29 | Speed Drills, GHC `-Wall` Error Triage & Transcript Formatting | Compiler & Submission Fluency | `Day29.hs` (Drills 2, 3, 6) + GHC triage | [Day 29](days/day-29.md) | | | [ ] |
| 30 | Light Review & Exam-Day Readiness | Quick Reference (`SYNTAX_AND_TECHNIQUES.md`) | Mental walkthrough & GHCi warm-up | [Day 30](days/day-30.md) | | | [ ] |
