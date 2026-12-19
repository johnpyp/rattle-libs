# Rattle contracts and proof examples

Adapted from Anthropic’s Rattle skill. The example uses plain Rattle and a hypothetical Bazel target named `sift`. Paths beginning with `.rattle/` refer to the pinned compiler checkout. The suggestions here concern proof-enabled code.

## A whole crate

`BUILD.bazel`. `Vec` and `Box` come with `std`.

```
load("@rattle//bazel:rules.bzl", "rattle_library")

rattle_library(name = "sift", deps = ["@rattle//library/std"])
```

`src/lib.rt`. Without the first line, each goal also has to hold for a 32-bit `usize`.

```rattle
#![targets("x86_64-linux")]

ghost { from native.List use get_elem? as item_at };

#[total]
pub fn small(items: &[u32], limit: u32) -> Vec<u32>
    ensures { result ≡ specs.below limit items.now }
{
    let mut kept = Vec::new();
    for &x in items {
        if x < limit {
            kept.push(x);
        }
    }
    kept
}

#[total]
pub fn find(items: &[u32], key: u32) -> Option<usize>
    ensures hit { (i : ℕ) → result ≡ Some i → item_at items.now i ≡ Some key }
    ensures miss { result ≡ None → (i : ℕ) → item_at items.now i ≢ Some key }
{
    let mut i = 0;
    while i < items.len() {
        if items[i] == key {
            return Some(i);
        }
        i += 1;
    }
    None
}
```

The following shared imports cover all three example files. AnTT needs explicit imports even for `ℕ`, `≡` and `<`. A smaller selection usually suffices in an existing file. The `as` syntax resolves name clashes. `×`, `→`, `⊥`, `¬`, `tt` and `absurd` are built in.

```antt
from Prim.Native.Nat use suc, zero
from RattleGenerated.Prelude use
    Bool, Err, List, None, Ok, Option, Result, Some, [], bit_and, bit_or, bit_xor, cond, drop, eqb, false,
    inl, inr, leb, length, ltb, max, min, not, pos, refl, take, true, ℕ, ℤ, ⊤, ◌%◌, ◌&&◌, ◌*◌, ◌*ℤ◌, ◌++◌,
    ◌+◌, ◌+ℤ◌, ◌-◌, ◌-ℤ◌, ◌/◌, ◌<◌, ◌<ℤ◌, ◌>◌, ◌^◌, ◌||◌, ◌↔◌, ◌∷◌, ◌≡◌, ◌≢◌, ◌≤◌, ◌≤ℤ◌, ◌≥◌, ◌⊎◌
from Rattle.core.specs.Lemmas.Unsafe.Elements use
    at_back, at_bound, at_front, at_set, at_set_other, at_set_same, at_take, drop_next, has_some,
    swap_permutes, take_next
from native.List use
    elements, get_elem?, get_elem?-eq-get_or, get_elem?-eq-none, get_or, lengths, replicate, set
from std.List use Perm, append-nil, append_assoc, map, reverse
use std.List.Perm
from std.Path use ap, subst, sym, ◌∙◌
```

`specs/Lib.antt`. Write `abbrev pub`, also for recursive definitions, so that clauses can name it and tactics see inside. A predicate's type ends in `Type 0`.

```antt
-- the imports above

abbrev pub below : ℕ → List ℕ → List ℕ
below _ [] = []
below limit (x ∷ rest) = cond (ltb x limit) [ x ] [] ++ below limit rest
```

`proofs/Invariants.antt`

```antt
from RattleGenerated.Prelude use ThisTarget
mod invariants ⦃this_target : ThisTarget⦄ where

from Rattle.sift.crate.given use find-given, small-given
from Rattle.sift.specs use below
-- the imports above

abbrev pub small {𝓁} : small-given {𝓁, _}
small = record {
  loop-x = λ now. now.kept ++ below now.limit now.x-iterator ≡ below now.limit now.items.now;
}

abbrev pub find {𝓁} : find-given {𝓁, _}
find = record {
  loop-i = λ now. (j : ℕ) → j < now.i → get_elem? now.items.now j ≢ Some now.key;
  loop-i-measure = λ now. length now.items - now.i;
}
```

