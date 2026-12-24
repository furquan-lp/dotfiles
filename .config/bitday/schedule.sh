# BitDay wallpaper schedule, sourced by bitday-timed-xml (the GNOME XML that
# Cinnamon plays) and bitday-wallpaper (which draws it in i3 and IceWM).
#
# Time (HH:MM) by which each image has faded in, in order through the day,
# set for Bangalore's daylight: sunrise about 05:55 (June) to 06:45 (January),
# sunset 17:55 (late November) to 18:50 (July), with short tropical
# twilights. BitDay-for-Windows' timings (github.com/ghisvail/
# gnome-backgrounds-bitday) suit a European summer instead: sunset at 20:00.
# Names are the image files in the image directory, without .png.
# shellcheck disable=SC2034  # used by the scripts that source this
SCHEDULE=(
  "05:45 01-Early-Morning"    # pre-dawn glow
  "06:15 02-Mid-Morning"      # sunrise
  "07:30 03-Late-Morning"
  "10:30 04-Early-Afternoon"  # high sun
  "12:30 05-Mid-Afternoon"
  "15:00 06-Late-Afternoon"
  "16:45 07-Early-Evening"    # low, hazy sun
  "17:45 08-Mid-Evening"      # sun on the horizon
  "18:15 09-Late-Evening"     # afterglow
  "19:00 10-Early-Night"      # moon rising
  "22:00 11-Mid-Night"
  "02:30 12-Late-Night"       # moon setting
)

# Seconds each image takes to fade into the next, ending at its time
FADE=600
