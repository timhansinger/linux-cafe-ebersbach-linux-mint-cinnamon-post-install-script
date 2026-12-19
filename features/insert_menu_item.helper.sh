#!/usr/bin/env bash
set -euo pipefail

DCONF_KEY="/org/cinnamon/enabled-applets"
PANEL="panel1"
ZONE="right"
POSITION="-1"
ITEM=""
DRY_RUN=0
MOVE=0
LAST_ACTION=""
SAMPLE=0
SELF_TEST=0
RAW_INPUT=""

SAMPLE_DATA="['panel1:left:0:menu@cinnamon.org:0', 'panel1:left:1:separator@cinnamon.org:1', 'panel1:left:2:grouped-window-list@cinnamon.org:2', 'panel1:right:1:systray@cinnamon.org:3', 'panel1:right:2:xapp-status@cinnamon.org:4', 'panel1:right:3:notifications@cinnamon.org:5', 'panel1:right:4:printers@cinnamon.org:6', 'panel1:right:5:removable-drives@cinnamon.org:7', 'panel1:right:6:keyboard@cinnamon.org:8', 'panel1:right:7:favorites@cinnamon.org:9', 'panel1:right:8:network@cinnamon.org:10', 'panel1:right:9:sound@cinnamon.org:11', 'panel1:right:10:power@cinnamon.org:12', 'panel1:right:11:calendar@cinnamon.org:13', 'panel1:right:12:cornerbar@cinnamon.org:14', 'panel1:right:0:trash@cinnamon.org:15']"

usage() {
  cat <<'EOF'
Usage:
  insert_menu_item.sh --item ITEM_NAME [options]

Required:
  --item NAME              Applet name, e.g. mytrash@cinnamon.org

Options:
  --panel NAME             Panel id (default: panel1)
  --zone NAME              left|center|right (default: right)
  --position N             Absolute (>=0) or relative (<0), default: -1
                           -1 means "last entry"
  --move                   If the item already exists, move it to the given
                           panel/zone/position instead of leaving it as is
  --key PATH               dconf key (default: /org/cinnamon/enabled-applets)
  --input STRING           Use this list string instead of dconf read
  --sample                 Use built-in sample data (implies --dry-run)
  --self-test              Run built-in test suite and exit
  --dry-run                Show result, do not write dconf
  -h, --help               Show help

Examples:
  ./insert_menu_item.sh --item mytrash@cinnamon.org --zone right --position 0 --dry-run --sample
  ./insert_menu_item.sh --item mytrash@cinnamon.org --zone right --position -1
  ./insert_menu_item.sh --item cornerbar@cinnamon.org --zone left --position 0 --move --sample
EOF
}