`proofs/Lib.antt`

```antt
from RattleGenerated.Prelude use ThisTarget
mod proofs ⦃this_target : ThisTarget⦄ where

from Rattle.core.specs.Lemmas.Auto use auto
from Rattle.sift.crate.needs use find-returns-clause-miss-goal
-- the imports above

pub ruleset default_tactic = (auto, append-nil, append_assoc)

pub find-returns-clause-miss {𝓁} : find-returns-clause-miss-goal {𝓁}
find-returns-clause-miss known _ i found = grind (elements, known.loop-i.invariant i)
```

The upstream guide's `pub from .. use auto as default_tactic` is the same as a rule set of just `auto`. A clause in `.rt` sees only the names of `RattleGenerated.Prelude`, `specs.NAME`, `types.NAME` and what a `ghost { from .. use .. };` brings.

## How clauses see values

| Code | In a clause or spec |
|---|---|
| `u8` to `u64`, `usize` | `ℕ`, where `-` stops at 0 |
| `i32` | `ℤ`: `x <ℤ pos 100`, `x +ℤ pos 1` |
| `bool` | `Bool`, which isn't a proposition: write `b ≡ true` or `result ≡ ltb a 3` |
| `Vec<T>`, `[T; N]` | `List T`. `xs[i]` gives `get_elem? xs i ≡ Some v`, and a write gives `set xs i v`. On a `Vec`, these go through the step `deref` or `deref_mut`, whose `ensures` says that the slice is the same list. |
| `f64` | `Float`, which the default tactic doesn't know |
| `&str`, `String`, `char` | The list of its bytes, and `ℕ` |
| `x: &T` | `x.now` |
| `x: &mut T` | `x.old` and `x.new` |
| `(A, B)`, `P × Q × R` | Flat, with `.0`, `.1` and `.2` |
| `Box<T>` | Just `T` |
| `enum E` or a constant `K` | `types.Variant`, `types.K`. Specs import `from Rattle.CRATE.types use E, Variant`, and `m-E` if it is in module `m`. |
| `a & b`, `x << k`, `x >> k`, `!x` on `u32` | `bit_and a b`, `x * 2 ^ k % 2 ^ 32`, `x / 2 ^ k`, `2 ^ 32 - 1 - x` |
| `f(a, b)`, `xs.len()` | `f a b`, `length xs.now`. Put spaces around every operator. |

## Invariants

- A loop is named after its `for` variable, or the first variable in its condition. A label names it instead: `'scan: while` gives the field `scan`.
- Over a slice or a `Vec`, `now.x-iterator` is the list of what `for x in` has left. Such loops are the easiest to prove, with a spec that recurs on the list. Over `a..b` there are `now.i` and `now.i-end`. For loops over indices, a spec in terms of `get_or` or `take i` fits better.
- In total code, a `while` or a `loop` also needs `loop-i-measure`. A `for` usually doesn't.
- A `&` variable is `now.xs.now` in an invariant, but `now.xs` in a measure. For a `&mut`, `now.v.old` is its current value, `now.args.v.old` its value on entry to the function, and a measure sees `now.v`.
- A loop keeps only what its invariant says. Include bounds such as `now.low ≤ now.high`, lengths that stay the same, and a changed struct's own invariant.
- If `self`'s type has a `Model`, its fields are `now.fields_of-self.n`. The model's `λ` names every field, in order. A method's names start with `impl-TYPE-`.
- A total recursive `f` needs `abbrev pub f-size` here. To drop a recursive type in total code, mark it `#[derive(Drop)] #[total]` and give `T-impl-Drop-drop-size`. An example lives in `.rattle/rattle/tests/programs/separate/c`.
- A generic function takes its generics first: `abbrev pub f {𝓁} : (g : _) → f-given {𝓁, _} g`.

## Answering goals

