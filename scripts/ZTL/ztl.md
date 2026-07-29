# ZTL Architecture & Extension Guide

## 1. Philosophy

ZTL (Zettelkasten Tooling Layer) is **UUID‑centric**. Every operation—tagging, linking, searching, traversal—ultimately passes **UUIDs** between small, composable programs.

Key principles:

* **Content-addressability by inode, identity by UUID**
* **Plaintext is the database** (grep/awk/sed are first‑class tools)
* **Hard links preserve truth**, metadata tracks intent
* **Programs do one thing** and communicate via UUID streams

Think of ZTL as a *minimalist metadata bus* for files.

---

## 2. Core Data Model

> ZTL maintains *two* complementary tag indexes for speed and flexibility:
>
> * `tags.txt` (tag → UUIDs)
> * `file-tags.txt` (UUID → tags)
>
> All core scripts must keep **both** in sync.

### 2.1 UUID

* 10 hex characters
* Immutable identity of a logical note/file
* Never reused
* Passed between scripts via stdout, pipes, args

UUIDs are **the only stable reference**. Paths, filenames, and titles are mutable.

---

### 2.2 Directory Layout

```
ZTL_ROOT/
├── files/
│   ├── <uuid>.<ext>   # hard link (canonical snapshot)
│   └── <uuid>         # symlink to original path (mutable)
├── index.txt
├── tags.txt
├── taglist.txt
├── links.txt
└── .git/
```

#### `files/`

* Canonical storage via **hard links**
* Guarantees content integrity
* Never edited directly
* Ignored by git

---

### 2.3 Metadata Files

ZTL deliberately duplicates certain relationships to optimize for different access patterns. Redundancy is acceptable **only** when consistency is mechanically enforceable.

#### `index.txt`

```
Title | /absolute/path/to/file | uuid
```

Purpose:

* Human‑readable registry
* Primary lookup table
* Source of truth for path tracking

Constraints:

* One UUID per line
* UUID must be last field
* Delimiter must remain `|`

---

#### `tags.txt`

```
tag: uuid1 uuid2 uuid3
```

Purpose:

* Fast reverse lookup (tag → UUIDs)
* Optimized for `grep '^tag:'`

Notes:

* Order is not significant
* Empty tag lines should be removed by cleaners
* Must be kept consistent with `file-tags.txt`

---

#### `file-tags.txt`

```
uuid1: tag1 tag2
uuid2: tag1 tag3
```

Purpose:

* Fast forward lookup (UUID → tags)
* Avoids scanning `tags.txt` when displaying a note
* Enables constant-time tag listing for a UUID

Rules:

* One UUID per line
* Tags are space-separated
* Line must exist for every tagged UUID
* Canonical source when *editing* tags

`tags.txt` is a **derived index**; `file-tags.txt` is the **authoritative tag set per file**.

---

```
tag: uuid1 uuid2 uuid3
```

Purpose:

* Fast reverse lookup (tag → UUIDs)
* Optimized for `grep '^tag:'`

Notes:

* Order is not significant
* Empty tag lines should be removed by cleaners

---

#### `taglist.txt`

```
tag1
tag2
tag3
```

Purpose:

* Canonical tag vocabulary
* Autocomplete source
* UI hinting

Never contains UUIDs.

---

#### `links.txt`

```
uuidA: uuidB uuidC
```

Meaning:

* Directed graph
* `uuidA → uuidB`

Use cases:

* Zettelkasten references
* Citation graphs
* Concept dependency trees

---

## 3. Identity vs Location

ZTL explicitly separates:

| Concept       | Mutable | Stored Where |
| ------------- | ------- | ------------ |
| UUID          | ❌       | everywhere   |
| File contents | ❌       | `files/`     |
| File path     | ✅       | `index.txt`  |
| Filename      | ✅       | external FS  |
| Tags          | ✅       | `tags.txt`   |
| Links         | ✅       | `links.txt`  |

This enables **robust rename and move detection**.

---

## 4. Integrity Guarantees

ZTL relies on **inode equality**:

* Hard link inode == original inode ⇒ same file
* Path deleted but inode exists elsewhere ⇒ moved
* Hard link missing ⇒ corruption

`ztl-clean` enforces:

* Detection of moves
* Recovery of renamed files
* Optional pruning of deleted content

The hard link is always the anchor of truth.

---

## 5. API Boundary & Script Contracts

ZTL enforces a **hard API boundary**.

> **All mutations MUST be performed through the ZTL core scripts.**
> Direct edits to metadata files are forbidden outside these scripts.

The `core/` directory *is* the ZTL API.

```
core/
├── ztl-init.sh
├── ztl-add.sh
├── ztl-rm.sh
├── ztl-clean.sh
├── ztl-link.sh
├── ztl-tag.sh
├── ztl-untag.sh
├── ztl-rm-tag.sh
├── ztl-rename-tag.sh
└── ztl-add-tag.sh
```

Any script outside `core/` must treat ZTL as **read-only** unless it calls one of these entry points.

This rule guarantees:

* Invariants are preserved
* Git history reflects intent
* Redundant indexes remain consistent

Violating this boundary is considered **metadata corruption**.

---

### 5.1 Script Contracts

All ZTL scripts should follow these rules:

### 5.1 Input

