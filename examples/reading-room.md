# Reading Room — synthetic example

A synthetic saved-article app whose reading list displays articles in their existing order.

The change makes unread articles visibly distinct without changing their order or adding a way to mark them as read. Each article has a `title` and an existing boolean `read` property.

## Baseline

### `library.js`

```javascript
export function readingList(articles) {
  return articles.map(article => ({
    title: article.title
  }));
}
```

### `ui.js`

```javascript
import { readingList } from "./library.js";

export function labels(articles) {
  return readingList(articles).map(article => article.title);
}
```

Create these two files in an empty Git repository, commit them on `main`, then create `selected-change` and apply the patch below.

## Selected change

```diff
diff --git a/library.js b/library.js
index 9c448cd..ef5efb4 100644
--- a/library.js
+++ b/library.js
@@ -1,5 +1,6 @@
 export function readingList(articles) {
   return articles.map(article => ({
-    title: article.title
+    title: article.title,
+    read: article.read
   }));
 }
diff --git a/ui.js b/ui.js
index 419022c..de27eef 100644
--- a/ui.js
+++ b/ui.js
@@ -1,5 +1,9 @@
 import { readingList } from "./library.js";

export function labels(articles) {
-  return readingList(articles).map(article => article.title);
+  return readingList(articles).map(article =>
+    article.read === false
+      ? `Unread: ${article.title}`
+      : article.title
+  );
 }
```

Apply it with `git apply`, then commit the result on `selected-change`.

## Example input

```javascript
[
  { title: "The Lighthouse", read: true },
  { title: "Winter Notes", read: false },
  { title: "Small Things", read: true }
]
```

Expected labels before (`main`):

```text
The Lighthouse
Winter Notes
Small Things
```

Expected labels after (`selected-change`):

```text
The Lighthouse
Unread: Winter Notes
Small Things
```

## Prompt

From the example repository:

```text
Use $chipped-mug to explain main...selected-change.
```

## Recorded explanation

One unedited response recorded using the skill from commit `e85176f6b977010bde9f6b5946e38f18da902a2d` in a fresh Codex CLI session. The skill files were installed outside the compared commits.

| Run detail | Value |
| --- | --- |
| Date (UTC) | 2026-12-20 |
| Agent | Codex CLI 0.172.0 |
| Model | `gpt-6.2-sol`, reasoning effort `medium` |
| Skill commit | `e85176f6b977010bde9f6b5946e38f18da902a2d` |
| Before (`main`) | `8238920b7049cee893c7012a4bb5ff1f4bc0e408` |
| After (`selected-change`) | `e1712d5458145176e07912d1a8c73b1bd69f6ad1` |
| Comparison | `main...selected-change` |

> Reading-list labels now prefix the title with “Unread: ” when an article is explicitly marked unread.
>
> Previously, every label was just the article title. The reading list now carries each article’s read status through to the label. Articles marked as read and articles with no read status still use the title alone.
