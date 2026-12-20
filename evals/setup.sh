#!/bin/sh
set -eu

init_repo() {
  repo="$1"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" checkout -q -b main
  git -C "$repo" config user.name "chipped-mug evaluation"
  git -C "$repo" config user.email "evals@example.invalid"
  git -C "$repo" config commit.gpgsign false
}

commit_repo() {
  git -C "$repo" add -A
  git -C "$repo" commit -q -m "$1"
}

start_change() {
  git -C "$repo" checkout -q -b selected-change
}

root=$(mktemp -d)

repo="$root/01-label-change"
init_repo "$repo"
cat > "$repo/ui.js" <<'EOF'
export function saveButtonLabel() {
  return "Save";
}
EOF
commit_repo "Baseline"
start_change
cat > "$repo/ui.js" <<'EOF'
export function saveButtonLabel() {
  return "Save article";
}
EOF
commit_repo "Apply change"

repo="$root/02-refactor"
init_repo "$repo"
cat > "$repo/pricing.js" <<'EOF'
export function deliveryFee(total) {
  return total >= 100 ? 0 : 10;
}
EOF
commit_repo "Baseline"
start_change
cat > "$repo/pricing.js" <<'EOF'
const FREE_DELIVERY_THRESHOLD = 100;
const STANDARD_DELIVERY_FEE = 10;

export function deliveryFee(total) {
  return total >= FREE_DELIVERY_THRESHOLD
    ? 0
    : STANDARD_DELIVERY_FEE;
}
EOF
commit_repo "Apply change"

repo="$root/03-playback"
init_repo "$repo"
cat > "$repo/playback.js" <<'EOF'
export function resumePlayback(session, settings) {
  return { action: "start-new" };
}
EOF
commit_repo "Baseline"
start_change
cat > "$repo/playback.js" <<'EOF'
export function resumePlayback(session, settings) {
  if (
    settings.reuseEnabled &&
    session &&
    session.active
  ) {
    return { action: "reuse", session };
  }

  return { action: "start-new" };
}
EOF
commit_repo "Apply change"

repo="$root/04-article-order"
init_repo "$repo"
cat > "$repo/storage.js" <<'EOF'
export function savedArticles(member) {
  return [...member.savedArticles];
}
EOF
cat > "$repo/library.js" <<'EOF'
import { savedArticles } from "./storage.js";

export function library(member) {
  return savedArticles(member);
}
EOF
cat > "$repo/ui.js" <<'EOF'
import { library } from "./library.js";

export function articleTitles(member) {
  return library(member).map(article => article.title);
}
EOF
commit_repo "Baseline"
start_change
cat > "$repo/library.js" <<'EOF'
import { savedArticles } from "./storage.js";

export function library(member) {
  const articles = savedArticles(member);

  return [
    ...articles.filter(article => article.favorite),
    ...articles.filter(article => !article.favorite)
  ];
}
EOF
cat > "$repo/ui.js" <<'EOF'
import { library } from "./library.js";

export function articleTitles(member) {
  return library(member).map(article =>
    article.favorite ? `★ ${article.title}` : article.title
  );
}
EOF
commit_repo "Apply change"

repo="$root/05-data-source"
init_repo "$repo"
cat > "$repo/articles.js" <<'EOF'
export async function loadArticles(client) {
  return client.fetchArticles();
}
EOF
commit_repo "Baseline"
start_change
cat > "$repo/articles.js" <<'EOF'
export async function loadArticles(client) {
  return client.fetchCachedArticles();
}
EOF
commit_repo "Apply change"

printf 'Evaluation repositories in %s:\n' "$root"
for name in 01-label-change 02-refactor 03-playback 04-article-order 05-data-source; do
  printf '%s\n' "$root/$name"
done
