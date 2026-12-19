# rattle_kasuari

Drag a divider between two panes in an 80-column window. Both panes keep their minimum widths.

```rattle
#![dialect(Rust)]

use rattle_kasuari::{Solver, Strength, Variable};
use rattle_kasuari::WeightedRelation::{EQ, GE};

fn resize(targets: &[f64]) -> Vec<(f64, f64)> {
    let sidebar = Variable::new();
    let content = Variable::new();
    let mut solver = Solver::new();
    solver
        .add_constraints([
            sidebar + content | EQ(Strength::REQUIRED) | 80.0,
            sidebar | GE(Strength::REQUIRED) | 20.0,
            content | GE(Strength::REQUIRED) | 36.0,
        ])
        .unwrap();

    solver.add_edit_variable(sidebar, Strength::STRONG).unwrap();
    let mut widths = Vec::new();
    for &target in targets {
        solver.suggest_value(sidebar, target).unwrap();
        widths.push((solver.get_value(sidebar), solver.get_value(content)));
    }
    widths
}

fn main() {
    println!("{:?}", resize(&[30.0, 55.0, 10.0]));
}
```

The resulting widths are `[(30.0, 50.0), (44.0, 36.0), (20.0, 60.0)]`.

Add `//lib/kasuari:rattle_kasuari` and `@rattle//library/std` to your Bazel target. Run the [splitter example](examples/src/main.rt) with `bazelisk run //lib/kasuari/examples:splitter`.

## Switch a pane between compact and expanded modes

A sidebar has a preferred width of 40 columns. Compact mode caps it at 24. Keep a handle to the cap so you can release it without rebuilding the solver.

```rattle
#![dialect(Rust)]
use rattle_kasuari::{AddConstraintError, Constraint, Solver, Strength, Variable};
use rattle_kasuari::WeightedRelation::{EQ, LE};

fn main() {
    let panel = Variable::new();
    let compact: Constraint = panel | LE(Strength::REQUIRED) | 24.0;
    let mut solver = Solver::new();
    solver.add_constraint(panel | EQ(Strength::WEAK) | 40.0).unwrap();
    solver.add_constraint(compact.clone()).unwrap();
    assert_eq!(solver.fetch_changes(), &[(panel, 24.0)]);

    let pinned: Constraint = panel | EQ(Strength::REQUIRED) | 36.0;
    assert_eq!(solver.add_constraint(pinned.clone()),
               Err(AddConstraintError::UnsatisfiableConstraint));
    assert_eq!(solver.get_value(panel), 24.0);

    solver.remove_constraint(&compact).unwrap();
    assert_eq!(solver.fetch_changes(), &[(panel, 40.0)]);
    solver.add_constraint(pinned).unwrap();
    assert_eq!(solver.fetch_changes(), &[(panel, 36.0)]);
    assert!(solver.fetch_changes().is_empty());
}
```

A renderer can update just the entries returned by `fetch_changes()`. Fetch once per frame after applying the changes you want the user to see together.

## Working with constraints

- Use `EQ`, `LE` and `GE` between linear expressions. A `REQUIRED` relation must hold. Conflicting required relations return `AddConstraintError::UnsatisfiableConstraint`.
- `STRONG`, `MEDIUM` and `WEAK` are weights on absolute error. The solver minimizes their combined cost.
- Use an edit variable for a changing target. `fetch_changes()` yields the values that changed since the previous fetch. `get_value()` leaves that list intact.
- Keep a clone of a constraint to remove it later. Rebuilding the same expression creates a distinct constraint. `reset()` clears the whole system.

This native Rattle port of Kasuari 0.4.12 uses the Cassowary algorithm with floating-point coefficients. See [LICENSE](LICENSE) for the upstream MIT notice.

## Caveats / Unsupported

- The solver handles linear relations over real-valued variables. Integer constraints, products of variables and strict inequalities are unsupported. Round display coordinates after solving.
- Use finite inputs of comparable scale. The solver uses `f64` and treats coefficients smaller than `1e-8` in magnitude as zero when building rows. Very small terms can disappear.
- When several solutions have the same cost, Rattle chooses pivots in a fixed order. Rust Kasuari can choose differently across runs. Add a weak preference if the choice matters.
- `add_constraints()` stops at the first error. Earlier successful additions stay in the solver. Large systems of pairwise constraints can be expensive to build, so use edit variables for repeated adjustments.
- This port uses the Rattle standard library's `AtomicUsize` for variable IDs and `Arc` for shared constraints. Rust's `no_std` and `portable-atomic` configurations are unavailable.
