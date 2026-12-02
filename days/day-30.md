[← Previous: Day 29](day-29.md) | [Index](../README.md)

# Day 30 — Light Review & Exam-Day Readiness

- **Phase:** 5 — Integration, Timed Mocks & Polishing
- **Target Time:** 45–60 minutes (light review only—save your mental energy!)

---

## 1. Reading Material

Skim this single-page summary and your personal notes. **Do not start new hard problems tonight.**

---

## 2. How It Works — High-Yield Exam Cheat Summary

### Typeclass Hierarchy
- **`Functor f`:** `fmap :: (a -> b) -> f a -> f b`
  - Laws: `fmap id == id`, `fmap (g . h) == fmap g . fmap h`
- **`Applicative f`:** `pure :: a -> f a`, `(<*>) :: f (a -> b) -> f a -> f b`
- **`Monad m`:** `(>>=) :: m a -> (a -> m b) -> m b`, `return :: a -> m b`
  - `do { x <- ma; f x }` $\equiv$ `ma >>= \x -> f x`
  - `do { ma; mb }` $\equiv$ `ma >> mb`

### Core Skeletons to Recall Instantly
- **`foldr`:** `foldr f v [] = v; foldr f v (x:xs) = f x (foldr f v xs)` (works on infinite lists when `f` is lazy in 2nd arg).
- **`foldTree`:** `foldTree f v Empty = v; foldTree f v (Node x l r) = f x (foldTree f v l) (foldTree f v r)`.
- **Zipper:** `LeftCrumb x r` saves parent + right subtree; `goUp (t, LeftCrumb x r : bs) = Just (Node x t r, bs)`.
- **Structural Induction:** Base case (`[]` / `Empty` / `Zero`) + State IH clearly + Substitute definitions step by step.
- **Lambda Calculus:** $(\lambda x.\, e_1)\, e_2 \to_\beta e_1[x := e_2]$; $\alpha$-rename bound variables before substituting if $FV(e_2)$ would be captured!
- **Closures:** `VClos x body closEnv` — apply using `eval ((x, va) : closEnv) body` (lexical scope!).
- **Parser:** `newtype Parser a = P (String -> [(a, String)])`; avoid left recursion (`expr ::= term '+' expr | term`).

---

## 3. Final Readiness Checklist

### 10-Minute Warm-Up Sanity Drill (Optional)
Before closing your laptop tonight, verify your environment in under 10 minutes:
1. Run one quick check via `./tests/run_day.sh 01` (or open GHCi with `:set -Wall`) to confirm `ghc` and `runghc` work smoothly.
2. Glance over your logged mistakes in [ERROR_LOG.md](../ERROR_LOG.md) and review the three checkpoints ([Day 11](day-11.md), [Day 17](day-17.md), [Day 24](day-24.md)) plus both mocks ([Day 26](day-26.md), [Day 28](day-28.md)).

### Exam-Day Checklist
- [ ] **Environment check:** Verify GHC/GHCi launches cleanly, editor uses spaces (no tabs), and you remember `:set -Wall`, `:t`, `:i`, `:r`, `:sprint`.
- [ ] **Exam strategy:**
  1. Read all questions first; bank easy marks (Weeks 1–5) quickly.
  2. Write explicit type signatures before function bodies.
  3. Test every function in GHCi on empty, singleton, and tricky cases (`[]`, `Empty`, `Nothing`, cycles, variable capture).
  4. If stuck on a compiler error for > 5 minutes, comment/stub with `undefined` and move on—return later with fresh eyes.
- [ ] **Rest well before the exam.** Clear thinking beats tired cramming in Haskell!