trim_spaces() {
  local s="$1"
  s="${s#"${s%%[![:space:]]*}"}"
  s="${s%"${s##*[![:space:]]}"}"
  printf '%s' "$s"
}

parse_list_to_entries() {
  local raw="$1"
  local -n entries_ref="$2"

  entries_ref=()

  if [[ "${raw:0:1}" == '"' ]]; then
    raw="${raw:1}"
  fi
  if [[ "${raw: -1}" == '"' ]]; then
    raw="${raw:0:${#raw}-1}"
  fi

  raw="${raw#[}"
  raw="${raw%]}"

  local IFS=','
  local parts=()
  read -r -a parts <<< "$raw"

  local part
  for part in "${parts[@]}"; do
    part="$(trim_spaces "$part")"
    part="${part#\'}"
    part="${part%\'}"
    if [[ -n "$part" ]]; then
      entries_ref+=("$part")
    fi
  done
}

build_entries_to_list() {
  local -n entries_ref="$1"
  local out=""
  local e
  for e in "${entries_ref[@]}"; do
    if [[ -n "$out" ]]; then
      out+=", "
    fi
    out+="'$e'"
  done
  printf '[%s]' "$out"
}

# Prints the entry indices of one panel zone, ordered by position
# (ties keep list order). Reads the e_panels/e_zones/e_poss arrays of the
# caller. An index given as $3 is left out.
zone_order() {
  local panel="$1"
  local zone="$2"
  local exclude="${3:--1}"
  local lines=""
  local i
  for i in "${!e_panels[@]}"; do
    if (( i == exclude )); then
      continue
    fi
    if [[ "${e_panels[$i]}" == "$panel" && "${e_zones[$i]}" == "$zone" ]]; then
      lines+="${e_poss[$i]}:$i"$'\n'
    fi
  done
  if [[ -n "$lines" ]]; then
    printf '%s' "$lines" | sort -t: -k1,1n -k2,2n | cut -d: -f2
  fi
}

# Sets LAST_ACTION to "inserted" or "moved" on success.
# Returns 0 on change, 1 on error, 2 if nothing changed.
insert_menu_item() {
  local raw_list="$1"
  local panel="$2"
  local zone="$3"
  local pos_spec="$4"
  local item_name="$5"
  local -n result_ref="$6"
  local move="${7:-0}"

  LAST_ACTION=""

  local -a entries=()
  parse_list_to_entries "$raw_list" entries
  local original
  original="$(build_entries_to_list entries)"

  local max_nr=-1
  local existing_idx=-1
  local -a e_panels=() e_zones=() e_poss=() e_names=() e_nrs=()

  local i
  for i in "${!entries[@]}"; do
    local e="${entries[$i]}"
    local e_panel e_zone e_pos e_name e_nr
    IFS=':' read -r e_panel e_zone e_pos e_name e_nr <<< "$e"

    if [[ -z "${e_panel:-}" || -z "${e_zone:-}" || -z "${e_pos:-}" || -z "${e_name:-}" || -z "${e_nr:-}" ]]; then
      echo "Error: invalid entry format: $e" >&2
      return 1
    fi
    if ! [[ "$e_pos" =~ ^-?[0-9]+$ ]]; then
      echo "Error: invalid position in entry: $e" >&2
      return 1
    fi

    if [[ "$e_name" == "$item_name" ]]; then
      existing_idx=$i
    fi

    if [[ "$e_nr" =~ ^[0-9]+$ ]] && (( e_nr > max_nr )); then
      max_nr=$e_nr
    fi

    e_panels[$i]="$e_panel"
    e_zones[$i]="$e_zone"
    e_poss[$i]="$e_pos"
    e_names[$i]="$e_name"
    e_nrs[$i]="$e_nr"
  done

  if (( existing_idx >= 0 && move == 0 )); then
    result_ref="$original"
    return 2
  fi

  if ! [[ "$pos_spec" =~ ^-?[0-9]+$ ]]; then
    echo "Error: --position must be an integer" >&2
    return 1
  fi

  local -a order=()
  local k

  # Moving: take the item out of its current zone and close the gap.
  if (( existing_idx >= 0 )); then
    mapfile -t order < <(zone_order "${e_panels[$existing_idx]}" "${e_zones[$existing_idx]}" "$existing_idx")
    for k in "${!order[@]}"; do
      e_poss[${order[$k]}]=$k
    done
  fi

  mapfile -t order < <(zone_order "$panel" "$zone" "$existing_idx")
  local n="${#order[@]}"
  local insert_pos

  if (( pos_spec >= 0 )); then
    insert_pos="$pos_spec"
  else
    insert_pos=$(( n + pos_spec + 1 ))
  fi
  if (( insert_pos < 0 )); then
    insert_pos=0
  fi
  if (( insert_pos > n )); then
    insert_pos="$n"
  fi

  local item_idx
  if (( existing_idx >= 0 )); then
    item_idx=$existing_idx
    LAST_ACTION="moved"
  else
    item_idx=${#e_panels[@]}
    e_names[$item_idx]="$item_name"
    e_nrs[$item_idx]=$((max_nr + 1))
    LAST_ACTION="inserted"
  fi
  e_panels[$item_idx]="$panel"
  e_zones[$item_idx]="$zone"

  order=("${order[@]:0:insert_pos}" "$item_idx" "${order[@]:insert_pos}")
  for k in "${!order[@]}"; do
    e_poss[${order[$k]}]=$k
  done

  local -a updated=()
  for i in "${!e_panels[@]}"; do
    updated+=("${e_panels[$i]}:${e_zones[$i]}:${e_poss[$i]}:${e_names[$i]}:${e_nrs[$i]}")
  done

  result_ref="$(build_entries_to_list updated)"
  if [[ "$result_ref" == "$original" ]]; then
    LAST_ACTION=""
    return 2
  fi
  return 0
}

assert_eq() {
  local got="$1"
  local want="$2"
  local msg="$3"
  if [[ "$got" != "$want" ]]; then
    echo "FAIL: $msg" >&2
    echo "  wanted: $want" >&2
    echo "  got:    $got" >&2
    return 1
  fi
  return 0
}

list_has_entry() {
  local raw_list="$1"
  local needle="$2"
  local -a entries=()
  parse_list_to_entries "$raw_list" entries

  local e
  for e in "${entries[@]}"; do
    if [[ "$e" == "$needle" ]]; then
      return 0
    fi
  done
  return 1
}

assert_has_entry() {
  local raw_list="$1"
  local needle="$2"
  local msg="$3"
  if ! list_has_entry "$raw_list" "$needle"; then
    echo "FAIL: $msg" >&2
    echo "  missing entry: $needle" >&2
    return 1
  fi
  return 0
}

assert_zone_consecutive() {
  local raw_list="$1"
  local panel="$2"
  local zone="$3"
  local expected_count="$4"
  local msg="$5"

  local -a entries=()
  parse_list_to_entries "$raw_list" entries

  local -a positions=()
  local e
  for e in "${entries[@]}"; do
    local e_panel e_zone e_pos e_name e_nr
    IFS=':' read -r e_panel e_zone e_pos e_name e_nr <<< "$e"
    if [[ "$e_panel" == "$panel" && "$e_zone" == "$zone" ]]; then
      positions+=("$e_pos")
    fi
  done

  if (( ${#positions[@]} != expected_count )); then
    echo "FAIL: $msg" >&2
    echo "  expected count: $expected_count" >&2
    echo "  got count:      ${#positions[@]}" >&2
    return 1
  fi

  local -a sorted=()
  if (( ${#positions[@]} > 0 )); then
    mapfile -t sorted < <(printf '%s\n' "${positions[@]}" | sort -n)
  fi

  local i
  for i in "${!sorted[@]}"; do
    if [[ "${sorted[$i]}" != "$i" ]]; then
      echo "FAIL: $msg" >&2
      echo "  expected consecutive position: $i" >&2
      echo "  got position:                 ${sorted[$i]}" >&2
      return 1
    fi
  done

  return 0
}

run_self_tests() {
  local passed=0
  local failed=0

  run_test() {
    local name="$1"
    shift
    if "$@"; then
      passed=$((passed + 1))
      echo "PASS: $name"
    else
      failed=$((failed + 1))
    fi
  }

  test_duplicate_noop() {
    local out=""
    local rc
    set +e
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "0" "trash@cinnamon.org" out
    rc=$?
    set -e

    assert_eq "$rc" "2" "duplicate returns code 2" || return 1
    assert_eq "$out" "$SAMPLE_DATA" "duplicate keeps list unchanged" || return 1
    return 0
  }

  test_absolute_zero_insert() {
    local out=""
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "0" "mytrash@cinnamon.org" out

    assert_has_entry "$out" "panel1:right:0:mytrash@cinnamon.org:16" "insert at absolute position 0" || return 1
    assert_zone_consecutive "$out" "panel1" "right" "14" "right zone remains consecutive after insert" || return 1
    assert_has_entry "$out" "panel1:left:0:menu@cinnamon.org:0" "left zone unchanged entry 0" || return 1
    assert_has_entry "$out" "panel1:left:1:separator@cinnamon.org:1" "left zone unchanged entry 1" || return 1
    assert_has_entry "$out" "panel1:left:2:grouped-window-list@cinnamon.org:2" "left zone unchanged entry 2" || return 1
    return 0
  }

  test_absolute_too_high_clamped() {
    local out=""
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "999" "mytrash@cinnamon.org" out

    assert_has_entry "$out" "panel1:right:13:mytrash@cinnamon.org:16" "absolute overflow clamps to zone max" || return 1
    assert_zone_consecutive "$out" "panel1" "right" "14" "right zone consecutive when clamped" || return 1
    return 0
  }

  test_relative_last_minus_one() {
    local out=""
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "-1" "mytrash@cinnamon.org" out

    assert_has_entry "$out" "panel1:right:13:mytrash@cinnamon.org:16" "-1 inserts as last entry" || return 1
    assert_zone_consecutive "$out" "panel1" "right" "14" "right zone consecutive for -1" || return 1
    return 0
  }

  test_relative_too_negative_clamps_zero() {
    local out=""
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "-999" "mytrash@cinnamon.org" out

    assert_has_entry "$out" "panel1:right:0:mytrash@cinnamon.org:16" "negative overflow clamps to 0" || return 1
    assert_zone_consecutive "$out" "panel1" "right" "14" "right zone consecutive after negative clamp" || return 1
    return 0
  }

  test_item_nr_uses_global_max() {
    local custom="['panel1:left:0:a@x:7', 'panel1:right:0:b@x:42']"
    local out=""
    insert_menu_item "$custom" "panel1" "left" "1" "new@x" out

    assert_has_entry "$out" "panel1:left:1:new@x:43" "item number is global max plus one" || return 1
    return 0
  }

  test_empty_zone_insert() {
    local custom="['panel1:left:0:a@x:0']"
    local out=""
    insert_menu_item "$custom" "panel1" "center" "999" "new@x" out

    assert_has_entry "$out" "panel1:center:0:new@x:1" "empty zone absolute clamp inserts at 0" || return 1
    assert_zone_consecutive "$out" "panel1" "center" "1" "center zone consecutive with one item" || return 1
    return 0
  }

  test_invalid_position_errors() {
    local out=""
    local rc
    set +e
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "abc" "mytrash@cinnamon.org" out
    rc=$?
    set -e

    assert_eq "$rc" "1" "invalid position returns error" || return 1
    return 0
  }

  test_move_to_other_zone() {
    local out=""
    insert_menu_item "$SAMPLE_DATA" "panel1" "left" "0" "cornerbar@cinnamon.org" out 1

    assert_has_entry "$out" "panel1:left:0:cornerbar@cinnamon.org:14" "moved item at left 0 keeps its number" || return 1
    assert_has_entry "$out" "panel1:left:1:menu@cinnamon.org:0" "menu shifted to 1" || return 1
    assert_has_entry "$out" "panel1:left:3:grouped-window-list@cinnamon.org:2" "window list shifted to 3" || return 1
    assert_zone_consecutive "$out" "panel1" "left" "4" "left zone consecutive after move" || return 1
    assert_zone_consecutive "$out" "panel1" "right" "12" "right zone closes gap after move" || return 1
    assert_eq "$LAST_ACTION" "moved" "action is moved" || return 1
    return 0
  }

  test_move_within_zone() {
    local out=""
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "-1" "trash@cinnamon.org" out 1

    assert_has_entry "$out" "panel1:right:12:trash@cinnamon.org:15" "trash moved to last" || return 1
    assert_has_entry "$out" "panel1:right:0:systray@cinnamon.org:3" "systray moved up to 0" || return 1
    assert_has_entry "$out" "panel1:right:11:cornerbar@cinnamon.org:14" "cornerbar moved up to 11" || return 1
    assert_zone_consecutive "$out" "panel1" "right" "13" "right zone consecutive after inner move" || return 1
    return 0
  }

  test_move_already_in_place() {
    local out=""
    local rc
    set +e
    insert_menu_item "$SAMPLE_DATA" "panel1" "right" "0" "trash@cinnamon.org" out 1
    rc=$?
    set -e

    assert_eq "$rc" "2" "move to current position returns code 2" || return 1
    assert_eq "$out" "$SAMPLE_DATA" "move to current position keeps list unchanged" || return 1
    return 0
  }

  test_gapped_zone_renumbered() {
    local custom="['panel1:left:1:menu@cinnamon.org:0', 'panel1:left:2:separator@cinnamon.org:1', 'panel1:left:3:grouped-window-list@cinnamon.org:2', 'panel1:right:0:systray@cinnamon.org:3', 'panel1:right:13:cornerbar@cinnamon.org:14', 'panel1:right:2:trash@cinnamon.org:15']"
    local out=""
    insert_menu_item "$custom" "panel1" "left" "1" "cornerbar@cinnamon.org" out 1

    assert_has_entry "$out" "panel1:left:0:menu@cinnamon.org:0" "gapped zone: menu at 0" || return 1
    assert_has_entry "$out" "panel1:left:1:cornerbar@cinnamon.org:14" "gapped zone: cornerbar at 1" || return 1
    assert_has_entry "$out" "panel1:left:2:separator@cinnamon.org:1" "gapped zone: separator at 2" || return 1
    assert_has_entry "$out" "panel1:left:3:grouped-window-list@cinnamon.org:2" "gapped zone: window list at 3" || return 1
    assert_has_entry "$out" "panel1:right:1:trash@cinnamon.org:15" "gapped source zone renumbered" || return 1
    return 0
  }

  run_test "duplicate no-op" test_duplicate_noop
  run_test "move to other zone" test_move_to_other_zone
  run_test "move within zone" test_move_within_zone
  run_test "move already in place" test_move_already_in_place
  run_test "gapped zone renumbered" test_gapped_zone_renumbered
  run_test "absolute position 0" test_absolute_zero_insert
  run_test "absolute high clamped" test_absolute_too_high_clamped
  run_test "relative -1 is last" test_relative_last_minus_one
  run_test "relative clamp to zero" test_relative_too_negative_clamps_zero
  run_test "global max item number" test_item_nr_uses_global_max
  run_test "empty zone insert" test_empty_zone_insert
  run_test "invalid position errors" test_invalid_position_errors

  echo ""
  echo "Self-test results: $passed passed, $failed failed"

  if (( failed > 0 )); then
    return 1
  fi
  return 0
}

while (($#)); do
  case "$1" in
    --item)
      ITEM="${2:-}"
      shift 2
      ;;
    --panel)
      PANEL="${2:-}"
      shift 2
      ;;
    --zone)
      ZONE="${2:-}"
      shift 2
      ;;
    --position)
      POSITION="${2:-}"
      shift 2
      ;;
    --key)
      DCONF_KEY="${2:-}"
      shift 2
      ;;
    --input)
      RAW_INPUT="${2:-}"
      shift 2
      ;;
    --sample)
      SAMPLE=1
      shift
      ;;
    --self-test)
      SELF_TEST=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --move)
      MOVE=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if (( SELF_TEST == 1 )); then
  run_self_tests
  exit $?
fi

if [[ -z "$ITEM" ]]; then
  echo "Error: --item is required" >&2
  usage
  exit 1
fi

if [[ "$ZONE" != "left" && "$ZONE" != "center" && "$ZONE" != "right" ]]; then
  echo "Error: --zone must be one of left|center|right" >&2
  exit 1
fi

if (( SAMPLE == 1 )); then
  DRY_RUN=1
fi

RAW_CURRENT=""
if [[ -n "$RAW_INPUT" ]]; then
  RAW_CURRENT="$RAW_INPUT"
elif (( SAMPLE == 1 )); then
  RAW_CURRENT="$SAMPLE_DATA"
else
  RAW_CURRENT="$(dconf read "$DCONF_KEY")"
fi

UPDATED=""
if insert_menu_item "$RAW_CURRENT" "$PANEL" "$ZONE" "$POSITION" "$ITEM" UPDATED "$MOVE"; then
  :
else
  rc=$?
  if (( rc == 2 )); then
    if (( MOVE == 1 )); then
      echo "Item already at requested position: $ITEM"
    else
      echo "Item already exists: $ITEM (use --move to reposition)"
    fi
    echo "No changes made."
    exit 0
  fi
  exit "$rc"
fi

if (( DRY_RUN == 1 )); then
  echo "DRY RUN"
  echo "Current: $RAW_CURRENT"
  echo "Updated: $UPDATED"
  exit 0
fi

dconf write "$DCONF_KEY" "$UPDATED"
if [[ "$LAST_ACTION" == "moved" ]]; then
  echo "Moved $ITEM to $PANEL/$ZONE at position $POSITION"
else
  echo "Inserted $ITEM into $PANEL/$ZONE at position $POSITION"
fi