- A named `f-GOAL` answer can address one remaining goal. A record for `f-needs` has to fill every field.
- Facts are `known.STEP.FIELD`, as printed: `known.requires` (with several clauses, `.NAME` or `.unnamed-2`), `known.loop-i.invariant`, `known.push.ensures.value` (or the clause's name), `known.element-xs.is`, `known.i.is`.
- In the output, a goal may use the facts that are printed above it. A wrong field, such as `known.zzz`, lists them all.
- The modules `needs`, `given`, `goals`, `contracts` and `types` are generated in memory. Errors show their names: `record { zzz = tt }` lists a record's fields, and importing `f-zzz` lists names that begin alike.
- A `pub` lemma with a function's name counts as its answer. Distinct names avoid collisions.
- After an `if` or a `match` joins, split on it: `elim known.if-x-y.branch [ inl way ↦ .. | inr way ↦ .. ]`, or `known.match-e.branch`. An arm's own facts are `way.STEP.FIELD`. Indent the arms if they take several lines.
- A recursive lemma can supply the induction hypothesis. A lemma used in `default_tactic` is declared `pub` above the rule set.

```antt
pub below-append : (limit : ℕ) (xs ys : List ℕ) → below limit (xs ++ ys) ≡ below limit xs ++ below limit ys
below-append _ [] _ = refl
below-append limit (x ∷ xs) ys = grind (append_assoc, below-append limit xs ys)
```

- If `grind` stops at its own limit, that says nothing of the goal. Cut it into typed steps, each with just its facts: `let step : a ≡ b = grind_qf only (known.push.ensures.value) in grind only (step, ..)`. Give lemmas and quantified facts their arguments yourself.
- If `grind_qf` or `omega` prints values that break the goal, read them (`grind_qf` prints none under `only`). Real values mean a bug or a weak invariant, and impossible ones mean that a fact is missing.
- `suc i` and `i + 1` aren't equal by `refl`. `grind` joins them, and so does `let next : i + 1 ≡ suc i = omega in ap (λ n. take n xs) next ∙ ..`.
- To split on numbers, let `omega` prove the cases: `let cases : (i < k) ⊎ (k ≤ i) = omega in elim cases [ inl lt ↦ .. | inr ge ↦ .. ]`.
- State a fact that many goals need once, by `prove! { .. };` in the body.
- Longer lemmas go in `proofs/NAME.antt`, with `pub mod NAME` in `proofs/Lib.antt` (not for `Invariants`). Import them `from Rattle.CRATE.crate.proofs.NAME`. Such a file needs the two header lines, with `mod NAME`, only if it cites a goal.

| For | Add to the rule set, or to a call of `grind` | From |
|---|---|---|
| `get_or`, push and pop, `==` on slices | `with_elements`, `with_lists` | `Rattle.core.specs.Lemmas.Auto` |
| `1 << k` | `with_powers` | The same |
| `get_or` of `++`, `take`, `drop`, `set` | `elements`, `lengths` | `native.List` |
| `get_elem?` of those, loops over indices, swaps | `at_front`, `at_back`, `at_take`, `at_set_same`, `at_set_other`, `take_next`, `drop_next`, `swap_permutes` | The imports above |
| One bit of a word (`test_bit`), masks | `digit_laws`, `bit_laws` | `native.Bits` |
| Iterator adapters and `collect` | `with_iterators` | `Rattle.alloc.specs.Lemmas.Collecting` |
| Hash maps | `with_maps` | `Rattle.std.specs.Lemmas.Lookups` |
| SIMD lanes | `lanes` | `Rattle.core.specs.Lemmas.Numbers.Simd` |
| Signed division | `signed` | `Rattle.core.specs.Lemmas.Numbers.Integers.Signed` |

Look for a lemma before you prove one. [references/lemmas.md](lemmas.md) lists those on lists, bits and floats, and this finds others:

```sh
grep -RnE -A2 '^ *((abbrev|unfoldable) )?pub [^ ]*WORD' .rattle/antt/lib/native/src .rattle/antt/lib/src/List* .rattle/rattle/library/*/specs .rattle/rattle/logic/{floats,sep}/src/Proofs
```

A library function's contract is in its source, as in `grep -Rn -A6 'fn swap' .rattle/rattle/library/core/src/slice`. Many rarer methods have none yet. `Rattle.core.specs.Lemmas.Auto` is `.rattle/rattle/library/core/specs/Lemmas/Auto.antt`, `native` is `.rattle/antt/lib/native/src`, `std` is `.rattle/antt/lib/src`, and a name like `RattleSep` is a folder of `.rattle/rattle/logic`, with `RattleIeee` and `RattleIntegers` under `semantics`. Some upstream files are links, so `grep -R` or `rg -L` is useful.

## Plain Rattle and proof obligations

- A linear value has to be consumed on each exit path. Where discarding is valid, possible forms include `#[derive(Drop)]`, `T: Drop`, `impl Fn(u8) + Drop` and `Box<dyn S + Drop>`.
- In plain Rattle, arithmetic, indexing, casts and floating-point operations can generate safety goals. The Rust dialect has different runtime semantics.
- When a library contract hides a fact about an iterator, closure, `dyn` or `Cell`, a direct loop or a generic helper may expose it to the prover.
- Raw pointers need a proof by hand, which is much more work. Where you can choose, use indices, `split_at_mut`, `Simd`, `std::slot` (`Slot`, and `Slots` on the heap) or the library's collections. Where you can't, label one block and give `f-LABEL` in `Invariants.antt`, since a label alone does nothing.
- An impl can't add clauses. Put them on the trait, over a `ghost` member.
- `println!` needs `#[unconfined]`, and then `main` can promise nothing. Put the contract on a function that it calls, or copy `cat` below.
- A bare `LIMIT` in `Some LIMIT ↦ ..` can bind a variable and match any `Some`. The equality `result ≡ Some types.LIMIT` refers to the constant.

A contract may admit an unintended result. The calendar mutation tests try such variants in a private copy and check why the prover rejected them.

## Upstream examples

| Task | Start from |
|---|---|
| Claims about standard input and output | `.rattle/rattle/tests/programs/cat`, and `cp` or `save` beside it for files |
| Recursive enums, parsers, compilers | `.rattle/rattle/examples/exprc`, `.rattle/rattle/tests/programs/set` |
| A type with an invariant and a model | `.rattle/rattle/tests/programs/set`, `.rattle/rattle/tests/programs/by_hand/slots` |
| Searching and sorting in place | `.rattle/rattle/library/core/src/slice` and `.rattle/rattle/library/core/proofs/Sequences` |
| Floats | `.rattle/rattle/tests/programs/quadratic/roots`, and Floats in [references/lemmas.md](lemmas.md) |
| SIMD | `.rattle/rattle/tests/prover/vectors`, `.rattle/rattle/tests/library/simd` |
| Threads and locks | `.rattle/rattle/tests/programs/counter`, `.rattle/rattle/tests/programs/forks` |
| Trait laws | `.rattle/rattle/tests/programs/orders`, `.rattle/rattle/tests/dialect/earliest` |
| Raw pointers | `.rattle/rattle/docs/BY_HAND.md`, then the nearest folder of `.rattle/rattle/tests/programs/by_hand`. For writes through a `&mut [T]`, `.rattle/rattle/library/core/proofs/Sequences/Sort/Swapping.antt`. |
| Existing Rust code | `.rattle/rattle/tests/dialect/README.md` |

## Where to read more

| For | Read |
|---|---|
| A message that you don't understand | [references/errors.md](errors.md) |
| A large program, or fast code under a simple spec | [references/large.md](large.md) |
| How goals and facts are named | `.rattle/rattle/compiler/proving/derivation/README.md`: Goals, Answers, What a goal knows |
| Each clause, traits, hidden parts, levels | `.rattle/rattle/docs/REFERENCE.md`, then `.rattle/rattle/compiler/proving/statements/README.md` |
| "no proof can be generated yet" | `.rattle/rattle/compiler/proving/proof-terms/README.md`: What is unsupported |
| What a verdict claims, and contracts that mislead | `.rattle/rattle/docs/THREAT_MODEL.md`, `.rattle/rattle/docs/THREAT_MODEL_DETAILS.md` |
