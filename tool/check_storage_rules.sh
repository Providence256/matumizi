#!/bin/bash
# Checks storage.rules in the local Storage emulator (no real project, no
# data touched), with the emulator's unsigned test tokens. Run:
#   firebase emulators:exec --only storage --project demo-matumizi \
#     "bash tool/check_storage_rules.sh"
# Every line must show the code it wants; the script fails otherwise.
B=http://127.0.0.1:9199/v0/b/demo-matumizi.appspot.com/o
tok() { h=$(printf '{"alg":"none","typ":"JWT"}' | base64 | tr -d '=' | tr '/+' '_-'); p=$(printf '{"sub":"%s","user_id":"%s","iss":"https://securetoken.google.com/demo-matumizi","aud":"demo-matumizi","iat":1700000000,"exp":4000000000,"auth_time":1700000000}' $1 $1 | base64 | tr -d '=\n' | tr '/+' '_-'); check "$h.$p."; }
up() { curl -s -o /dev/null -w "%{http_code}" -X POST "$B?name=$2" -H "Authorization: Firebase $(tok $1)" -H "Content-Type: $3" --data-binary @$4; }
get() { curl -s -o /dev/null -w "%{http_code}" "$B/$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1],safe=''))" $2)?alt=media" -H "Authorization: Firebase $(tok $1)"; }
lst() { curl -s -o /dev/null -w "%{http_code}" "$B?prefix=users/$2/attachments/&delimiter=/" -H "Authorization: Firebase $(tok $1)"; }
del() { curl -s -o /dev/null -w "%{http_code}" -X DELETE "$B/$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1],safe=''))" $2)" -H "Authorization: Firebase $(tok $1)"; }
failures=0
# check "<what> (want <code>): <code>"
check() {
  echo "$1"
  want=$(echo "$1" | sed -E 's/.*want ([0-9]+).*/\1/')
  got=$(echo "$1" | sed -E 's/.*: ([0-9]+)$/\1/')
  [ "$want" = "$got" ] || failures=$((failures + 1))
}
small=$(mktemp); printf 'jpegdata' > $small
big=$(mktemp); head -c 5300000 /dev/zero > $big
check "owner uploads image          (want 200): $(up alice users/alice/attachments/a.jpg image/jpeg $small)"
check "owner reads it               (want 200): $(get alice users/alice/attachments/a.jpg)"
check "owner lists folder           (want 200): $(lst alice alice)"
check "other user reads             (want 403): $(get bob users/alice/attachments/a.jpg)"
check "other user lists             (want 403): $(lst bob alice)"
check "other user writes            (want 403): $(up bob users/alice/attachments/b.jpg image/jpeg $small)"
check "other user deletes           (want 403): $(del bob users/alice/attachments/a.jpg)"
check "owner uploads non-image      (want 403): $(up alice users/alice/attachments/c.jpg text/html $small)"
check "owner uploads > 5 MB         (want 403): $(up alice users/alice/attachments/d.jpg image/jpeg $big)"
check "owner writes sub-folder      (want 403): $(up alice users/alice/attachments/x/e.jpg image/jpeg $small)"
check "owner writes elsewhere       (want 403): $(up alice users/alice/other/f.jpg image/jpeg $small)"
check "signed-out read              (want 403): $(curl -s -o /dev/null -w "%{http_code}" "$B/users%2Falice%2Fattachments%2Fa.jpg?alt=media")"
check "owner deletes                (want 204): $(del alice users/alice/attachments/a.jpg)"
rm -f "$small" "$big"
if [ "$failures" -gt 0 ]; then echo "$failures rule check(s) failed" >&2; exit 1; fi
echo "All Storage rule checks passed"
