#!/usr/bin/env bash
#
# pdf_booklet.sh - Automatically create a printable booklet from a PDF file
#
# Author: Fabian Schulz

set -euo pipefail

paper="a4paper"
output_file=""
signature=""
other_edge=false
quiet=false
force=false

usage() {
    cat << EOF
Usage: $(basename "$0") [options] <input.pdf> [input2.pdf ...]

Automatically create a printable 2-up booklet from one or more PDF files.

Options:
  -o <file>       Specify output filename (only when a single input PDF is provided;
                  defaults to <basename>-booklet.pdf)
  -p <paper>      Output paper size (default: a4). Examples: a4, a3, letter, legal, a5
  -s <size>       Signature size (must be multiple of 4, e.g. 16 or 32 for thick booklets;
                  default is entire document as one signature)
  -l              Rotate alternate pages 180° for printers that flip on long-edge duplex
  -q              Quiet mode (suppress pdfjam status messages)
  -f              Force overwrite existing output file
  -h              Show this help message

Examples:
  $(basename "$0") document.pdf
  $(basename "$0") -p letter -o print_me.pdf document.pdf
  $(basename "$0") -s 16 thick_book.pdf
EOF
}

# Check for required dependency
check_dependencies() {
    if ! command -v pdfjam >/dev/null 2>&1; then
        echo "Error: 'pdfjam' is required but not installed." >&2
        echo "Install it via Homebrew on macOS: brew install pdfjam" >&2
        echo "or via your system's TeX distribution (TeX Live / MacTeX)." >&2
        exit 1
    fi
}

# Normalize paper argument to LaTeX geometry format if needed
normalize_paper() {
    local p="$1"
    case "$p" in
        a0|a1|a2|a3|a4|a5|a6|b0|b1|b2|b3|b4|b5|b6|letter|legal|executive)
            echo "${p}paper"
            ;;
        *)
            echo "$p"
            ;;
    esac
}

while getopts ":o:p:s:lqfh" opt; do
    case "$opt" in
        o) output_file="$OPTARG" ;;
        p) paper="$(normalize_paper "$OPTARG")" ;;
        s)
            if ! [[ "$OPTARG" =~ ^[0-9]+$ ]] || (( OPTARG % 4 != 0 || OPTARG <= 0 )); then
                echo "Error: Signature size (-s) must be a positive multiple of 4 (e.g. 4, 8, 12, 16, 20...)" >&2
                exit 1
            fi
            signature="$OPTARG"
            ;;
        l) other_edge=true ;;
        q) quiet=true ;;
        f) force=true ;;
        h) usage; exit 0 ;;
        \?) echo "Error: Unknown option -$OPTARG" >&2; usage; exit 1 ;;
        :)  echo "Error: Option -$OPTARG requires an argument." >&2; usage; exit 1 ;;
    esac
done

shift $((OPTIND - 1))

if [[ $# -eq 0 ]]; then
    echo "Error: Please specify at least one PDF file." >&2
    usage
    exit 1
fi

if [[ -n "$output_file" && $# -gt 1 ]]; then
    echo "Error: -o can only be specified when processing a single input file." >&2
    exit 1
fi

check_dependencies

process_pdf() {
    local in_file="$1"
    local out_file="$2"

    if [[ ! -f "$in_file" ]]; then
        echo "Error: File '$in_file' not found." >&2
        return 1
    fi

    if [[ -f "$out_file" && "$force" != true ]]; then
        echo "Error: Output file '$out_file' already exists. Use -f to overwrite." >&2
        return 1
    fi

    local pdfjam_args=(
        "--nup" "2x1"
        "--landscape"
        "--paper" "$paper"
        "--outfile" "$out_file"
    )

    if [[ -n "$signature" ]]; then
        pdfjam_args+=("--signature" "$signature")
    else
        pdfjam_args+=("--booklet" "true")
    fi

    if [[ "$other_edge" == true ]]; then
        pdfjam_args+=("--otheredge")
    fi

    if [[ "$quiet" == true ]]; then
        pdfjam_args+=("--quiet")
    fi

    echo "Generating booklet: '$in_file' -> '$out_file' (${paper})..."

    if ! pdfjam "${pdfjam_args[@]}" -- "$in_file" -; then
        echo "Error: Failed to generate booklet for '$in_file'." >&2
        return 1
    fi

    echo "Successfully created '$out_file'"
}

status=0
for file in "$@"; do
    if [[ -n "$output_file" ]]; then
        target="$output_file"
    else
        dir="$(dirname "$file")"
        base="$(basename "$file" .pdf)"
        target="${dir}/${base}-booklet.pdf"
    fi

    if ! process_pdf "$file" "$target"; then
        status=1
    fi
done

exit "$status"
