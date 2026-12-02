# 30-Day Computer-Aided Haskell Exam Study Plan

**Scope:** Weeks 1–10 (Haskell topics only; excludes Week 10 Java lambdas/closures and Weeks 11–12).  
**Format:** 30 daily self-contained study guides, each containing **Reading Material**, **How It Works** (with **Key Tricks for Today's Practice**), **Practice Questions** (including **Predict Before Running**, **Debug the Broken Code**, **Edge Cases to Test**, GHCi verification checks, and collapsible **Solutions**), plus standalone starter stubs in `practise/` and edge-case tests in `tests/`.

---

## Computer-Aided Exam Strategy

In a computer-aided exam, GHC and GHCi are your sharpest tools—if you know how to read types and debug fast.

- **Daily Session Split (1.5–2.5 hours):**
  - **20% Reading & Prediction:** Review "How It Works" and answer the **Predict Before Running** checks before touching GHCi.
  - **60% Live Coding (Starter Stubs):** Open `practise/DayXX.hs` (not notes!), fix the **Debug the Broken Code** snippet, and implement each function.
  - **20% Automated Checks & Edge Cases:** Run `./tests/run_day.sh XX` (or `runghc -Wall -Werror -ipractise tests/TestDayXX.hs`), inspect types with `:t` / `:i`, and log any slow mistakes in [ERROR_LOG.md](ERROR_LOG.md).
- **Golden Rule:** Never copy-paste solutions without typing and breaking them yourself. Type errors are cheaper to learn now than during the exam.

---

## Running Starter Stubs & Automated Tests

Every practice day (Days 01–29) has a standalone starter template in `practise/DayXX.hs` and an edge-case test suite in `tests/TestDayXX.hs`:

```bash
# Check a single day's starter module compiles with zero warnings:
ghc -Wall -Werror -fno-code -dynamic practise/Day01.hs

# Run a single day's automated edge-case suite:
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

---

## 30-Day Schedule & Progress Tracker

### Phase 1: Core Foundations & Fluency (Weeks 1–4)

| Day | Focus | Syllabus Mapping | Guide | Time | Confidence (1–5) | Done |
|---:|---|---|---|---:|---:|---|
| 1 | Setup, Scripts & Basic Types | Week 1: Lec 1–3, Lab 1–2 | [Day 01](days/day-01.md) | | | [ ] |
| 2 | Operators, Polymorphism, Pattern Matching & Functions | Week 2: Lec 4–6, Lab 3–4 | [Day 02](days/day-02.md) | | | [ ] |
| 3 | List Comprehensions & `zip` | Week 3: Lec 7–9, Lab 5–6 | [Day 03](days/day-03.md) | | | [ ] |
| 4 | Recursion & Tail Recursion | Week 3: Lec 7–9, Lab 5–6 | [Day 04](days/day-04.md) | | | [ ] |
| 5 | Higher-Order Functions & Folds | Week 4: Lec 10–12, Lab 7–8 | [Day 05](days/day-05.md) | | | [ ] |
| 6 | Custom Types, `newtype` & Recursive Types | Week 4: Lec 10–12, Lab 7–8 | [Day 06](days/day-06.md) | | | [ ] |

### Phase 2: Typeclasses, Trees, Functors & Zippers (Week 5)

| Day | Focus | Syllabus Mapping | Guide | Time | Confidence (1–5) | Done |
|---:|---|---|---|---:|---:|---|
| 7 | Defining Typeclasses & Trees | Week 5: Lec 13–15, Lab 9–10 | [Day 07](days/day-07.md) | | | [ ] |
| 8 | Abstract Syntax Trees & Tree HOFs | Week 5: Lec 13–15, Lab 9–10 | [Day 08](days/day-08.md) | | | [ ] |
| 9 | Functors & Functor Laws | Week 5: Lec 13–15, Lab 9–10 | [Day 09](days/day-09.md) | | | [ ] |
| 10 | Zippers (List & Tree Contexts) | Week 5: Lec 13–15, Lab 9–10 | [Day 10](days/day-10.md) | | | [ ] |
| 11 | Checkpoint 1: Assessment 1 Timed Drill | Weeks 1–5 Integration | [Day 11](days/day-11.md) | | | [ ] |

### Phase 3: Graphs, Proofs, Laziness & Lambda Calculus (Weeks 6–7)

| Day | Focus | Syllabus Mapping | Guide | Time | Confidence (1–5) | Done |
|---:|---|---|---|---:|---:|---|
| 12 | Graphs & Cyclic Graphs | Week 6: Lec 16–18, Lab 11–12 | [Day 12](days/day-12.md) | | | [ ] |
| 13 | Inductive Graphs | Week 6: Lec 16–18, Lab 11–12 | [Day 13](days/day-13.md) | | | [ ] |
| 14 | Equational Reasoning & Structural Induction | Week 6–7: Lec 16–21, Lab 11–14 | [Day 14](days/day-14.md) | | | [ ] |
| 15 | Evaluation Strategies (CBV/CBN) & Laziness | Week 7: Lec 19–21, Lab 13–14 | [Day 15](days/day-15.md) | | | [ ] |
| 16 | Lambda Calculus ($\alpha$, $\beta$, Normal Forms) | Week 7: Lec 19–21, Lab 13–14 | [Day 16](days/day-16.md) | | | [ ] |
| 17 | Checkpoint 2: Assessment 2 Timed Drill | Weeks 6–7 Integration | [Day 17](days/day-17.md) | | | [ ] |

### Phase 4: Interpreters, I/O, Parsing, Applicatives & Monads (Weeks 8–10)

| Day | Focus | Syllabus Mapping | Guide | Time | Confidence (1–5) | Done |
|---:|---|---|---|---:|---:|---|
| 18 | Implementing Beta Reduction & Evaluation | Week 8: Lec 22–24, Lab 15–16 | [Day 18](days/day-18.md) | | | [ ] |
| 19 | Environments, Closures & Continuations | Week 8: Lec 22–24, Lab 15–16 | [Day 19](days/day-19.md) | | | [ ] |
| 20 | I/O in Haskell & Hangman | Week 9: Lec 25–27, Lab 17–18 | [Day 20](days/day-20.md) | | | [ ] |
| 21 | Applicatives (Class & Examples) | Week 9–10: Lec 25–30, Lab 17–20 | [Day 21](days/day-21.md) | | | [ ] |
| 22 | Monadic Parsing | Week 9: Lec 25–27, Lab 17–18 | [Day 22](days/day-22.md) | | | [ ] |
| 23 | Monads (Class, Laws & Examples) | Week 10: Lec 28–30, Lab 19–20 | [Day 23](days/day-23.md) | | | [ ] |
| 24 | Checkpoint 3: Assessment 3 Timed Drill | Weeks 8–10 Integration | [Day 24](days/day-24.md) | | | [ ] |

### Phase 5: Integration, Timed Mocks & Polishing

| Day | Focus | Scope | Guide | Time | Confidence (1–5) | Done |
|---:|---|---|---|---|---:|---|
| 25 | Cross-Topic Synthesis (Parser + AST + Env) | Weeks 4–10 | [Day 25](days/day-25.md) | | | [ ] |
| 26 | Full Timed Mock Exam #1 | Weeks 1–10 | [Day 26](days/day-26.md) | | | [ ] |
| 27 | Weak-Spot Deep Repair | Targeted Weaknesses | [Day 27](days/day-27.md) | | | [ ] |
| 28 | Full Timed Mock Exam #2 | Weeks 1–10 | [Day 28](days/day-28.md) | | | [ ] |
| 29 | Speed Drills & GHC Error Triage | Compiler Fluency | [Day 29](days/day-29.md) | | | [ ] |
| 30 | Light Review & Exam-Day Readiness | Quick Reference | [Day 30](days/day-30.md) | | | [ ] |
