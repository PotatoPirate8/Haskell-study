[← Previous: Day 26](day-26.md) | [Index](../README.md) | [Next: Day 28 →](day-28.md)

# Day 27 — Weak-Spot Deep Repair

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Syllabus:** Targeted remediation based on Mock Exam #1 (Days 01–26)
- **Target Time:** 2 hours

---

## 1. Reading Material

Re-read **only** the 2–3 daily guides and lecture labs corresponding to what tripped you up in [Mock Exam #1](day-26.md). Common high-impact targets:
- **Zippers:** [Day 10](day-10.md)
- **Inductive Graphs / Cyclic Graphs:** [Day 12](day-12.md)–[Day 13](day-13.md)
- **Structural Induction:** [Day 14](day-14.md)
- **Capture-Avoiding Substitution / Closures / CPS:** [Day 18](day-18.md)–[Day 19](day-19.md)
- **Monadic Parsing / `State` Monad:** [Day 22](day-22.md)–[Day 23](day-23.md)

---

## 2. How It Works — Deliberate Repair Method

Don't just re-read what went wrong—**rebuild the exact mechanism from scratch 2–3 times**:
1. **Isolate the bottleneck:** Write down the *exact* step where you froze (e.g., *"I forgot how `Parser`'s `(<*>)` threads the remaining `String`"* or *"I mixed up `LeftCrumb` when going up"*).
2. **Trace a tiny 2-node/2-token example on paper** before coding.
3. **Code it twice from a blank file** until it compiles on the first or second try with `-Wall`.

---

## 3. Practice Questions (Choose Your Weakest 3 Modules)

### Repair Track A — Zippers & Trees
- Write a `TreeZipper` that tracks **only** `goLeft`, `goRight`, `goUp`, plus `deleteSubtree :: Zipper a -> Maybe (Zipper a)` (replaces current focus with `Empty` and moves up if possible).

### Repair Track B — Inductive Graphs & Cycles
- Implement `hasPathInd :: Node -> Node -> Gr a b -> Bool` using `match` (no explicit `visited` list!) and verify it terminates on a cycle with no path.

### Repair Track C — Capture-Avoiding Substitution & CPS
- Implement `subst` for `Term` and test the nested capture case `(λy. λz. x y z)[x := y z]`.
- Rewrite `filter :: (a -> Bool) -> [a] -> [a]` in CPS (`filterCPS`).

### Repair Track D — Monadic Parsing & `Alternative`
- Write a `Parser` for nested JSON-like integer lists `[1, [2, 3], []]` into `data Nest = NInt Int | NList [Nest]`.

### Repair Track E — Structural Induction
- Prove `foldr (:) ys xs == xs ++ ys` and `reverse (xs ++ ys) == reverse ys ++ reverse xs`.

<details>
<summary>Repair Completion Check</summary>

You are ready for Mock Exam #2 when you can write your chosen weak-spot modules from a blank file in under 15 minutes with zero `-Wall` warnings.

</details>
