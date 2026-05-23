#!/bin/sh
help()
{
  echo "usage: ./cleanup.sh help | mac | linux"
}

case "$1" in
    "help")
	help
	exit 0
     ;;
    "mac")
	rm -f `find -L . -name "*.lh"`
	rm -f `find -L . -name "il_*.c"`
	exit 0
    ;;
    "linux")
	rm -f `find -L . -name "*.lh"`
	rm -f `find -L . -name "il_*.c"`
	exit 0
    ;;
    "")
	help
	exit 0
    ;;
esac


