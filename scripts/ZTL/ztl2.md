# ZTL Architecture & Extension Guide

## 1. Philosophy

ZTL (Zettelkasten Tooling Layer) is **UUID-centric**. Every operation—tagging, linking, searching, traversal—ultimately passes **UUIDs** between small, composable programs.

Key principles:

* **Content-addressability by inode, identity by UUID**
* **Plaintext is the database** (grep/awk/sed are first-class tools)
* **Hard links preserve truth**, metadata tracks intent
* **Programs do one thing** and communicate via text streams

Think of ZTL as a *metadata bus* for files.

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

## 3. Core Scripts (API)

All scripts that **mutate metadata** live in `core/`:

```
core/
├── ztl-add-tag.sh       # Add a new tag to the vocabulary
├── ztl-add.sh           # Add a new file
├── ztl-move.sh          # Chagne file path
├── ztl-clean.sh         # Repair moves, deletes, and inconsistencies
├── ztl-init.sh          # Initialize a ZTL repository
├── ztl-link.sh          # Link two UUIDs
├── ztl-name.sh          # Change the title of a file
├── ztl-rename-tag.sh    # Rename a tag globally
├── ztl-rm-tag.sh        # Remove a tag from all files and the system
├── ztl-rm.sh            # Remove a file and its references
├── ztl-tag.sh           # Tag a file
├── ztl-unlink.sh        # Remove links between UUIDs
└── ztl-untag.sh         # Remove a tag from a single file
```

### Core Scripts: Usage Summary

All **mutations** of ZTL metadata must go through these scripts. Each script accepts **UUIDs, tags, or paths** as arguments and performs a single, well-defined action.

| Script              | Purpose                                                              | Usage                                            |
| ------------------- | -------------------------------------------------------------------- | ------------------------------------------------ |
| `ztl-init.sh`       | Initialize a new ZTL repository structure                            | `ztl-init [directory_name]`                      |
| `ztl-move.sh`       | Change file path for uuid                                            | `Usage: ztl-move.sh <uuid> <new_absolute_path>`  |
| `ztl-add.sh`        | Add a new file to ZTL, generate UUID, and optionally add tags        | `ztl-add <file_path> [title] [tag1,tag2,...]`    |
| `ztl-rm.sh`         | Remove a file from ZTL, including links and tags                     | `ztl-rm <uuid>`                                  |
| `ztl-tag.sh`        | Assign a tag to an existing file                                     | `ztl-tag <uuid> <tag>`                           |
| `ztl-add-tag.sh`    | Add a new tag to the system without linking it to a file             | `ztl-add-tag <tag>`                              |
| `ztl-rm-tag.sh`     | Remove a tag completely from all files and delete it from the system | `ztl-rm-tag <tag>`                               |
| `ztl-link.sh`       | Create a directed link between two UUIDs                             | `ztl-link <source_uuid> <target_uuid>`           |
| `ztl-unlink.sh`     | Remove one or more directed links from a source UUID                 | `ztl-unlink <from_uuid> <to_uuid> [to_uuid ...]` |
| `ztl-name.sh`       | Change the title of a file (UUID remains unchanged)                  | `ztl-name <uuid> <new_title>`                    |
| `ztl-rename-tag.sh` | Rename a tag globally across all files and indices                   | `ztl-rename-tag <old_tag> <new_tag>`             |
| `ztl-untag.sh`      | Remove a tag from a single file                                      | `ztl-untag <uuid> <tag>`                         |
| `ztl-clean.sh`      | Detect moved or deleted files and fixes indicies                     | `ztl-clean [--dry-run]`                          |

**Rules & Notes:**

* Scripts emit **Tags/UUIDs** for chaining in pipelines.
* Scripts must **not be bypassed**; no metadata should be edited manually outside `core/`.
* Arguments may be passed **via stdin** or **as positional parameters**.
* Each script modifies **at most one metadata file** per invocation to maintain consistency.

Example pipelines:

```sh
ztl-tag-search physics | ztl-linked-to | ztl-open
ztl-fzf | ztl-tag "reviewed"
```

---

## 4. Tagging Principles

* `file-tags.txt` is the authoritative source for which tags a file has.
* `tags.txt` is a derived reverse index for fast tag-to-UUID lookup.
* Tag operations include:

  * **Adding a tag to a file**: `ztl-tag`
  * **Removing a tag from a file**: `ztl-untag`
  * **Adding a new tag to the vocabulary**: `ztl-add-tag`
  * **Renaming a tag everywhere**: `ztl-rename-tag`
  * **Deleting a tag globally**: `ztl-rm-tag`

All tag mutations must be done through these core scripts.

---

## 5. Linking Principles

* `links.txt` represents a **directed graph** of UUIDs.
* Operations:

  * `ztl-link` creates a link between two UUIDs.
  * `ztl-unlink` removes one or more links from a source UUID.

Links are used for knowledge graphs, citation trees, or concept dependencies.

---

## 6. Searching & Fuzzy Finding

* **Title search**: `grep -i "keyword" index.txt | awk -F' \| ' '{print $3}'`
* **Tag search**: `grep '^math:' tags.txt | cut -d':' -f2`
* **UUID → tags**: `grep '^uuid:' file-tags.txt | cut -d':' -f2`
* **Fuzzy selection with fzf**:

```sh
cut -d'|' -f1,3 index.txt \
| sed 's/ | /\t/' \
| fzf --with-nth=1 \
| cut -f2
```

All queries should **emit UUIDs**, not paths or filenames.

---

## 7. Identity vs Location

| Concept       | Mutable | Stored Where                 |
| ------------- | ------- | ---------------------------- |
| UUID          | ❌       | everywhere                   |
| File contents | ❌       | `files/`                     |
| File path     | ✅       | `index.txt`                  |
| Filename      | ✅       | filesystem                   |
| Title         | ✅       | `index.txt` via `ztl-name`   |
| Tags          | ✅       | `file-tags.txt` / `tags.txt` |
| Links         | ✅       | `links.txt`                  |

* Renames and moves are detected via inode equality.
* Hard links in `files/` are always the canonical content anchor.

---

## 8. Integrity & Maintenance

* `ztl-clean` repairs moved or deleted files.
* Hard links guarantee content integrity.
* All metadata mutations **must use the core scripts**.

---

## 9. Git as History Engine

* Track **metadata evolution**, not content.
* Commit after every semantic operation.
* Never rewrite history automatically.

---

## 10. Extension Patterns

* Scripts should **read UUIDs** from arguments or stdin.
* Scripts should **emit UUIDs**.
* Touch **at most one metadata file** per mutation.
* Maintain **idempotence** where possible.

Recommended additions:

* `ztl-open <uuid>` – open a file
* `ztl-search <query>` – keyword search
* `ztl-fzf` – interactive selection
* `ztl-backlinks <uuid>` – list inbound links
* `ztl-graph-export dot` – export graph for visualization
* `ztl-orphans` – list files with no links

---

## 11. Anti-Patterns

* Storing paths anywhere but `index.txt`
* Do not mutate metadata outside core scripts.
* Avoid encoding meaning in filenames.
* Avoid monolithic “do everything” scripts.
* Assuming tags imply hierarchy

---

## 12. Mental Model

ZTL is **not a notes app**. It is:

> A **file identity layer** that turns your filesystem into a programmable knowledge graph.

Everything revolves around **UUIDs**; titles, paths, tags, and links are views.

---

## 13. Rule of Thumb

If a new feature cannot be expressed as:

```sh
tag/uuid_stream → transform → tag/uuid_stream
```

it probably doesn’t belong in ZTL.

