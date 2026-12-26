#!/usr/bin/env bash
# Makes this example's signatures: the first signer, the other signers, the
# configuration, then the records. Run it from a clean checkout, with
# provenance on the PATH (or PROV=). It writes .signatures/ and commits
# nothing. Run it again after changing the schema, a rule, a template or a
# signed record: it signs what is no longer signed.
set -euo pipefail
cd "$(dirname "$0")/../.."
PROV=${PROV:-provenance}
# provenance refuses a key inside a git repository, as a real one never
# belongs there; these protect nothing (README.md).
KEYS=$(mktemp -d)
trap 'rm -rf "$KEYS"' EXIT
cp tools/signing/*.json "$KEYS"

# signed <id> <name> <role> tells whether <id> has that signature now.
signed() {
  "$PROV" sign verify "$1" --json | python3 -c '
import json, sys
id, name, role = sys.argv[1:]
sys.exit(not any(e["counts"] and e.get("name") == name and e.get("role") == role and i["status"] == "counts" and i.get("id") == id
                 for e in json.load(sys.stdin)["entries"] for i in e["items"]))' "$1" "$2" "$3"
}

# as <key> <name> <role> <id>... signs those of the ids not signed so yet.
as() {
  local key=$1 name=$2 role=$3 todo=()
  shift 3
  for id; do signed "$id" "$name" "$role" || todo+=("$id"); done
  [ ${#todo[@]} -eq 0 ] || echo 'neuropulse example' | "$PROV" sign "${todo[@]}" --meaning approved --role "$role" --key "$KEYS/$key.json"
}

as alvarez 'J. Alvarez' quality PER-0001
as alvarez 'J. Alvarez' quality PER-0002 PER-0003 PER-0004
report=$("$PROV" validate --output json 2>/dev/null) || true # it fails until all is signed
if grep -q '"signature/configuration-unapproved"' <<<"$report"; then
  echo 'neuropulse example' | "$PROV" sign --configuration --key "$KEYS/alvarez.json"
fi
as natarajan 'Priya Natarajan' verification VER-0001 VER-0002
as alvarez 'J. Alvarez' quality VER-0001 VER-0002 REQ-0001
"$PROV" sign verify
