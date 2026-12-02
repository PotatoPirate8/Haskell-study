[← Previous: Day 13](day-13.md) | [Index](../README.md) | [Next: Day 15 →](day-15.md)

# Day 14 — Equational Reasoning & Structural Induction

- **Phase:** 3 — Graphs, Proofs, Laziness & Lambda Calculus
- **Syllabus:** Week 6–7 (Lectures 16–21, Lab 11–14)
- **Topics:** Equational Reasoning, Structural Induction, Example of Structural Induction
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 6 Lectures 16–18 (Equational Reasoning, Structural Induction) & Week 7 Lectures 19–21 (Example of Structural Induction) & Lab 11–14.
- **Supplementary Reading (Optional):**
  - *Programming in Haskell* (Hutton): Ch. 16 (Reasoning About Programs).

---

## 2. How It Works

### Equational Reasoning
Because Haskell functions are pure, any function definition `f x = expr` is a **true mathematical equation**—you can replace `f e` with `expr[x := e]` (or work backwards!) anywhere without worrying about side effects.

Example — proving `double (x + y) = double x + double y` given `double n = n + n`:
```text
  double (x + y)
=   { applying double }
  (x + y) + (x + y)
=   { associativity & commutativity of (+) }
  (x + x) + (y + y)
=   { unapplying double }
  double x + double y
```

### Structural Induction Templates
To prove a property $P(x)$ for **all finite** values of an algebraic data type:

**1. Lists `[a]`:**
- **Base case:** Prove $P(\text{[]})$.
- **Inductive case:** Assume $P(xs)$ (**Inductive Hypothesis, IH**), then prove $P(x : xs)$ for an arbitrary $x$ and $xs$.

**2. Natural Numbers `Nat`:**
- **Base case:** Prove $P(\text{Zero})$.
- **Inductive case:** Assume $P(n)$ (IH), prove $P(\text{Succ } n)$.

**3. Binary Trees `Tree a`:**
- **Base case:** Prove $P(\text{Empty})$.
- **Inductive case:** Assume **both** $P(l)$ and $P(r)$ (IH), prove $P(\text{Node } x\ l\ r)$.

### Worked Example: `map f (xs ++ ys) == map f xs ++ map f ys`
Given:
```haskell
[]     ++ ys = ys                  -- (++).1
(x:xs) ++ ys = x : (xs ++ ys)      -- (++).2
map f []     = []                  -- map.1
map f (x:xs) = f x : map f xs      -- map.2
```
- **Base case (`xs = []`):**
  - LHS: `map f ([] ++ ys)` $\stackrel{\text{(++).1}}{=}$ `map f ys`
  - RHS: `map f [] ++ map f ys` $\stackrel{\text{map.1}}{=}$ `[] ++ map f ys` $\stackrel{\text{(++).1}}{=}$ `map f ys` ✓
- **Inductive case (`xs = x:xs'`):**
  - IH: `map f (xs' ++ ys) == map f xs' ++ map f ys`
  - LHS:
    ```text
      map f ((x:xs') ++ ys)
    =   { (++).2 }
      map f (x : (xs' ++ ys))
    =   { map.2 }
      f x : map f (xs' ++ ys)
    =   { IH }
      f x : (map f xs' ++ map f ys)
    =   { (++).2 backwards }
      (f x : map f xs') ++ map f ys
    =   { map.2 backwards }
      map f (x:xs') ++ map f ys
    ```
    Matches RHS! ✓

### Common Pitfalls
- **Forgetting to state the Inductive Hypothesis clearly** (or changing universally quantified variables inside IH when a lemma needs generalization).
- **Accumulator generalization:** Trying to prove `fastRev xs == reverse xs` fails directly unless you generalize to `fastRevAcc xs acc == reverse xs ++ acc` and prove *that* for all `acc`!

### Key Tricks for Today's Practice
- **Always choose the induction variable wisely:** In `(xs ++ ys) ++ zs`, `(++)` pattern-matches on its *first* argument, so induct on `xs` (not `ys` or `zs`!).
- **Working backwards from LHS to RHS:** In the inductive step, simplify the LHS using definitions until the Inductive Hypothesis pattern appears, apply the IH, then apply definitions in reverse to match the RHS.
- **Prove helper lemmas separately:** In `inorder (mirror t) == reverse (inorder t)`, `inorder` concatenates lists with `(++)`, so first note/prove `reverse (as ++ bs) == reverse bs ++ reverse as`.
- **Generalize before inducting on accumulators:** Never try to prove `revAcc xs [] == reverse xs` directly—the accumulator changes in the recursive call (`revAcc xs (x:acc)`), so state the IH with **universally quantified `acc`** (`∀ acc. revAcc xs acc == reverse xs ++ acc`), then plug in `acc = []` at the end!

