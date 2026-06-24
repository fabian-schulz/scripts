#!/bin/bash

# Simple implementation of a watch command as not available on macos
#
# Author: Fabian Schulz

interval=2

usage() {
    echo "Usage: ${0##*/} [-n interval] <command>" >&2
}

while getopts ":n:" opt; do
    case ${opt} in
        n )
            interval=$OPTARG
            ;;
        \? )
            echo "Error: Invalid option: -$OPTARG" >&2
            usage
            exit 1
            ;;
        : )
            echo "Error: Invalid option: -$OPTARG requires an argument." >&2
            usage
            exit 1
            ;;
    esac
done

shift $((OPTIND -1))


if [[ $# -eq 0 ]]; then
    usage
    exit 1
fi

command_to_run="$*"

tput smcup >/dev/tty 2>/dev/null || true

exit_zero() {
    tput rmcup >/dev/tty 2>/dev/null || true
    exit 0
}

trap exit_zero SIGINT SIGTERM
trap 'tput rmcup >/dev/tty 2>/dev/null || true' EXIT

while true; do
    clear

    current_date=$(date)
    echo "Every ${interval}s: ${command_to_run}    ---    ${current_date}"
    echo ""

    bash -c "$command_to_run"
    sleep "$interval"
done
