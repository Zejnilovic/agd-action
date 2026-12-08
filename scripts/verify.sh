#!/usr/bin/env bash
# Runs agd verify, against $BASE when it is set, turns each problem into an annotation on its file and
# line, lists them in the job summary and sets the tampered output. Fails on an error unless $FAIL is false.
set -euo pipefail

for name in STRICT FAIL; do
  value=${!name:-}
  case "$value" in
    true | false) ;;
    *) echo "::error::$(printf '%s' "$name" | tr 'A-Z' 'a-z') must be true or false, not '$value'."; exit 1 ;;
  esac
done

args=(verify)
if [ -n "${BASE:-}" ]; then
  # actions/checkout fetches one commit unless told otherwise, so fetch the base when it isn't here.
  git rev-parse -q --verify "$BASE^{commit}" > /dev/null 2>&1 \
    || git fetch -q --no-tags --depth=1 origin "$BASE" \
    || echo "::warning::Can't fetch $BASE, the base to compare with: check out with fetch-depth: 0."
  args+=(--base "$BASE")
  # --strict turns the comparison's warnings into errors, so agd takes it only with --base.
  [ "$STRICT" = false ] || args+=(--strict)
fi

out=$RUNNER_TEMP/verify.txt
code=0
agd "${args[@]}" > "$out" || code=$?
# 0: no error, 1: an error, anything else: agd couldn't check.
[ "$code" -le 1 ] || { cat "$out"; exit "$code"; }

# Workflow commands: % and line breaks are escaped in the message, and : and , too in a property.
data() { local s=${1//%/%25}; s=${s//$'\r'/%0D}; printf '%s' "${s//$'\n'/%0A}"; }
property() { local s; s=$(data "$1"); s=${s//:/%3A}; printf '%s' "${s//,/%2C}"; }

tampered=false
{ echo "## agd verify"; echo; } >> "$GITHUB_STEP_SUMMARY"
# Problem lines are "<error|warning> <kind> <path>[:<line>] <message>"; other lines are for people.
while read -r level kind where message; do
  case "$level" in
    error | warning) ;;
    *) printf '%s %s %s %s\n' "$level" "$kind" "$where" "$message" | sed 's/ *$//' >> "$GITHUB_STEP_SUMMARY"; continue ;;
  esac
  tampered=true
  file=$where line=""
  case "${where##*:}" in
    "$where" | "" | *[!0-9]*) ;;
    *) file=${where%:*} line=${where##*:} ;;
  esac
  echo "::$level file=$(property "$file")${line:+,line=$line},title=agd verify ($kind)::$(data "$message")"
  echo "- **$level** \`$where\` ($kind): $message" >> "$GITHUB_STEP_SUMMARY"
done < "$out"
echo "tampered=$tampered" >> "$GITHUB_OUTPUT"
[ "$code" = 0 ] || [ "$FAIL" = false ] || exit 1
