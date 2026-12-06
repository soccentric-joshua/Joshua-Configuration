#!/usr/bin/env bash
# Joshua-Configuration — per-repo validation gate.  See .claude/lib/validate-lib.sh.
#
#   quick   seconds. Manifest/schema parse + cppcheck & clang-format.
#   full    minutes. `make check` = build && test && lint.
#
# WebConfig: the on-device config daemon + UI. meta-joshua packages it into
# Joshua-OS, so a broken board manifest breaks the image build in a repo that has
# no idea why.
set -uo pipefail
# shellcheck source=lib/validate-lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib/validate-lib.sh"

TIER="$(tier_or_die "${1:-quick}")"

# --- quick -----------------------------------------------------------------

check "board manifests are valid JSON" "python3" \
  'for f in board-manifests/*.json; do
     python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$f" \
       || { echo "invalid JSON: $f"; exit 1; }
   done'

check "joshua board manifest declares its hardware blocks" "python3" \
  'python3 - <<PY
import json, sys
m = json.load(open("board-manifests/joshua.json"))
blob = json.dumps(m).lower()
missing = [k for k in ("stm32", "can") if k not in blob]
if missing:
    print("joshua.json no longer mentions:", ", ".join(missing))
    sys.exit(1)
PY'

check "JSON schemas parse" "python3" \
  'for f in schemas/*.json; do
     python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$f" \
       || { echo "invalid JSON: $f"; exit 1; }
   done'

# The polkit rule now lives in meta-joshua, but the services it lets webconfigd
# manage must stay equal to service_allowlist here. Checked against a sibling
# meta-joshua checkout when one exists.
POLKIT_RULE="../meta-joshua/recipes-apps/webconfig/files/50-webconfigd.polkit.rules"
if [ -f "$(_repo_root)/$POLKIT_RULE" ]; then
  check "meta-joshua polkit rule matches service_allowlist" "python3" \
    "python3 - '$POLKIT_RULE' <<'PY'
import json, re, sys
rule = open(sys.argv[1]).read()
m = re.search(r'var allowed = \[(.*?)\]', rule, re.S)
if not m:
    print('no \"var allowed = [\" list in', sys.argv[1]); sys.exit(1)
polkit = set(re.findall(r'\"([^\"]+)\"', m.group(1)))
manifest = set(json.load(open('board-manifests/joshua.json'))['service_allowlist'])
if polkit != manifest:
    print('only in polkit rule:', sorted(polkit - manifest))
    print('only in joshua.json:  ', sorted(manifest - polkit))
    sys.exit(1)
PY"
else
  block "meta-joshua polkit rule matches service_allowlist" \
    "no sibling meta-joshua checkout at $POLKIT_RULE"
fi

check "cppcheck + clang-format" "docker" 'make lint'

[ "$TIER" = "quick" ] && { report "$TIER"; exit $?; }

# --- full ------------------------------------------------------------------

# `make check` is the repo's own documented full gate: build && test && lint.
check "full gate (build && test && lint)" "docker" 'make check'

report "$TIER"
