# Z6 - Singly linked list of Person(first_name, last_name) records.
#       Function:
#         - If the list has at least 3 people with the same first name,
#           remove the SECOND element of the list.
#         - Append the exam author's record at the end.
#         - Return the appended element.

from __future__ import annotations
from dataclasses import dataclass
from typing import Optional


# ── Data structures ───────────────────────────────────────────────────────────

@dataclass
class Person:
    first_name: str
    last_name:  str

    def __str__(self) -> str:
        return f"{self.first_name} {self.last_name}"


@dataclass
class PersonNode:
    data: Person
    next: Optional["PersonNode"] = None


class PersonLinkedList:
    """Singly linked list of Person records."""

    def __init__(self) -> None:
        self.head: Optional[PersonNode] = None

    def append(self, person: Person) -> PersonNode:
        """Append a person and return the new node."""
        new_node = PersonNode(person)
        if self.head is None:
            self.head = new_node
            return new_node
        current = self.head
        while current.next:
            current = current.next
        current.next = new_node
        return new_node

    def remove_second(self) -> bool:
        """Remove the second element (index 1). Returns True if done."""
        if self.head is None or self.head.next is None:
            return False
        self.head.next = self.head.next.next
        return True

    def count_first_name(self, name: str) -> int:
        """Count how many people share the given first name."""
        count, current = 0, self.head
        while current:
            if current.data.first_name == name:
                count += 1
            current = current.next
        return count

    def all_first_names(self) -> set[str]:
        names, current = set(), self.head
        while current:
            names.add(current.data.first_name)
            current = current.next
        return names

    def __str__(self) -> str:
        parts, current = [], self.head
        while current:
            parts.append(str(current.data))
            current = current.next
        return " → ".join(parts) + " → None"


# ── Core function ─────────────────────────────────────────────────────────────

EXAM_AUTHOR = Person("Jan", "Kowalski")   # exam author's record


def process_list(lst: PersonLinkedList) -> PersonNode:
    """
    If ≥3 people share any first name → remove 2nd element.
    Append the exam author at the end.
    Return the appended node.
    """
    # Check if any first name appears 3+ times
    for name in lst.all_first_names():
        if lst.count_first_name(name) >= 3:
            lst.remove_second()
            print(f"  Removed 2nd element (≥3 people named '{name}' found).")
            break

    new_node = lst.append(EXAM_AUTHOR)
    return new_node


# ── Demo ──────────────────────────────────────────────────────────────────────

def main() -> None:
    print("=== Person Linked List (Z6) ===\n")

    lst = PersonLinkedList()
    people = [
        Person("Anna", "Smith"),
        Person("Bob",  "Jones"),
        Person("Anna", "Brown"),
        Person("Carol","White"),
        Person("Anna", "Davis"),   # 3rd "Anna" — triggers removal
    ]
    for p in people:
        lst.append(p)

    print(f"Original list:\n  {lst}\n")

    appended = process_list(lst)

    print(f"After processing:\n  {lst}")
    print(f"\nAppended element: {appended.data}")


if __name__ == "__main__":
    main()
