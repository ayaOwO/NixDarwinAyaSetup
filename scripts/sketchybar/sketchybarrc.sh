sketchybar --bar position=bottom height=28 y_offset=4 display=all topmost=window drawing=on \
  margin=6 corner_radius=10 padding_left=8 padding_right=8 font_smoothing=on
sketchybar --default icon.drawing=off label.font="Helvetica Neue:Medium:13.0" \
  label.padding_left=8 label.padding_right=8

for workspace in "$@"; do
  printf -v click_script '%s workspace %q' "$AEROSPACE" "$workspace"
  sketchybar --add item "workspace.$workspace" left \
    --set "workspace.$workspace" "label=$workspace" "click_script=$click_script" \
    --add item "workspace-end.$workspace" left \
    --set "workspace-end.$workspace" width=4 label.drawing=off "click_script=$click_script" \
    --add bracket "workspace-border.$workspace" "workspace.$workspace" "workspace-end.$workspace" \
    --set "workspace-border.$workspace" background.height=22 background.corner_radius=8 \
    background.border_width=2 background.color=0x00000000 background.drawing=off
done

sketchybar --add item clock right --set clock update_freq=15 \
  script='sketchybar --set "$NAME" "label=$(/bin/date "+%a %d %b  %H:%M")"'

sketchybar --add event aerospace_workspace_change \
  --add event appearance_change AppleInterfaceThemeChangedNotification \
  --add item bar_refresh left --set bar_refresh drawing=off updates=on "script=$REFRESH_BAR" \
  --subscribe bar_refresh aerospace_workspace_change appearance_change system_woke
# AeroSpace can move windows without changing a native macOS Space.
sketchybar --add item workspace_apps left \
  --set workspace_apps drawing=off updates=on update_freq=5 "script=$REFRESH_APPS" \
  --subscribe workspace_apps aerospace_workspace_change space_windows_change system_woke
sketchybar --add item now_playing right --set now_playing drawing=off updates=on \
  label.max_chars=32 update_freq=5 "script=$NOW_PLAYING" \
  --subscribe now_playing system_woke
sketchybar --add item calendar_event right --set calendar_event drawing=off updates=on \
  label.max_chars=32 update_freq=60 "script=$CALENDAR_LABEL" click_script='/usr/bin/open -a Calendar' \
  --subscribe calendar_event system_woke

sketchybar --update
