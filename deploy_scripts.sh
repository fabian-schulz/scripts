#!/bin/bash

target_dir="/usr/local/bin"

cp_sh_script() {
    local script_location="$1"
    local filename="${script_location##*/}" # Remove path
    local executable="${filename%.sh}" # Remove .sh from filename

    cp "$script_location" "$target_dir/$executable"
    chmod +x "$target_dir/$executable"

    echo "Copied '$script_location' to '$target_dir/$executable'."
}

# Request root rights if not already present
if [[ "$EUID" -ne 0 ]]; then
    echo "This script requires sudo privileges. Asking for sudo..."
    exec sudo "$0" "$@"
fi

echo "Running with sudo..."

cp_sh_script "uni/print_lxhalle.sh"
cp_sh_script "printing/pdf_booklet.sh"
cp_sh_script "macos/watch.sh"
cp_sh_script "macos/dsstore_clean.sh"
