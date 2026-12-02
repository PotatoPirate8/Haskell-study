[← Previous: Day 15](day-15.md) | [Index](../README.md) | [Next: Day 17 →](day-17.md)

# Day 16 — Lambda Calculus ($\alpha$, $\beta$, Normal Forms)

- **Phase:** 3 — Graphs, Proofs, Laziness & Lambda Calculus
- **Syllabus:** Week 7 (Lectures 19–21, Lab 13–14)
- **Topics:** Lambda Calculus
- **Target Time:** 1.5–2 hours

---

## 1. Reading Material

- **Course Notes:** Week 7 Lectures 19–21 (Lambda Calculus) & Lab 13–14.
- **Supplementary Reading (Optional):**
  - Raúl Rojas, *"A Tutorial Introduction to the Lambda Calculus"* (short, classic reference for syntax, free variables, $\alpha/\beta$-conversion, and Church encodings).

---

## 2. How It Works

### Syntax & Precedence Rules (Never Misread Parentheses!)
Every untyped $\lambda$-term $e$ has one of three forms:
$$e ::= x \quad \mid \quad \lambda x.\, e \quad \mid \quad e_1\, e_2$$

Two critical conventions:
1. **Application is left-associative:** $a\, b\, c \equiv ((a\, b)\, c)$.
2. **Lambda body extends as far right as possible:** $\lambda x.\, x\, y \equiv \lambda x.\, (x\, y)$, **not** $(\lambda x.\, x)\, y$.
   - Shorthand: $\lambda x\, y.\, e \equiv \lambda x.\, (\lambda y.\, e)$.

### Free vs. Bound Variables
- In $\lambda x.\, e$, all occurrences of $x$ inside $e$ (unless shadowed by an inner $\lambda x$) are **bound**.
- Variables not enclosed by any matching $\lambda$ are **free** ($FV$):
  - $FV(x) = \{x\}$
  - $FV(e_1\, e_2) = FV(e_1) \cup FV(e_2)$
  - $FV(\lambda x.\, e) = FV(e) \setminus \{x\}$

### Conversions & Variable Capture
1. **$\alpha$-conversion (renaming bound variables):**
   $\lambda x.\, x\, z \equiv_\alpha \lambda w.\, w\, z$ (as long as $w$ does not become captured in the body!).
2. **$\beta$-reduction (function application):**
   $$(\lambda x.\, e_1)\, e_2 \;\to_\beta\; e_1[x := e_2]$$
   **Variable capture trap:** Suppose you compute $(\lambda x.\, \lambda y.\, x\, y)\, y$ naively:
   - *WRONG:* $\lambda y.\, y\, y$ — the free $y$ got captured by $\lambda y$!
   - *RIGHT:* $\alpha$-rename $\lambda y$ first to fresh $z$: $(\lambda x.\, \lambda z.\, x\, z)\, y \to_\beta \lambda z.\, y\, z$.
3. **$\eta$-conversion (extensionality):**
   $\lambda x.\, (f\, x) \equiv_\eta f$ provided $x \notin FV(f)$.

### Normal Forms & Non-Termination
- A term with **no $\beta$-redexes** is in **normal form**.
- **Normal Order Reduction** (leftmost-outermost redex first) is guaranteed by the Church–Rosser / Standardization theorem to reach a normal form if *any* reduction sequence does:
  - Example: $(\lambda x.\, y)\,\Omega$ where $\Omega = (\lambda w.\, w\, w)(\lambda w.\, w\, w)$:
    - Applicative order (CBV) reduces $\Omega$ forever.
    - Normal order reduces $(\lambda x.\, y)\,\Omega \to_\beta y$ in 1 step!

### Key Tricks for Today's Practice
- **Parenthesizing quickly:** Wrap applications left-to-right first (`a b c` $\rightarrow$ `((a b) c)`), and keep everything after `λx.` inside the lambda's body until a closing `)` stops it.
- **Same variable name in two subterms:** In `(λx. x y) (λy. x y)`, scopes don't leak sideways! Check free vs. bound *independently* inside each subterm—the left `x` is bound while the right `x` is free.
- **The capture-avoidance reflex:** Before substituting `[x := arg]` into `λy. body`, check two questions: (1) is `y == x`? (stop—shadowed); (2) is `y ∈ FV(arg)`? If yes, **$\alpha$-rename `λy` to a fresh `λw` first**, then substitute.
- **Always pick the leftmost-outermost redex for Normal Order:** If an outer `(λx. const) Ω` discards its argument, reduce it *before* touching `Ω`.

---

## 3. Practice Questions

> **Optional FV Checker:** [Day16.hs](../practise/Day16.hs) | **Run Tests:** `./tests/run_day.sh 16`

0. **Predict Before Running:**
   - Does $\lambda x.\, x\, y$ mean $(\lambda x.\, x)\, y$ or $\lambda x.\, (x\, y)$?
   - Is $(\lambda x.\, y)\, x$ safe to reduce without $\alpha$-conversion, or does $x$ get captured?
   <details>
   <summary>Prediction Answers</summary>

   - $\lambda x.\, (x\, y)$ (a lambda body extends as far right as possible).
   - Safe without $\alpha$-conversion! Only $\lambda x$ is stripped, leaving $y$ (`y` does not capture free `x`).

   </details>

1. **Disambiguating Parentheses:** Fully parenthesize:
   - $\lambda x.\, \lambda y.\, x\, y\, z$
   - $(\lambda x.\, x\, y)(\lambda z.\, z)\, w$
