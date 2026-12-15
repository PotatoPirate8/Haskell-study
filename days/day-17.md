[← Day 16](day-16.md) | [Index](../README.md) | [Day 18 →](day-18.md)

# Day 17 — Equational Reasoning & Structural Induction (Lists, Functors, Trees)

- **Phase:** 4 — Proofs, Laziness, Lambda Calculus, CEK Machine, I/O & Monoids
- **Syllabus:** Week 11 (`Haskell_Lecture_27.pdf`)
- **Slides & PDFs:** [Haskell_Lecture_27.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_27.pdf)
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md](../SYNTAX_AND_TECHNIQUES.md) (§8.2)
- **Target Time:** 2 hours

---

## 1. Reading Material

- **Course Notes:** [Haskell_Lecture_27.pdf](../slides/Week%2011%20Lectures/Haskell_Lecture_27.pdf) (*Equational Reasoning & Structural Induction*).
- **Master Reference:** [SYNTAX_AND_TECHNIQUES.md §8.2](../SYNTAX_AND_TECHNIQUES.md#82-equational-reasoning--structural-induction-w11-l27).
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton, 2nd ed.): Ch. 16 (*Reasoning About Programs*).

---

## 2. How It Works

### Equational Reasoning & Referential Transparency
Because pure Haskell functions have **no side effects**, `f x` always denotes the exact same mathematical value, so `f x = rhs` acts as a true algebraic equation. **Equational reasoning** proves program properties by *"replacing equals with equals"*:
1. Start from one side (LHS).
2. Unfold definitions (substitute arguments into equations).
3. Apply algebraic properties (commutativity, associativity, distributivity), lemmas, or an inductive hypothesis.
4. Arrive at the RHS.

### Function Extensionality
How do we prove `map id = id` or `map (g . h) = map g . map h` when functions cannot be compared directly with `(==)`?
$$\textbf{Function Extensionality:}\quad \text{If } \forall x.\; f\; x = g\; x,\; \text{then } f = g.$$
We prove the pointwise equality `f xs = g xs` for an arbitrary `xs` by structural induction, then conclude `f = g` at the meta-level.

### Structural Induction Templates
Structural induction generalizes mathematical induction to any algebraic `data` type—**one case per constructor**:

1. **Lists (`[]` and `x : xs`):**
   - **Base case:** Prove $P([])$.
   - **Inductive hypothesis (IH):** Assume $P(xs)$ holds for arbitrary tail $xs$.
   - **Inductive step:** Using definitions, lemmas, and IH, prove $P(x : xs)$.

2. **Binary Trees (`data Tree a = Leaf a | Node a (Tree a) (Tree a)` or `Empty | Node a (Tree a) (Tree a)`):**
   - **Base case:** Prove $P(\text{Leaf } a)$ (or $P(\text{Empty})$).
   - **Inductive hypotheses (IH):** Assume **both** $P(l)$ and $P(r)$ hold for subtrees $l$ and $r$.
   - **Inductive step:** Prove $P(\text{Node } a\; l\; r)$.

### The 3 Signature Proofs from Lecture 27

#### Proof A: `reverse (reverse xs) = xs` (Involutive Property)
Given:
```haskell
reverse []     = []                    -- (rev.1)
reverse (x:xs) = reverse xs ++ [x]     -- (rev.2)

[]     ++ ys = ys                      -- (app.1)
(x:xs) ++ ys = x : (xs ++ ys)          -- (app.2)
```
Trying the inductive step directly produces `reverse (reverse xs ++ [x])`, which gets stuck unless we prove **3 helper lemmas** (all by list induction):
1. **Right identity of `(++)`:** `ys ++ [] = ys`
2. **Associativity of `(++)`:** `(as ++ bs) ++ cs = as ++ (bs ++ cs)`
3. **Distributivity of `reverse` over `(++)`:** `reverse (xs ++ ys) = reverse ys ++ reverse xs`

