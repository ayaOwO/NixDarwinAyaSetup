output=$(/usr/bin/mktemp -t sketchybar-calendar) || exit 1
trap '/bin/rm -f "$output"' EXIT
/usr/bin/open -gjnW --stdout "$output" -a "$CALENDAR_APP" --args --label
label=$(<"$output")
if [ -n "$label" ]; then
  "$SKETCHYBAR" --set "$NAME" drawing=on "label=$label"
else
  "$SKETCHYBAR" --set "$NAME" drawing=off label=
fi