* Accept UUIDs as positional args **or** stdin
* Never assume filenames
* Never parse `files/` directly unless validating

### 5.2 Output

* Print UUIDs one per line for chaining
* Human output goes to stderr if scripting

Example:

```sh
ztl-tag-search math | ztl-open
```

---

## 6. Searching & Fuzzy Finding

With `file-tags.txt`, most interactive queries avoid global scans.

### 6.1 Title Search

```sh
grep -i "calculus" index.txt | awk -F' \| ' '{print $3}'
```

### 6.2 Tag Search

**Tag → UUIDs (fast):**

```sh
grep '^math:' tags.txt | cut -d':' -f2
```

**UUID → Tags (O(1)):**

```sh
grep '^a1b2c3d4e5:' file-tags.txt | cut -d':' -f2
```

```sh
grep '^math:' tags.txt | cut -d':' -f2
```

### 6.3 FZF Integration

Recommended pattern:

```sh
cut -d'|' -f1,3 index.txt \
| sed 's/ | /\t/' \
| fzf --with-nth=1 \
| cut -f2
```

Returns UUID only.

### 6.4 Composed Queries

```sh
ztl-tag-search physics \
| ztl-linked-to \
| ztl-title-grep quantum
```

Pipelines > monoliths.

---

## 7. Linking as a Graph

Treat `links.txt` as an adjacency list.

Common operations:

* Outbound links: `^uuid:`
* Inbound links: `grep ' uuid$'`
* BFS/DFS traversal via shell loops

This enables:

* Knowledge graphs
* Citation trees
* Concept evolution tracking

---

## 8. Git as History Engine

Git stores **metadata evolution**, not files.

Benefits:

* Undo tagging mistakes
* Inspect link history
* Time‑travel your thinking

Rules:

* Commit after every semantic operation
* Never rewrite history automatically

---

## 9. Tag Algebra

ZTL treats tags as elements of a formally closed algebra. Every tag operation corresponds to a precise transformation on the underlying sets, with no side effects outside the tag system.

### 9.1 Tag Sets

* For each UUID `u`, let **T(u)** be the set of tags attached to that file (stored in `file-tags.txt`).
* For each tag `t`, let **U(t)** be the set of UUIDs carrying that tag (stored in `tags.txt`).

The system invariant is:

> For all `u` and `t`:
> `t ∈ T(u)` **iff** `u ∈ U(t)`

All tag scripts exist solely to preserve this invariant.

---

### 9.2 Algebraic Operations

| Operation   | Script                 | Algebraic Meaning             |
| ----------- | ---------------------- | ----------------------------- |
| Attach tag  | `ztl-tag u t`          | `T(u) := T(u) ∪ {t}`          |
| Detach tag  | `ztl-untag u t`        | `T(u) := T(u) − {t}`          |
| Destroy tag | `ztl-rm-tag t`         | `∀u: T(u) := T(u) − {t}`      |
| Rename tag  | `ztl-rename-tag t₁ t₂` | `∀u: replace t₁ → t₂ in T(u)` |

All operations are **total**, **idempotent**, and **order-independent**.

---

### 9.3 Canonical Sources

* `file-tags.txt` is the **authoritative representation** of `T(u)`
* `tags.txt` is a **derived inverted index** of `U(t)`
* `taglist.txt` defines the **domain of valid tags**

No script may violate this hierarchy.

---

## 10. Core Mutation Scripts

ZTL treats *removal* operations as first‑class, explicit actions. Tag removal exists at two distinct levels and both are required for a closed, auditable system.

### 9.1 `ztl-untag`

Removes a tag from a **single UUID**.

> Renamed from `ztl-rm-tag` to make the semantic distinction explicit: this removes an association, not the tag itself.

Responsibilities:

* Remove tag from `file-tags.txt` (authoritative)
* Remove UUID from `tags.txt`
* Optionally prune empty tag entries
* Never touch `index.txt`

---

### 9.2 `ztl-rm-tag`

Removes a tag **from all files and from existence**.

This is the canonical *destructive* tag operation. If the tag ceases to exist conceptually, this is the only valid script.

Responsibilities:

* Remove the tag from every UUID in `file-tags.txt`
* Remove the tag line entirely from `tags.txt`
* Remove the tag from `taglist.txt`
* Leave other metadata untouched

This operation is destructive and must be explicit.

---

## 10. Extension Patterns

### 9.1 New Scripts Should

* Read from stdin
* Emit UUIDs
* Touch at most one metadata file
* Be idempotent

### 9.2 Recommended Additions

* `ztl-open <uuid>`
* `ztl-search <query>`
* `ztl-fzf`
* `ztl-backlinks <uuid>`
* `ztl-graph-export dot`
* `ztl-orphans`

---

## 10. Anti‑Patterns

Avoid:

* Storing paths anywhere but `index.txt`
* Encoding meaning into filenames
* Writing binary metadata
* Centralized "do everything" scripts
* Assuming tags imply hierarchy

---

## 11. Mental Model

ZTL is not a notes app.

It is:

> A **file identity layer** that turns your filesystem into a programmable knowledge graph.

UUIDs are the currency. Everything else is a view.

---

## 12. Final Rule

If a new feature cannot be expressed as:

```sh
uuid_stream → transform → uuid_stream
```

it probably doesn’t belong in core ZTL.