With Lemma 3 + IH (`reverse (reverse xs) = xs`):
$$\begin{aligned}
\text{reverse (reverse (x:xs))}
&= \text{reverse (reverse xs ++ [x])} && \text{(rev.2)} \\
&= \text{reverse [x] ++ reverse (reverse xs)} && \text{(Lemma 3)} \\
&= \text{[x] ++ xs} && \text{(rev.2, rev.1, Lemma 1, IH)} \\
&= \text{x : ([] ++ xs) = x : xs} && \text{(app.2, app.1)}
\end{aligned}$$

#### Proof B: List `Functor` Laws
1. **`map id xs = id xs`:**
   - Base (`[]`): `map id [] = [] = id []`.
   - Step (`x:xs`), IH `map id xs = id xs`: `map id (x:xs) = id x : map id xs = x : id xs = x : xs = id (x:xs)`.
2. **`map (g . h) xs = (map g . map h) xs`:**
   - Base (`[]`): `map (g . h) [] = [] = map g [] = map g (map h []) = (map g . map h) []`.
   - Step (`x:xs`), IH `map (g . h) xs = (map g . map h) xs`:
     `map (g . h) (x:xs) = (g . h) x : map (g . h) xs = g (h x) : (map g . map h) xs = g (h x) : map g (map h xs) = map g (h x : map h xs) = map g (map h (x:xs)) = (map g . map h) (x:xs)`.

#### Proof C: Tree Bound `leaves t <= 2^(height t)`
For `data Tree a = Leaf a | Node a (Tree a) (Tree a)` with `height (Leaf _) = 1`, `height (Node _ l r) = 1 + max (height l) (height r)`, `leaves (Leaf _) = 1`, `leaves (Node _ l r) = leaves l + leaves r`:
- **Base (`Leaf a`):** `leaves (Leaf a) = 1 <= 2 = 2^1 = 2^(height (Leaf a))`.
- **Step (`Node a l r`):** Assume `leaves l <= 2^(height l)` and `leaves r <= 2^(height r)`. Let $m = \max(\text{height } l, \text{height } r)$:
  $$\text{leaves (Node a l r)} = \text{leaves } l + \text{leaves } r \le 2^{\text{height } l} + 2^{\text{height } r} \le 2^m + 2^m = 2 \cdot 2^m = 2^{1 + m} = 2^{\text{height (Node a l r)}}.$$

### Key Tricks & Pitfalls
- **Slide Typo Warning (Lecture 27, Slide 32):** The slide writes `height :: Tree -> Int` and `leaves :: Tree -> Int` omitting the type parameter `a`. Always write `Tree a -> Int`.
- **State every IH explicitly in exams:** Markers deduct marks if you skip writing `"Assume P(xs) holds for arbitrary xs"` or omit justifying which equation/lemma each step uses (`by (app.2)`, `by IH`).
- **Generalizing before induction (`revAcc xs acc = reverse xs ++ acc`):** You cannot prove `revAcc xs [] = reverse xs` directly by induction on `xs` because the accumulator changes from `[]` to `[x]`! Prove the **generalized** claim `∀ acc. revAcc xs acc = reverse xs ++ acc` first, then plug in `acc = []`!

---

## 3. Practice Questions

> **Starter File:** [Day14.hs](../practise/Day14.hs) | **Run Tests:** `./tests/run_day.sh 14` (**Direct Match** for property checks — plus the 3 full written structural induction proofs below!)

0. **Predict Before Running:** Without writing code, predict:
   - What lemma is needed in the base case of `reverse (xs ++ ys) = reverse ys ++ reverse xs`?
   - Why does trying to prove `revAcc xs [] = reverse xs` without generalizing `[]` to `acc` get stuck at the inductive step?
   - For `data Tree a = Empty | Node a (Tree a) (Tree a)`, what does `inorder (mirror t)` equal in terms of `inorder t`?
   <details>
   <summary>Prediction Answers</summary>

   - Right identity of `(++)`: `reverse ([] ++ ys) = reverse ys`, whereas RHS is `reverse ys ++ reverse [] = reverse ys ++ []`, requiring `zs ++ [] = zs`.
   - At step `x:xs`, `revAcc (x:xs) [] = revAcc xs [x]`, which has `[x]` as the accumulator—not `[]`—so the ungeneralized IH does not apply!
   - `reverse (inorder t)`.

   </details>

