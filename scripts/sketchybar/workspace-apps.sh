windows=$("$AEROSPACE" list-windows --all --format '%{workspace}%{tab}%{app-bundle-id}' 2>/dev/null) || exit 0
windows=$(printf '%s\n' "$windows" | /usr/bin/sort -u)
current=$("$SKETCHYBAR" --query bar | "$JQ" -r '.items[] | select(startswith("workspace-app."))' | /usr/bin/sort)
items=()
args=()
if [ -n "$current" ]; then
  args+=(--remove '/^workspace-app\./')
fi

for workspace in "$@"; do
  anchor="workspace.$workspace"
  printf -v click_script '%s workspace %q' "$AEROSPACE" "$workspace"
  while IFS=$'\t' read -r window_workspace bundle_id; do
    if [ "$window_workspace" != "$workspace" ] || [ -z "$bundle_id" ]; then
      continue
    fi
    item="workspace-app.$workspace.$bundle_id"
    items+=("$item")
    args+=(--add item "$item" left --move "$item" after "$anchor"
           --set "$item" width=24 label.drawing=off "click_script=$click_script"
           "background.image=app.$bundle_id" background.image.scale=0.55
           background.image.corner_radius=4 background.drawing=on)
    anchor="$item"
  done <<< "$windows"
done

# Preserve existing items when the app list has not changed.
desired=$(printf '%s\n' "${items[@]}" | /usr/bin/sort)
if [ "$desired" != "$current" ]; then
  "$SKETCHYBAR" "${args[@]}"
fi
