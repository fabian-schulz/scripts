#!/bin/bash

usage() {
    echo "Usage: $0 [-h] [directory]"
}

while getopts "h" opt; do
    case $opt in
        h)
            usage
            exit 0
            ;;
        \?)
            usage
            exit 1
            ;;
    esac
done

shift $((OPTIND - 1))

target_dir="${1:-.}"

if [[ ! -d "$target_dir" ]]; then
    echo "Error: Directory '$target_dir' does not exist."
    exit 1
fi


echo "Recursively deleting .DS_Store files in '$target_dir'..."
find "$target_dir" -name ".DS_Store" -type f -delete