1. **Sanity-Check Properties (`Day14.hs`):** Implement `prop_appAssoc`, `prop_mapFusion`, `prop_mirrorMirror`, `prop_sizeMirror`, `prop_inorderMirror`, and `prop_revAcc`.
2. **Written Proof 1 (List Induction + Lemma):** Write out the complete structural induction proof of:
   - Lemma: `xs ++ [] = xs`
   - Lemma: `(xs ++ ys) ++ zs = xs ++ (ys ++ zs)`
   - Theorem: `reverse (xs ++ ys) = reverse ys ++ reverse xs`
   - Corollary: `reverse (reverse xs) = xs`
3. **Written Proof 2 (Generalized Accumulator):** Using `revAcc [] acc = acc` and `revAcc (x:xs) acc = revAcc xs (x:acc)`, prove `∀ xs, acc. revAcc xs acc = reverse xs ++ acc`, and deduce `revAcc xs [] = reverse xs`.
4. **Written Proof 3 (Tree Induction):** For `Day14.hs`'s `Tree a` (`Empty | Node a (Tree a) (Tree a)`), prove by structural induction on `t`:
   - `mirror (mirror t) = t`
   - `inorder (mirror t) = reverse (inorder t)` (citing `reverse (xs ++ ys) = reverse ys ++ reverse xs`).
5. **Debug the Broken Proof / Property:** Identify the flaw in both items below:
   - **Broken Property:** `prop_bad xs ys = reverse (xs ++ ys) == reverse xs ++ reverse ys`
   - **Broken Proof Step:** *"To prove `sizeTree (mirror t) = sizeTree t` for `t = Node x l r`, assume `sizeTree (mirror t) = sizeTree t`..."* (What is wrong with this IH?)
- **Edge Cases to Test:** Empty list `[]` and singleton `[1]` in `prop_appAssoc`/`prop_revAcc`; `Empty :: Tree Int` in `prop_mirrorMirror`/`prop_inorderMirror`.

<details>
<summary>GHCi Verification Checks</summary>

```ghci
> :l practise/Day14.hs
> let t = Node (1 :: Int) (Node 2 Empty Empty) (Node 3 Empty (Node 4 Empty Empty))
> prop_appAssoc [1,2 :: Int] [3] [4,5]
True
> prop_mapFusion (+1) (*2) [1,2,3,4 :: Int]
True
> prop_mirrorMirror t && prop_sizeMirror t && prop_inorderMirror t
True
> prop_revAcc [1,2,3,4 :: Int]
True
```

</details>

<details>
<summary>Solutions</summary>

1. **`Day14.hs` Properties:**
   ```haskell
   prop_appAssoc :: Eq a => [a] -> [a] -> [a] -> Bool
   prop_appAssoc xs ys zs = ((xs ++ ys) ++ zs) == (xs ++ (ys ++ zs))

   prop_mapFusion :: Eq c => (b -> c) -> (a -> b) -> [a] -> Bool
   prop_mapFusion f g xs = map (f . g) xs == (map f . map g) xs

   prop_mirrorMirror :: Eq a => Tree a -> Bool
   prop_mirrorMirror t = mirror (mirror t) == t

   prop_sizeMirror :: Tree a -> Bool
   prop_sizeMirror t = sizeTree (mirror t) == sizeTree t

   prop_inorderMirror :: Eq a => Tree a -> Bool
   prop_inorderMirror t = inorder (mirror t) == reverse (inorder t)

   prop_revAcc :: Eq a => [a] -> Bool
   prop_revAcc xs = revAcc xs [] == reverse xs
   ```
