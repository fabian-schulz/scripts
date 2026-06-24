#!/bin/bash

# Script to print PDFs from terminal on lxhalle
#
# Author: Fabian Schulz

lxhalle_user="${LXHALLE_USER:-default_user}"
lxhalle_host="${LXHALLE_HOST:-localhost}"

sides="two-sided-long-edge"
color="BlackWhite"
OPTIND=1

usage() {
    cat << EOF
Usage: $(basename "$0") [-s {short|long|off}] [-c] [files...]

Options:
  -s         sides: short, long (default), off
  -c         enable color printing (default is black & white)
EOF
}

while getopts ":s:ch" opt; do
    case $opt in
        s)
            case "$OPTARG" in
                short) sides="two-sided-short-edge" ;;
                off) sides="one-sided" ;;
                long|*) sides="two-sided-long-edge" ;;
            esac ;;
        c) color="Color" ;;
        h) usage; exit 0 ;;
        \?) usage; exit 1 ;;
    esac
done

shift $((OPTIND-1))

if [[ $# -eq 0 ]]; then
    echo "Error: Please specify at least one file to print."
    usage
    exit 1
fi

for file in "$@"; do
    if [[ -f "$file" ]]; then
        echo "Sending $file to printer..."
        ssh "$lxhalle_user"@"$lxhalle_host" lpr -o sides="$sides" -o JCLColorCorrection="$color" -T  "$file"< "$file"
    else
        echo "Warning: File '$file' not found, skipping."
    fi
done

exit 0
