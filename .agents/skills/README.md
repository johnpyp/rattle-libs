# Rattle and AnTT references

- [Rattle](rattle/SKILL.md) covers language features with examples from the libraries.
- [AnTT](antt/SKILL.md) connects executable contracts to the corresponding definitions, proofs and Bazel targets.

These local adaptations draw on [Anthropic’s skills](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56/skills)
at the revision pinned in [tools/bootstrap.sh](../../tools/bootstrap.sh).
The language examples and lookup tables retain upstream material under the
[Apache 2.0 license](LICENSE). See the [upstream notice](NOTICE).

The files work on a fresh clone. Paths beginning with `.rattle/` refer to
additional upstream sources available after bootstrap. When the pin changes,
the relevant comparison is the diff between upstream revisions under
`skills/`. Copying over these files would erase the local examples and conventions.