---

## 3. Practice Questions

> **Starter File:** [Day14.hs](../practise/Day14.hs) | **Run Tests:** `./tests/run_day.sh 14`

0. **Predict Before Running:**
   - Why should you induct on `xs` (not `zs`) to prove `(xs ++ ys) ++ zs == xs ++ (ys ++ zs)`?
   - Why can't you prove `revAcc xs [] == reverse xs` directly by induction on `xs` without generalizing `[]` to `acc`?
   <details>
   <summary>Prediction Answers</summary>

   - `(++)` pattern-matches on its *first* argument (`[]` and `x:xs`), so inducting on `xs` unlocks `(++).1` and `(++).2` immediately.
   - In the inductive step `revAcc (x:xs) [] = revAcc xs [x]`, the second argument is `[x]`, not `[]`, so an IH restricted to `[]` doesn't apply!

   </details>

Write out full step-by-step proofs (labeling every rule/IH used), and write quick test properties in GHCi to verify each equation on sample inputs:

1. **List Associativity:** Prove `(xs ++ ys) ++ zs == xs ++ (ys ++ zs)` by structural induction on `xs`.
2. **Map Fusion:** Prove `map f (map g xs) == map (f . g) xs`.
3. **Tree Size & Mirror:** Given `mirror Empty = Empty` and `mirror (Node x l r) = Node x (mirror r) (mirror l)`, prove:
   - `mirror (mirror t) == t`
   - `size (mirror t) == size t`
   - `inorder (mirror t) == reverse (inorder t)` (you will need `reverse (as ++ bs) == reverse bs ++ reverse as` as a lemma!).
4. **Accumulator Proof:** Prove `revAcc xs acc == reverse xs ++ acc` where `revAcc [] acc = acc` and `revAcc (x:xs) acc = revAcc xs (x:acc)`, then deduce `revAcc xs [] == reverse xs`.
5. **Debug the Broken Proof:** Spot the hidden circularity/gap in this inductive step for `inorder (mirror t) == reverse (inorder t)`:
   ```text
   IH: inorder (mirror l) == reverse (inorder l)
   ...
   = reverse (inorder r) ++ [x] ++ reverse (inorder l)
   = reverse (inorder l ++ [x] ++ inorder r)   -- (no justification!)
   ```
   <details>
   <summary>Debug Fix</summary>

   - You must state and use the **reverse-append lemma** `reverse (as ++ bs) == reverse bs ++ reverse as` (along with `reverse [x] == [x]` and associativity of `(++)`) to justify that step!

   </details>

- **Edge Cases to Test (in `Day14.hs`):** Empty lists/trees (`[]`, `Empty`), singletons, and non-symmetric trees (where `mirror t /= t`).

<details>
<summary>GHCi Property Sanity Check Pattern</summary>

```haskell
prop_mapFusion :: (Eq c) => (b -> c) -> (a -> b) -> [a] -> Bool
prop_mapFusion f g xs = map f (map g xs) == map (f . g) xs
```
Run `all (prop_mapFusion (+1) (*2)) [[], [1], [1,2,3,4]]` in GHCi to sanity-check before writing the proof.

</details>

<details>
<summary>Solutions</summary>

1. **List Associativity: `(xs ++ ys) ++ zs == xs ++ (ys ++ zs)`** (induction on `xs`):
   - **Base case (`xs = []`):**
     - LHS: `([] ++ ys) ++ zs` $\stackrel{\text{(++).1}}{=}$ `ys ++ zs`
     - RHS: `[] ++ (ys ++ zs)` $\stackrel{\text{(++).1}}{=}$ `ys ++ zs` ✓
   - **Inductive case (`xs = x:xs'`):** Assume IH: `(xs' ++ ys) ++ zs == xs' ++ (ys ++ zs)`.
     ```text
       ((x:xs') ++ ys) ++ zs
     =   { (++).2 }
       (x : (xs' ++ ys)) ++ zs
     =   { (++).2 }
       x : ((xs' ++ ys) ++ zs)
     =   { IH }
       x : (xs' ++ (ys ++ zs))
     =   { (++).2 backwards }
       (x:xs') ++ (ys ++ zs)
     ```
     Matches RHS! ✓

