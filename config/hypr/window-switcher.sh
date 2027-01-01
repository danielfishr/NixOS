log="$XDG_RUNTIME_DIR/hypr-window-switcher.log"

entries="$(
  hyprctl clients -j \
    | jq -r '
        def clean: tostring | gsub("[\t\r\n]+"; " ");

        [.[] | select(.mapped and .address != null)]
        | sort_by(.workspace.id, .class, .title)
        | .[]
        | [
            .address,
            (.workspace.id | tostring),
            "ws \(.workspace.name | clean) | \(.class | clean) | \((.title // "") | clean)"
          ]
        | @tsv
      '
)"

selection="$(
  printf '%s\n' "$entries" \
    | cut -f3- \
    | fuzzel --dmenu --only-match --no-sort --prompt "Jump to app: "
)" || exit 0

match="$(
  awk -F '\t' -v selection="$selection" '$3 == selection { print; exit }' <<<"$entries"
)"

{
  printf 'selection=%q\n' "$selection"
  printf 'match=%q\n' "$match"
} >"$log"

if [[ -z "$match" ]]; then
  printf 'match=failed\n' >>"$log"
  exit 0
fi

IFS=$'\t' read -r address workspace _ <<<"$match"

if ! hyprctl dispatch "hl.dsp.focus({ workspace = \"$workspace\" })" >>"$log" 2>&1; then
  printf 'workspace_dispatch=failed workspace=%q\n' "$workspace" >>"$log"
  exit 1
fi

sleep 0.05

if ! hyprctl dispatch "hl.dsp.focus({ window = \"address:$address\" })" >>"$log" 2>&1; then
  printf 'focus_dispatch=failed address=%q\n' "$address" >>"$log"
  exit 1
fi
