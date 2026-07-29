# Eddi's Workflow Scripts

> **Note:** Everything is subject to change.

## File Structure

All data lives in a hidden `.ews` directory, which is a Git repo for version tracking.

Content lives in a `.ews/content/` directory

### Naming
* Symbolic links: created in the `links/` directory using the UUID only.

### Indexing

* `index/index.txt` contains a searchable table of files:

  ```
  "Title" , path/to/file , uuid
  ```

### Links

* `links/` directory: symbolic links by UUID.
* `links.txt`: forward link mapping between files:

  ```txt
  id1 : id2, id3
  id2 : id3, id1
  ...
  ```

### Tags

* `tags/` directory: each tag has a `tag.txt` file.
* First line: tag color.
* Remaining lines: list of UUIDs belonging to that tag.

### Templates

* `templates/` directory: contains reusable templates.

---

## Actions

* **Tags**

  * Create new tags (random color assigned unless specified).

* **Files & Directories**

  * Create new files and directories (`date-uuid` default naming).
  * Select from tag and template menus.
  * Renaming only changes the *title* entry in `index.txt`.

* **Links**
  * Link files and directories via a fuzzy menu (prioritizes items with the same tags).

* **Editing**

  * Opens a new editor window for the file or directory.

* **Cleanup**

  * Run weekly.
  * Removes dead links.
  * Fixes conflicting titles (by appending `(1)`).
  * Deletes finished tasks.
* **EWS Shell**

  * Prepends all commands with `ews`.
  * Keeps menu always visible.
  * Shows current mode.

---


