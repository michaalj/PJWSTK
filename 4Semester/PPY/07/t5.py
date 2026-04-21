# Z5 - Singly linked list of integers.
#       Function: append the maximum value to the end, then remove the element
#       at a given index (if it exists). Return True if removal occurred, else False.

from __future__ import annotations
from dataclasses import dataclass
from typing import Optional


# ── Node ──────────────────────────────────────────────────────────────────────

@dataclass
class Node:
    value: int
    next:  Optional["Node"] = None


# ── Singly Linked List ────────────────────────────────────────────────────────

class SinglyLinkedList:
    """Simple singly linked list of integers."""

    def __init__(self) -> None:
        self.head: Optional[Node] = None

    # ── Basic operations ──────────────────────────────────────────────────────

    def append(self, value: int) -> None:
        """Append a value to the tail."""
        new_node = Node(value)
        if self.head is None:
            self.head = new_node
            return
        current = self.head
        while current.next:
            current = current.next
        current.next = new_node

    def to_list(self) -> list[int]:
        result, current = [], self.head
        while current:
            result.append(current.value)
            current = current.next
        return result

    def __str__(self) -> str:
        return " → ".join(str(v) for v in self.to_list()) + " → None"

    def __len__(self) -> int:
        count, current = 0, self.head
        while current:
            count += 1
            current = current.next
        return count

    def maximum(self) -> Optional[int]:
        """Return the maximum value in the list, or None if empty."""
        if self.head is None:
            return None
        max_val = self.head.value
        current = self.head.next
        while current:
            if current.value > max_val:
                max_val = current.value
            current = current.next
        return max_val

    def remove_at(self, index: int) -> bool:
        """
        Remove element at position `index` (0-based).
        Returns True if removed, False if index is out of range.
        """
        if self.head is None or index < 0:
            return False

        if index == 0:
            self.head = self.head.next
            return True

        current = self.head
        for _ in range(index - 1):
            if current.next is None:
                return False
            current = current.next

        if current.next is None:
            return False

        current.next = current.next.next
        return True


# ── Main function ─────────────────────────────────────────────────────────────

def append_max_and_remove(linked_list: SinglyLinkedList, remove_index: int) -> bool:
    """
    1. Append the maximum value found in the list to its end.
    2. Remove the element at `remove_index`.
    3. Return True if removal occurred, False otherwise.
    """
    max_val = linked_list.maximum()
    if max_val is not None:
        linked_list.append(max_val)
    removed = linked_list.remove_at(remove_index)
    return removed


# ── Demo ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== Singly Linked List — Append Max & Remove (Z5) ===\n")

    # Build list
    lst = SinglyLinkedList()
    for v in [5, 3, 9, 1, 7]:
        lst.append(v)

    print(f"Original list   : {lst}")
    print(f"Max value       : {lst.maximum()}")

    remove_idx = 2
    removed = append_max_and_remove(lst, remove_idx)

    print(f"\nAfter appending max and removing index {remove_idx}:")
    print(f"  List     : {lst}")
    print(f"  Removed  : {removed}")

    # Edge: remove out-of-range index
    lst2 = SinglyLinkedList()
    for v in [10, 20]:
        lst2.append(v)
    removed2 = append_max_and_remove(lst2, 99)
    print(f"\nEdge case (index 99 on 3-elem list):")
    print(f"  List     : {lst2}")
    print(f"  Removed  : {removed2}")


if __name__ == "__main__":
    main()
