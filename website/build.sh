#!/usr/bin/env bash
# Builds the public website into website/_site: the Jekyll pages (landing
# page, privacy policy, terms) plus the hand-written pages of ../hosting/
# (sign-in email links, account deletion), served together by Firebase Hosting.
#
#   bash website/build.sh          build (run by `firebase deploy --only hosting`)
#   bash website/build.sh serve    build, then preview on http://localhost:4000
set -euo pipefail

cd "$(dirname "$0")"
export PATH="/opt/homebrew/opt/ruby/bin:$PATH"

bundle config set --local path vendor/bundle >/dev/null
bundle check >/dev/null || bundle install --quiet
JEKYLL_ENV=production bundle exec jekyll build --quiet

# Copy ../hosting/ in, but never let it silently replace a page built by
# Jekyll (or the other way round).
cd ../hosting
conflicts=0
while IFS= read -r -d '' file; do
  target="../website/_site/${file#./}"
  if [[ -e "$target" ]] && ! cmp -s "$file" "$target"; then
    echo "Conflict: hosting/${file#./} and a Jekyll page have the same path." >&2
    conflicts=1
  fi
done < <(find . -type f -print0)
[[ $conflicts == 0 ]] || exit 1
cp -R . ../website/_site/
cd ../website

echo "Site built in website/_site."

if [[ "${1:-}" == "serve" ]]; then
  # Served like Firebase Hosting serves it, security headers included.
  cd ..
  exec firebase serve --only hosting --port 4000
fi
