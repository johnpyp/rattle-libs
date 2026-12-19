"""Inventory public Rust paths for an API port using rustdoc's JSON output.

Names are a checklist. Signatures, behavior, performance and safety require
independent tests. This excludes blanket trait impls and private modules, and
resolves public re-exports instead of guessing the path from the file name.
"""

import argparse
import json
from pathlib import Path


def public_items(doc, *, traits=False):
    """Yield (public path, kind, owner, node) for consumers of rustdoc JSON.

    Members and trait implementations carry their containing type as owner.
    Free items have no owner. Re-exports and distinct impls with the same
    trait name can produce repeated paths. Use inventory() for unique names.
    """

    items = {int(k): v for k, v in doc["index"].items()}
    root = items[doc["root"]]
    seen = set()

    def visit(node, path):
        kind, detail = next(iter(node["inner"].items()))
        if kind == "use":
            target = items.get(detail["id"])
            if target is not None and target["crate_id"] == root["crate_id"]:
                if detail["is_glob"]:
                    yield from visit(target, path)
                else:
                    yield from visit(target, path + (detail["name"],))
            return
        if (node["id"], path) in seen:
            return
        seen.add((node["id"], path))
        if kind == "module":
            if detail.get("is_stripped"):
                return
            for child_id in detail["items"]:
                child = items[child_id]
                if child["visibility"] != "public":
                    continue
                name = child["name"]
                child_kind = next(iter(child["inner"]))
                if name is None and child_kind != "use":
                    continue
                if name and name.startswith("__"):
                    continue
                yield from visit(child, path + ((name,) if name else ()))
            return

        yield "::".join(path), kind, None, node
        if kind not in ("trait", "struct", "enum", "union", "type_alias"):
            return
        if kind == "trait":
            for member_id in detail["items"]:
                member = items[member_id]
                yield "::".join((*path, member["name"])), "trait_item", node, member
            return
        for variant_id in detail.get("variants", []):
            variant = items[variant_id]
            yield "::".join((*path, variant["name"])), "variant", node, variant
        for impl_id in detail.get("impls", []):
            block = items[impl_id]["inner"]["impl"]
            if block.get("trait") is not None:
                if traits and not (block.get("is_synthetic") or block.get("blanket_impl")):
                    label = "::".join(path) + " as " + block["trait"]["path"]
                    yield label, "trait_impl", node, items[impl_id]
                continue
            for member_id in block["items"]:
                member = items[member_id]
                if member["visibility"] == "public":
                    name = "::".join((*path, member["name"]))
                    yield name, next(iter(member["inner"])), node, member

    yield from visit(root, (root["name"],))


def inventory(doc, *, traits=False):
    entries = public_items(doc, traits=traits)
    return sorted({(name, kind) for name, kind, _, _ in entries})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rustdoc", type=Path)
    parser.add_argument("--traits", action="store_true")
    args = parser.parse_args()
    for name, kind in inventory(json.loads(args.rustdoc.read_bytes()), traits=args.traits):
        print(name, kind, sep="\t")
