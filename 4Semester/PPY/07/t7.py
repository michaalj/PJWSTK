# Z7 - Singly linked list of (character, number) pairs.
#       Function: insert a new element with given data as the SECOND-TO-LAST
#       element of the list. Return the inserted node.

from __future__ import annotations
from dataclasses import dataclass
from typing import Optional


# ── Data structures ───────────────────────────────────────────────────────────

@dataclass
class CharNumPair:
    char:   str
    number: int

    def __str__(self) -> str:
        return f"('{self.char}', {self.number})"


@dataclass
class PairNode:
    data: CharNumPair
    next: Optional["PairNode"] = None


class PairLinkedList:
    """Singly linked list of CharNumPair records."""

    def __init__(self) -> None:
        self.head: Optional[PairNode] = None

    def append(self, pair: CharNumPair) -> None:
        new_node = PairNode(pair)
        if self.head is None:
            self.head = new_node
            return
        current = self.head
        while current.next:
            current = current.next
        current.next = new_node

    def insert_second_to_last(self, pair: CharNumPair) -> PairNode:
        """
        Insert `pair` as the second-to-last element.
        If list is empty or has 1 element, prepend before the last.
        Return the new node.
        """
        new_node = PairNode(pair)

        # Empty list: new node is both first and last
        if self.head is None:
            self.head = new_node
            return new_node

        # Only one element: insert before it (new node becomes first, old becomes last)
        if self.head.next is None:
            new_node.next = self.head
            self.head = new_node
            return new_node

        # General case: traverse to second-to-last position
        current = self.head
        while current.next and current.next.next:
            current = current.next

        # Insert between current and current.next (the last node)
        new_node.next = current.next
        current.next  = new_node
        return new_node

    def __str__(self) -> str:
        parts, current = [], self.head
        while current:
            parts.append(str(current.data))
            current = current.next
        return " → ".join(parts) + " → None"

    def __len__(self) -> int:
        count, current = 0, self.head
        while current:
            count += 1
            current = current.next
        return count


# ── Demo ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== Pair Linked List — Insert Second-to-Last (Z7) ===\n")

    lst = PairLinkedList()
    for char, num in [('a', 1), ('b', 2), ('c', 3), ('d', 4)]:
        lst.append(CharNumPair(char, num))

    print(f"Original list ({len(lst)} elements):\n  {lst}\n")

    new_pair = CharNumPair('X', 99)
    inserted = lst.insert_second_to_last(new_pair)

    print(f"Inserted {inserted.data} as second-to-last.")
    print(f"Updated list ({len(lst)} elements):\n  {lst}")

    # Edge: single-element list
    print("\n--- Edge case: single-element list ---")
    lst2 = PairLinkedList()
    lst2.append(CharNumPair('z', 0))
    print(f"Before: {lst2}")
    lst2.insert_second_to_last(CharNumPair('Y', 7))
    print(f"After : {lst2}")


if __name__ == "__main__":
    main()
