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

---

## 3. Practice Questions

Write out full step-by-step proofs (labeling every rule/IH used), and write quick test properties in GHCi to verify each equation on sample inputs:

1. **List Associativity:** Prove `(xs ++ ys) ++ zs == xs ++ (ys ++ zs)` by structural induction on `xs`.
2. **Map Fusion:** Prove `map f (map g xs) == map (f . g) xs`.
3. **Tree Size & Mirror:** Given `mirror Empty = Empty` and `mirror (Node x l r) = Node x (mirror r) (mirror l)`, prove:
   - `mirror (mirror t) == t`
   - `size (mirror t) == size t`
   - `inorder (mirror t) == reverse (inorder t)` (you will need `reverse (as ++ bs) == reverse bs ++ reverse as` as a lemma!).
4. **Accumulator Proof:** Prove `revAcc xs acc == reverse xs ++ acc` where `revAcc [] acc = acc` and `revAcc (x:xs) acc = revAcc xs (x:acc)`, then deduce `revAcc xs [] == reverse xs`.

<details>
<summary>GHCi Property Sanity Check Pattern</summary>

```haskell
prop_mapFusion :: (Eq c) => (b -> c) -> (a -> b) -> [a] -> Bool
prop_mapFusion f g xs = map f (map g xs) == map (f . g) xs
```
Run `all (prop_mapFusion (+1) (*2)) [[], [1], [1,2,3,4]]` in GHCi to sanity-check before writing the proof.

</details>
