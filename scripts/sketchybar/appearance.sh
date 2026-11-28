if [ "$(/usr/bin/defaults read -g AppleInterfaceStyle 2>/dev/null)" = Dark ]; then
  base=0xff1e1e2e
  text=0xffcdd6f4
  green=0xffa6e3a1
else
  base=0xffeff1f5
  text=0xff4c4f69
  green=0xff40a02b
fi

focused=$("$AEROSPACE" list-workspaces --focused 2>/dev/null)
args=(--bar "color=$base" --set clock "label.color=$text"
      --set now_playing "label.color=$text" --set calendar_event "label.color=$text")
for workspace in "$@"; do
  drawing=off
  if [ "$workspace" = "$focused" ]; then
    drawing=on
  fi
  args+=(--set "workspace.$workspace" "label.color=$text"
         --set "workspace-border.$workspace" "background.border_color=$green"
         "background.drawing=$drawing")
done
"$SKETCHYBAR" "${args[@]}"