2. **Map Fusion: `map f (map g xs) == map (f . g) xs`** (induction on `xs`):
   - **Base case (`xs = []`):**
     - LHS: `map f (map g [])` $\stackrel{\text{map.1}}{=}$ `map f []` $\stackrel{\text{map.1}}{=}$ `[]`
     - RHS: `map (f . g) []` $\stackrel{\text{map.1}}{=}$ `[]` ✓
   - **Inductive case (`xs = x:xs'`):** Assume IH: `map f (map g xs') == map (f . g) xs'`.
     ```text
       map f (map g (x:xs'))
     =   { map.2 }
       map f (g x : map g xs')
     =   { map.2 }
       f (g x) : map f (map g xs')
     =   { IH }
       f (g x) : map (f . g) xs'
     =   { definition of (.) }
       (f . g) x : map (f . g) xs'
     =   { map.2 backwards }
       map (f . g) (x:xs')
     ```
     Matches RHS! ✓

3. **Tree Size & Mirror** (induction on `t :: Tree a`):
   - **`mirror (mirror t) == t`:**
     - *Base (`Empty`):* `mirror (mirror Empty) = mirror Empty = Empty` ✓
     - *Inductive (`Node x l r`):* Assume `mirror (mirror l) == l` and `mirror (mirror r) == r`:
       ```text
         mirror (mirror (Node x l r))
       = mirror (Node x (mirror r) (mirror l))
       = Node x (mirror (mirror l)) (mirror (mirror r))
       = Node x l r   -- by both IHs
       ```
   - **`size (mirror t) == size t`** (with `size Empty = 0`, `size (Node _ l r) = 1 + size l + size r`):
     - *Base (`Empty`):* `size (mirror Empty) = size Empty = 0` ✓
     - *Inductive (`Node x l r`):* Assume `size (mirror l) == size l` and `size (mirror r) == size r`:
       ```text
         size (mirror (Node x l r))
       = size (Node x (mirror r) (mirror l))
       = 1 + size (mirror r) + size (mirror l)
       = 1 + size r + size l   -- by IHs
       = 1 + size l + size r   -- commutativity of (+)
       = size (Node x l r)
       ```
   - **`inorder (mirror t) == reverse (inorder t)`** (using lemma `reverse (as ++ bs) == reverse bs ++ reverse as`):
     - *Base (`Empty`):* `inorder (mirror Empty) = [] = reverse [] = reverse (inorder Empty)` ✓
     - *Inductive (`Node x l r`):* Assume IHs for `l` and `r`:
       ```text
         inorder (mirror (Node x l r))
       = inorder (Node x (mirror r) (mirror l))
       = inorder (mirror r) ++ [x] ++ inorder (mirror l)
       = reverse (inorder r) ++ [x] ++ reverse (inorder l)          -- by IHs
       = reverse (inorder r) ++ reverse [x] ++ reverse (inorder l)  -- reverse [x] == [x]
       = reverse (inorder l ++ [x] ++ inorder r)                    -- reverse-append lemma
       = reverse (inorder (Node x l r))
       ```

4. **Accumulator Proof: `∀ acc. revAcc xs acc == reverse xs ++ acc`** (induction on `xs`):
   - **Base case (`xs = []`):**
     - LHS: `revAcc [] acc = acc`
     - RHS: `reverse [] ++ acc = [] ++ acc = acc` ✓
   - **Inductive case (`xs = x:xs'`):** Assume IH: `∀ a. revAcc xs' a == reverse xs' ++ a`.
     ```text
       revAcc (x:xs') acc
     =   { def of revAcc }
       revAcc xs' (x:acc)
     =   { IH with a := (x:acc) }
       reverse xs' ++ (x:acc)
     =   { (x:acc) == [x] ++ acc, and associativity of (++) }
       (reverse xs' ++ [x]) ++ acc
     =   { def of reverse }
       reverse (x:xs') ++ acc
     ```
   - **Deduction:** Setting `acc = []` gives `revAcc xs [] == reverse xs ++ [] == reverse xs`. ✓

</details>
