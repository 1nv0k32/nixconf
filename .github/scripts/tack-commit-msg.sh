#!/usr/bin/env bash
# Print a commit message describing the pins that changed between two tack lock files.
# Usage: tack-commit-msg.sh OLD_LOCK NEW_LOCK
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: $0 OLD_LOCK NEW_LOCK" >&2
  exit 1
fi

jq -nr --slurpfile old "$1" --slurpfile new "$2" '
  def id: .rev // .narHash // .sha256 // "";
  def short: if test("^[0-9a-f]{40}$") then .[0:8] else .[0:15] end;
  def day: todate[0:10];
  def src:
    if .type == "github" or .type == "gitlab" then "\(.type):\(.owner)/\(.repo)"
    else .url // .path // .type end;
  def compare($a; $b):
    if $b.type == "github" and $a.type == "github" and $a.rev and $b.rev
      and $a.owner == $b.owner and $a.repo == $b.repo
    then "https://github.com/\($b.owner)/\($b.repo)/compare/\($a.rev[0:12])...\($b.rev[0:12])"
    else null end;

  $old[0] as $o
  | $new[0] as $n
  | [ ([$o, $n | keys[]] | unique)[] as $k
      | $o[$k] as $a
      | $n[$k] as $b
      | if $a == null then { k: $k, line: "\($k): added (\($b | src))" }
        elif $b == null then { k: $k, line: "\($k): removed" }
        elif ($a | id) == ($b | id) then empty
        else {
          k: $k,
          line: ("\($k): \($a | id | short) -> \($b | id | short)"
            + (if $a.lastModified and $b.lastModified
               then " (\($a.lastModified | day) -> \($b.lastModified | day))"
               else "" end)),
          url: compare($a; $b)
        }
        end ]
  | if length == 0 then empty else
      ("tack: update " + (map(.k) | join(", "))) as $subject
      | (if ($subject | length) <= 72 then $subject else "tack: update \(length) inputs" end),
        "",
        (.[] | "- \(.line)", (if .url then "  \(.url)" else empty end))
    end
'
