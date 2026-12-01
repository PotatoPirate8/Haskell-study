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

---

## 3. Practice Questions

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

<details>
<summary>Quick Answers for Self-Check</summary>

- $\text{FV}(\lambda x.\, x\, (\lambda y.\, y\, x\, z)) = \{z\}$
- $\text{FV}((\lambda x.\, x\, y)\, (\lambda y.\, x\, y)) = \{y, x\}$ (in left subterm $y$ is free; in right subterm $x$ is free!)
- $(\lambda x.\, \lambda y.\, x\, y)\, (y\, z) \to_\alpha (\lambda x.\, \lambda w.\, x\, w)\, (y\, z) \to_\beta \lambda w.\, (y\, z)\, w$

</details>
