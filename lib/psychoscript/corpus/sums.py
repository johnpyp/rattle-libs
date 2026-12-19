"""Independent binary64 oracle for the pinned std-sum-precise inputs."""

from fractions import Fraction
import math
import struct

COUNT = 814
# Observe the guest's actual input bits. This avoids reproducing the guest's
# random-number generator, decimal formatting or exponentiation in Python.
PROBE = """
const sums = []
const view = new DataView(new ArrayBuffer(8))
function words(n) {
  view.setFloat64(0, n)
  return [view.getUint32(0), view.getUint32(4)]
}
function observe(values) {
  const result = Math.sumPrecise(values)
  sums.push([values.map(words), words(result)])
  return result
}
"""


def instrument(case):
    """Transform only the in-memory copy authenticated by upstream.recordings."""
    source = case["source"]
    if case["name"] != "std-sum-precise" or len(case["value"]) != COUNT:
        raise ValueError("Expected the pinned 814-sum recording")
    body, end, _ = source.partition("return out.map(String)")
    if not end or body.count("Math.sumPrecise(") != 12:
        raise ValueError("Unexpected sum generator")
    body = body.replace("Math.sumPrecise(", "observe(")
    # One synthetic handoff resumes with both measured and pending sums.
    body = body.replace("\nfor (", "\nawait tools.echo({ id: 1 })\nfor (", 1)
    return dict(case, source=PROBE + body + "\nreturn [out.map(String), sums]")


def number(words):
    return struct.unpack(">d", struct.pack(">II", *words))[0]


def rounded(inputs):
    values = [number(pair) for pair in inputs]
    # Empty and all-negative-zero inputs have negative zero as their sum.
    if all(x == 0 and math.copysign(1, x) < 0 for x in values):
        return -0.0
    exact = sum(map(Fraction.from_float, values), Fraction())
    try:
        return float(exact)
    except OverflowError:
        return math.inf if exact > 0 else -math.inf


def compare(case, result):
    if not result["ok"] or result["logs"] != case["logs"]:
        return "Expected a successful sum probe with unchanged logs"
    recorded, sums = result["value"]
    if len(recorded) != COUNT or len(sums) != COUNT:
        return f"Expected {COUNT} observations"
    for i, (inputs, output) in enumerate(sums):
        expected = rounded(inputs)
        actual = number(output)
        if expected.hex() != actual.hex():
            return f"Sum {i} expected {expected.hex()}, got {actual.hex()}"
    differences = sum(a != b for a, b in zip(recorded, case["value"], strict=True))
    print(f"Exact sums {COUNT}/{COUNT} matched. {differences} strings differ from the recording.")
    return None
