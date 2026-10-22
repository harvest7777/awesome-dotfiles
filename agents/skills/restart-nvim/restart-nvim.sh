#!/bin/bash
# Restart every running nvim in place (nvim 0.12+ :restart) so it picks up
# config changes. Skips any nvim with unsaved listed buffers.
#
#   restart-nvim.sh            restart all clean nvims
#   restart-nvim.sh --dry-run  only list them and what would happen
#   restart-nvim.sh --include-unsaved  also restart nvims with unsaved changes
#                              (:restart refuses those, so they get :wa first)

dry_run=0
include_unsaved=0
for arg in "$@"; do
  case $arg in
    --dry-run) dry_run=1 ;;
    --include-unsaved) include_unsaved=1 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

# nvim --server can hang on a stale socket; macOS has no `timeout`
ask() { perl -e 'alarm 3; exec @ARGV' nvim --server "$1" --remote-expr "$2" 2>/dev/null; }
send() { perl -e 'alarm 3; exec @ARGV' nvim --server "$1" --remote-send "$2" 2>/dev/null; }

unsaved_expr='join(map(filter(getbufinfo({"bufmodified":1}), "v:val.listed"), "fnamemodify(v:val.name, \":~\")"), ", ")'

restarted=()
for sock in "${TMPDIR%/}/nvim.$USER"/*/nvim.*.0; do
  [ -S "$sock" ] || continue
  pid=$(basename "$sock" | cut -d. -f2)
  kill -0 "$pid" 2>/dev/null || continue # leftover socket of an exited nvim

  cwd=$(ask "$sock" 'fnamemodify(getcwd(), ":~")')
  unsaved=$(ask "$sock" "$unsaved_expr")

  if [ -n "$unsaved" ] && [ $include_unsaved = 0 ]; then
    echo "skip    $pid  $cwd  (unsaved: $unsaved)"
    continue
  fi
  if [ $dry_run = 1 ]; then
    echo "would   $pid  $cwd${unsaved:+  (would :wa first: $unsaved)}"
    continue
  fi

  # <C-\><C-n> gets to normal mode from any mode first
  keys='<C-\><C-n>'
  [ -n "$unsaved" ] && keys+=':wa<CR>'
  send "$sock" "$keys:restart<CR>"
  echo "restart $pid  $cwd"
  restarted+=("$cwd")
done

[ $dry_run = 1 ] || [ ${#restarted[@]} = 0 ] && exit 0

# Restarted nvims come back as new processes with new sockets
sleep 4
echo
echo "running now:"
for sock in "${TMPDIR%/}/nvim.$USER"/*/nvim.*.0; do
  [ -S "$sock" ] || continue
  pid=$(basename "$sock" | cut -d. -f2)
  kill -0 "$pid" 2>/dev/null || continue
  echo "  $pid  $(ask "$sock" 'fnamemodify(getcwd(), ":~") . "  " . expand("%:t") . "  (" . len(getbufinfo({"buflisted":1})) . " buffers)"')"
done
