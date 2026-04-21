# Semester 3 — PJWSTK

Academic coursework from the third semester at PJATK (Polish-Japanese Academy of Information Technology).

## Courses

| Course | Description | Technologies |
|--------|-------------|-------------|
| [ASD](ASD/) | Data Structures & Algorithms — inverted-index search engine built from scratch | Java |
| [SBD](SBD/) | Database Systems — airline schema implemented in two SQL dialects | Oracle PL/SQL, T-SQL |
| [SKJ](SKJ/) | Computer Networks in Java — TCP sockets, SSL/TLS, multi-client chat, file transfer | Java |
| [UTP](UTP/) | Advanced Java Technologies — generics, lambdas, streams, reflection, JavaBeans | Java |

---

## ASD Overview

A single substantial project — **CyberData Search Engine** — a document retrieval system built entirely without Java collection classes:

- Custom hash-map and inverted index implemented from scratch
- Polish morphological analysis for query normalization
- Log₁₀-weighted profile matching for ranked search results

See [ASD/cyberdata-search/README.md](ASD/cyberdata-search/README.md) for the full breakdown.

## SBD Overview

A continuation of the AirCore airline database project (first introduced in RBD), this time implemented in two SQL dialects to compare platforms:

- **Oracle PL/SQL** — cursors, stored procedures, triggers, sequences
- **T-SQL (SQL Server)** — equivalent schema and logic in Microsoft's dialect

See [SBD/Project/README.md](SBD/Project/README.md) for the full breakdown.

## SKJ Overview

A set of four Java networking tasks progressing from basic TCP to secure and concurrent communication:

- Plain TCP client–server communication
- SSL/TLS encrypted connections
- Multi-client chat server with concurrent session handling
- File transfer over both plain and secure channels

See [SKJ/Project/README.md](SKJ/Project/README.md) for the full breakdown.

## UTP Overview

Lab exercises and six graded projects covering the advanced end of the Java standard library:

- Generics, lambda expressions, and the Streams API
- Java Collections Framework — custom comparators, sorting, filtering
- Reflection and annotation processing
- JavaBeans property events (bounded and constrained properties)
- Internationalization (i18n) and H2 database integration
- Scripting engine integration

See [UTP/Projects/README.md](UTP/Projects/README.md) for the full breakdown.
