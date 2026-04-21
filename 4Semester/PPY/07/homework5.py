# ZD5 - Singly linked list of strings (n elements, filled by user).
#        Function 1: remove every SECOND element whose first character is lowercase.
#                    Return the count of removed elements.
#        Function 2: move the FIRST element whose length > length of BOTH previous
#                    elements to the front of the list.

from __future__ import annotations
from dataclasses import dataclass
from typing import Optional


# ── Node ──────────────────────────────────────────────────────────────────────

@dataclass
class StringNode:
    value: str
    next:  Optional["StringNode"] = None


# ── Linked list ───────────────────────────────────────────────────────────────

class StringLinkedList:
    """Singly linked list of strings."""

    def __init__(self) -> None:
        self.head: Optional[StringNode] = None

    def append(self, value: str) -> None:
        new_node = StringNode(value)
        if self.head is None:
            self.head = new_node
            return
        cur = self.head
        while cur.next:
            cur = cur.next
        cur.next = new_node

    def to_list(self) -> list[str]:
        result, cur = [], self.head
        while cur:
            result.append(cur.value)
            cur = cur.next
        return result

    def __str__(self) -> str:
        return " → ".join(f'"{v}"' for v in self.to_list()) + " → None"

    def __len__(self) -> int:
        count, cur = 0, self.head
        while cur:
            count += 1
            cur = cur.next


# ── Function 1: remove every 2nd element starting with lowercase ──────────────

def remove_every_second_lowercase(lst: StringLinkedList) -> int:
    """
    Remove every SECOND element (counting from 1) whose first character
    is a lowercase letter. Return the total count of removed elements.
    """
    removed = 0
    lowercase_count = 0     # counts elements whose first char is lowercase
    prev = None
    cur  = lst.head

    while cur:
        nxt = cur.next
        if cur.value and cur.value[0].islower():
            lowercase_count += 1
            if lowercase_count % 2 == 0:   # this is the 2nd, 4th, ... occurrence
                # Remove cur
                if prev is None:
                    lst.head = nxt
                else:
                    prev.next = nxt
                removed += 1
                cur = nxt
                continue
        prev = cur
        cur  = nxt

    return removed


# ── Function 2: move first "longer than both predecessors" element to front ───

def move_first_longer_to_front(lst: StringLinkedList) -> bool:
    """
    Find the FIRST element whose length > length of BOTH its two predecessors.
    Move it to the front of the list.
    Return True if such an element was found and moved, else False.
    """
    if lst.head is None or lst.head.next is None or lst.head.next.next is None:
        return False    # need at least 3 elements

    prev2 = lst.head
    prev1 = lst.head.next
    cur   = lst.head.next.next
    before_prev2 = None

    while cur:
        if len(cur.value) > len(prev2.value) and len(cur.value) > len(prev1.value):
            # Remove cur from its current position
            prev1.next = cur.next
            # Prepend cur to the front
            cur.next  = lst.head
            lst.head  = cur
            return True
        before_prev2 = prev2
        prev2 = prev1
        prev1 = cur
        cur   = cur.next

    return False


# ── Main ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== String Linked List (ZD5) ===\n")

    n = int(input("How many strings to enter? "))
    lst = StringLinkedList()
    for i in range(n):
        val = input(f"  Element {i+1}: ")
        lst.append(val)

    print(f"\nOriginal list:\n  {lst}")

    # Function 1
    removed = remove_every_second_lowercase(lst)
    print(f"\nAfter removing every 2nd lowercase-starting element (removed: {removed}):")
    print(f"  {lst}")

    # Function 2
    moved = move_first_longer_to_front(lst)
    if moved:
        print(f"\nAfter moving first 'longer than both predecessors' element to front:")
    else:
        print("\nNo element found that is longer than both predecessors.")
    print(f"  {lst}")


if __name__ == "__main__":
    main()
