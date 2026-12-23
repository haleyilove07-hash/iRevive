# Display a desktop dialog via zenity when available, always logging to stdout.
show_dialog() {
  local kind="$1" message="$2" title="Success"
  [ "$kind" = "error" ] && title="Error"

  echo "[$title] $message"
  command -v zenity >/dev/null 2>&1 && zenity "--$kind" --title="$title" --text="$message" 2>/dev/null || true
}
