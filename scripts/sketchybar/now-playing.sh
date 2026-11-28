snapshot=$("$MEDIA_CONTROL" get --no-artwork 2>/dev/null)
label=$(printf '%s\n' "$snapshot" | "$JQ" -r '
  select(.playing == true and (.title // "") != "") |
  [.title, (.artist // "")] | map(select(length > 0)) | join(" — ")
')

if [ -n "$label" ]; then
  "$SKETCHYBAR" --set "$NAME" drawing=on "label=$label"
else
  "$SKETCHYBAR" --set "$NAME" drawing=off label=
fi
