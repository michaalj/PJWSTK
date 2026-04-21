# Z7 - Read n line segments into arrays A and B.
#       Each segment is a pair of points (start, end); each point is (x, y).
#       Display segments whose length > average length by at least:
#         - 2 units (from array A)
#         - 5 units (from array B)
#       Use dedicated functions for all operations.

import math
import random

N = 8   # number of segments (constant)


# ── Data structures ───────────────────────────────────────────────────────────

Point   = tuple[float, float]
Segment = tuple[Point, Point]


# ── Functions ─────────────────────────────────────────────────────────────────

def segment_length(seg: Segment) -> float:
    """Return the Euclidean length of a segment."""
    (x1, y1), (x2, y2) = seg
    return math.sqrt((x2 - x1)**2 + (y2 - y1)**2)


def average_length(segments: list[Segment]) -> float:
    """Return the average length of a list of segments."""
    if not segments:
        return 0.0
    return sum(segment_length(s) for s in segments) / len(segments)


def filter_by_excess(segments: list[Segment], min_excess: float) -> list[tuple[int, Segment, float]]:
    """
    Return segments whose length exceeds the average by at least min_excess.

    Returns list of (index, segment, length).
    """
    avg = average_length(segments)
    return [
        (i, seg, segment_length(seg))
        for i, seg in enumerate(segments)
        if segment_length(seg) - avg >= min_excess
    ]


def random_segment(low: float = -10.0, high: float = 10.0) -> Segment:
    coord = lambda: round(random.uniform(low, high), 2)
    return ((coord(), coord()), (coord(), coord()))


def print_segments(name: str, segments: list[Segment]) -> None:
    print(f"\nArray {name} ({len(segments)} segments):")
    print(f"  {'#':>3}  {'Start':>16}  {'End':>16}  {'Length':>8}")
    print("  " + "-" * 50)
    for i, seg in enumerate(segments):
        p1, p2 = seg
        length = segment_length(seg)
        print(f"  {i:>3}  {str(p1):>16}  {str(p2):>16}  {length:>8.4f}")


def report(name: str, segments: list[Segment], min_excess: float) -> None:
    avg = average_length(segments)
    result = filter_by_excess(segments, min_excess)

    print(f"\n  Average length in {name}: {avg:.4f}")
    print(f"  Segments with length ≥ avg + {min_excess}:")

    if result:
        for idx, seg, length in result:
            excess = length - avg
            print(f"    [{idx}] length = {length:.4f}  (excess = +{excess:.4f})  {seg}")
    else:
        print("    None found.")


# ── Main ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== Line Segment Filter (Z7) ===")

    A: list[Segment] = [random_segment() for _ in range(N)]
    B: list[Segment] = [random_segment(-20, 20) for _ in range(N)]

    print_segments("A", A)
    print_segments("B", B)

    print("\n--- Filtered results ---")
    report("A", A, min_excess=2.0)
    report("B", B, min_excess=5.0)


if __name__ == "__main__":
    main()
