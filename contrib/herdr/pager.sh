#!/bin/sh
# Runs one of pager-bridge's read-only or setup commands in a herdr popup, for
# herdr-plugin.toml at the repository's root. It never approves, denies or
# sends keys to an agent: those stay on the pager's buttons.
#
#   sh contrib/herdr/pager.sh status|doctor|setup

# wait_key keeps the popup open until a key, as herdr closes it when this exits.
wait_key() {
	printf '\nPress Enter to close.'
	read -r _ || true
}

case "${1-}" in
status | doctor | setup) ;;
*)
	echo "usage: sh contrib/herdr/pager.sh status|doctor|setup" >&2
	exit 2
	;;
esac

# herdr may start this without Homebrew's folder on PATH.
bridge=$(command -v pager-bridge 2>/dev/null) || bridge=
if [ -z "$bridge" ] && [ -x /opt/homebrew/bin/pager-bridge ]; then
	bridge=/opt/homebrew/bin/pager-bridge
fi
if [ -z "$bridge" ]; then
	echo "pager-bridge isn't installed. Install it, then set up the pager:"
	echo
	echo "  brew install maverickhq/tap/herdr-pager"
	echo "  pager-bridge setup"
	wait_key
	exit 1
fi

case "$1" in
setup)
	echo "The setup page runs until you press Ctrl-C."
	echo
	exec "$bridge" setup
	;;
*)
	"$bridge" "$1"
	code=$?
	wait_key
	exit "$code"
	;;
esac
