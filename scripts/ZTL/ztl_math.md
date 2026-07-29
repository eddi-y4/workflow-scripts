
# ZTL Mathematical Specification

## 1. Primitives

Let:

* $U$ = set of all UUIDs
* $F$ = set of all files (each file has path and content)
* $T$ = set of all tags
* $L \subseteq U \times U$ = directed link graph
* $title: U \to \text{String}$ = title mapping
* $tags: U \to \mathcal{P}(T)$ = set of tags for a UUID
* $tag\_rev: T \to \mathcal{P}(U)$ = reverse mapping
* $path: U \to \text{Paths}$ = recorded path
* $inode: F \to \mathbb{N}$ = filesystem inode

All mappings are total unless otherwise noted.

---

## 2. Operations (Core Scripts)

### 2.1 `ztl-add`

Add a new file:

$$
\begin{aligned}
u&\ \notin U \\
U&\ \gets U \cup {u} \\
path(u) &\ := \text{abs\_path}(f) \\
title(u)&\ := \text{user\_title or basename}(f) \\
tags(u)&\ := \emptyset \\
F&\ \gets F \cup {f}
\end{aligned}
$$


---

### 2.2 `ztl-rm`

Remove a file:

$$
\begin{aligned}
U &\gets U \setminus {u} \\
F &\gets F \setminus {f \mid path(u) = f} \\
tags &\gets tags \setminus {tags(u)} \\
tag\_rev(t) &\gets tag\_rev(t) \setminus {u} \quad \forall t \in T \\
L &\gets L \setminus {(u,v) \vee (v,u) \mid v \in U}
\end{aligned}
$$

---

### 2.3 `ztl-name`

Change title:

$$
title(u) := new\_title
$$

---

### 2.4 `ztl-tag` (add tag)

$$
\begin{aligned}
tags(u) &\gets tags(u) \cup {t} \\
tag\_rev(t) &\gets tag\_rev(t) \cup {u} \\
T &\gets T \cup {t}
\end{aligned}
$$

---

### 2.5 `ztl-untag` (remove tag from UUID)

$$
\begin{aligned}
tags(u) &\gets tags(u) \setminus {t} \\
tag\_rev(t) &\gets tag\_rev(t) \setminus {u}
\end{aligned}
$$

---

### 2.6 `ztl-rm-tag` (delete tag globally)

$$
\begin{aligned}
\forall u \in U: tags(u) &\gets tags(u) \setminus {t} \\
T &\gets T \setminus {t} \\
tag\_rev(t) &\gets \emptyset
\end{aligned}
$$

---

### 2.7 `ztl-rename-tag`

$$
\begin{aligned}
\forall u \in U: &\text{if } t \in tags(u), \text{replace } t \text{ with } t' \\
T &\gets (T \setminus {t}) \cup {t'} \\
tag\_rev(t') &\gets tag\_rev(t) \\
tag\_rev(t) &\gets \emptyset
\end{aligned}
$$

---

### 2.8 `ztl-link` (create link)

$$
L \gets L \cup {(u,v)}
$$

---

### 2.9 `ztl-unlink` (remove link)

$$
L \gets L \setminus {(u,v) \mid v \in \text{targets}}
$$

---

### 2.10 `ztl-clean` (repair)

For each $u \in U$:

1. If $\text{path}(u)$ is deleted:

   * optionally remove $u$ (call `ztl-rm`)
2. If file moved, update $path(u)$ while keeping inode equality
3. Remove empty tags and broken links

Formally:

$$
\forall u \in U:
\begin{cases}
\text{if } \space \neg \exists f \in F: inode(f) = inode(u) \Rightarrow \text{remove } u \\
\text{if } \space f \text{ moved } \Rightarrow path(u) := f
\end{cases}
$$

---

### 2.11 `ztl-add-tag`

$$
T \gets T \cup {t}
$$

(no UUID assignments yet)

---

### 2.12 Summary: Type Signatures

| Script           | Type Signature                 |
| ---------------- | ------------------------------ |
| `ztl-add`        | $F \to U$                      |
| `ztl-rm`         | $U \to \varnothing$            |
| `ztl-name`       | $U \times \text{String} \to U$ |
| `ztl-tag`        | $U \times T \to U$             |
| `ztl-untag`      | $U \times T \to U$             |
| `ztl-rm-tag`     | $T \to \varnothing$            |
| `ztl-rename-tag` | $T \times T \to T$             |
| `ztl-link`       | $U \times U \to L$             |
| `ztl-unlink`     | $U \times U \to L$             |
| `ztl-clean`      | $U, F, T, L \to U, F, T, L$    |
| `ztl-add-tag`    | $\text{new tag} \to T$         |

---

### Notes

* All operations are **atomic with respect to invariants**.
* `tags` and `tag_rev` are duals (forward/reverse index).
* `links` are adjacency edges: $L \subseteq U \times U$
* `title` is a simple map; `path` is tracked for inode verification.

---