2. **Written Proof 1 (`reverse` + `(++)`):**
   - **Right unit (`xs ++ [] = xs`):**
     - Base (`[]`): `[] ++ [] = []` by `(app.1)`.
     - Step (`x:xs`), IH `xs ++ [] = xs`: `(x:xs) ++ [] = x : (xs ++ []) = x : xs` by `(app.2)` and IH.
   - **Associativity (`(xs ++ ys) ++ zs = xs ++ (ys ++ zs)`):**
     - Base (`[]`): `([] ++ ys) ++ zs = ys ++ zs = [] ++ (ys ++ zs)` by `(app.1)`.
     - Step (`x:xs`), IH `(xs ++ ys) ++ zs = xs ++ (ys ++ zs)`:
       `((x:xs) ++ ys) ++ zs = (x : (xs ++ ys)) ++ zs = x : ((xs ++ ys) ++ zs) = x : (xs ++ (ys ++ zs)) = (x:xs) ++ (ys ++ zs)`.
   - **Distributivity (`reverse (xs ++ ys) = reverse ys ++ reverse xs`):**
     - Base (`[]`): `reverse ([] ++ ys) = reverse ys = reverse ys ++ [] = reverse ys ++ reverse []` (by `(app.1)`, right unit, `(rev.1)`).
     - Step (`x:xs`), IH `reverse (xs ++ ys) = reverse ys ++ reverse xs`:
       `reverse ((x:xs) ++ ys) = reverse (x : (xs ++ ys)) = reverse (xs ++ ys) ++ [x] = (reverse ys ++ reverse xs) ++ [x] = reverse ys ++ (reverse xs ++ [x]) = reverse ys ++ reverse (x:xs)`.
   - **Involutive (`reverse (reverse xs) = xs`):** proved in §2 above.
3. **Written Proof 2 (`∀ acc. revAcc xs acc = reverse xs ++ acc`):**
   - Base (`xs = []`): `revAcc [] acc = acc = [] ++ acc = reverse [] ++ acc`.
   - Step (`xs = x:xs'`), IH `∀ a. revAcc xs' a = reverse xs' ++ a`:
     `revAcc (x:xs') acc = revAcc xs' (x:acc) = reverse xs' ++ (x:acc) = reverse xs' ++ ([x] ++ acc) = (reverse xs' ++ [x]) ++ acc = reverse (x:xs') ++ acc`.
   - Setting `acc = []` gives `revAcc xs [] = reverse xs ++ [] = reverse xs`.
4. **Written Proof 3 (Tree Induction):**
   - **`mirror (mirror t) = t`:**
     - Base (`Empty`): `mirror (mirror Empty) = mirror Empty = Empty`.
     - Step (`Node x l r`), IH `mirror (mirror l) = l` and `mirror (mirror r) = r`:
       `mirror (mirror (Node x l r)) = mirror (Node x (mirror r) (mirror l)) = Node x (mirror (mirror l)) (mirror (mirror r)) = Node x l r`.
   - **`inorder (mirror t) = reverse (inorder t)`:**
     - Base (`Empty`): `inorder (mirror Empty) = inorder Empty = [] = reverse [] = reverse (inorder Empty)`.
     - Step (`Node x l r`), IH `inorder (mirror l) = reverse (inorder l)` and `inorder (mirror r) = reverse (inorder r)`:
       `inorder (mirror (Node x l r)) = inorder (Node x (mirror r) (mirror l)) = inorder (mirror r) ++ [x] ++ inorder (mirror l) = reverse (inorder r) ++ reverse [x] ++ reverse (inorder l) = reverse (inorder l ++ [x] ++ inorder r) = reverse (inorder (Node x l r))`.
5. **Debug Fixes:**
   - `prop_bad` omits reversing the operand order: `reverse ([1] ++ [2]) = [2,1] /= [1,2] = reverse [1] ++ reverse [2]`. Must be `reverse ys ++ reverse xs`.
   - The broken IH assumes the claim for the **entire tree `t`** (`Node x l r`) instead of its **strictly smaller subtrees `l` and `r`**—that is circular reasoning!

</details>