2. **Free & Bound Variables:** Find $FV(e)$ and identify every bound vs. free occurrence in:
   - $\lambda x.\, x\, (\lambda y.\, y\, x\, z)$
   - $(\lambda x.\, x\, y)\, (\lambda y.\, x\, y)$
3. **$\beta$-Reduction & Capture Avoidance:** Reduce each term to normal form (showing $\alpha$-conversions explicitly where needed):
   - $(\lambda x.\, \lambda y.\, x\, (y\, x))\, (\lambda z.\, z)\, a$
   - $(\lambda x.\, \lambda y.\, x\, y)\, (y\, z)$
   - $(\lambda f.\, \lambda x.\, f\, (f\, x))\, (\lambda y.\, y + 1)\, 3$
   - $(\lambda x.\, z)\, ((\lambda w.\, w\, w)(\lambda w.\, w\, w))$ under normal order vs applicative order.
4. **Church Booleans & Numerals (if covered in lecture):**
   - Given $\text{TRUE} = \lambda x\, y.\, x$, $\text{FALSE} = \lambda x\, y.\, y$, and $\text{AND} = \lambda p\, q.\, p\, q\, p$, reduce $\text{AND TRUE FALSE}$ and verify it reduces to $\text{FALSE}$.
5. **Debug the Broken Reduction:** Spot the variable-capture error below:
   ```text
     (λx. λy. x y) (y z)
   →β λy. (y z) y     -- BUG!
   ```
   <details>
   <summary>Debug Fix</summary>

   - `y` is free in `(y z)`, so substituting directly under `λy` captures it. First $\alpha$-rename `λy` to `λw`, giving `λw. (y z) w`.

   </details>

<details>
<summary>Quick Answers for Self-Check</summary>

- $\text{FV}(\lambda x.\, x\, (\lambda y.\, y\, x\, z)) = \{z\}$
- $\text{FV}((\lambda x.\, x\, y)\, (\lambda y.\, x\, y)) = \{y, x\}$ (in left subterm $y$ is free; in right subterm $x$ is free!)
- $(\lambda x.\, \lambda y.\, x\, y)\, (y\, z) \to_\alpha (\lambda x.\, \lambda w.\, x\, w)\, (y\, z) \to_\beta \lambda w.\, (y\, z)\, w$

</details>

<details>
<summary>Solutions</summary>

1. **Disambiguating Parentheses:**
   - $\lambda x.\, \lambda y.\, x\, y\, z \equiv \lambda x.\, (\lambda y.\, ((x\, y)\, z))$
   - $(\lambda x.\, x\, y)(\lambda z.\, z)\, w \equiv (((\lambda x.\, (x\, y))\, (\lambda z.\, z))\, w)$

2. **Free & Bound Variables:**
   - $\lambda x.\, x\, (\lambda y.\, y\, x\, z)$:
     - Outer `x` (in `x (...)`) and inner `x` (in `y x z`) are **bound** by $\lambda x$; `y` is **bound** by $\lambda y$; `z` is **free**.
     - $FV = \{z\}$.
   - $(\lambda x.\, x\, y)\, (\lambda y.\, x\, y)$:
     - Left subterm: `x` is **bound** by $\lambda x$, `y` is **free**.
     - Right subterm: `y` is **bound** by $\lambda y$, `x` is **free**.
     - $FV = \{x, y\}$.

3. **$\beta$-Reduction & Capture Avoidance:**
   - $(\lambda x.\, \lambda y.\, x\, (y\, x))\, (\lambda z.\, z)\, a$
     - $\to_\beta (\lambda y.\, (\lambda z.\, z)\, (y\, (\lambda z.\, z)))\, a$
     - $\to_\beta (\lambda z.\, z)\, (a\, (\lambda z.\, z))$
     - $\to_\beta a\, (\lambda z.\, z)$
   - $(\lambda x.\, \lambda y.\, x\, y)\, (y\, z)$
     - Since $y \in FV(y\, z)$, $\alpha$-rename $\lambda y$ to $\lambda w$:
     - $\equiv_\alpha (\lambda x.\, \lambda w.\, x\, w)\, (y\, z) \to_\beta \lambda w.\, (y\, z)\, w$
   - $(\lambda f.\, \lambda x.\, f\, (f\, x))\, (\lambda y.\, y + 1)\, 3$
     - $\to_\beta (\lambda x.\, (\lambda y.\, y + 1)\, ((\lambda y.\, y + 1)\, x))\, 3$
     - $\to_\beta (\lambda y.\, y + 1)\, ((\lambda y.\, y + 1)\, 3)$
     - $\to_\beta (\lambda y.\, y + 1)\, (3 + 1) \to (\lambda y.\, y + 1)\, 4 \to_\beta 4 + 1 = 5$
   - $(\lambda x.\, z)\, ((\lambda w.\, w\, w)(\lambda w.\, w\, w))$:
     - *Normal order:* reduces outermost redex first $\to_\beta z$ in 1 step.
     - *Applicative order:* evaluates argument $\Omega = (\lambda w.\, w\, w)(\lambda w.\, w\, w) \to_\beta \Omega \to_\beta \dots$ (loops forever).

4. **Church Booleans:**
   - $\text{AND TRUE FALSE} = (\lambda p\, q.\, p\, q\, p)\, \text{TRUE}\, \text{FALSE}$
   - $\to_\beta (\lambda q.\, \text{TRUE}\, q\, \text{TRUE})\, \text{FALSE}$
   - $\to_\beta \text{TRUE}\, \text{FALSE}\, \text{TRUE} = (\lambda x\, y.\, x)\, \text{FALSE}\, \text{TRUE} \to_\beta \text{FALSE}$.

</details>
