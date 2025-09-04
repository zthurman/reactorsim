#!/bin/bash

################################################
# download-nrc-docs.sh
################################################

help() {
    echo "Usage: "$0" [OPTIONS]"
    echo ""
    echo "This script goes out to the NRC's website"
    echo "and slowly downloads a whole bunch of the"
    echo "posted reactor design documentation to your"
    echo "machine for processing. It is slow so that"
    echo "you don't get forbidden messages by slamming"
    echo "their server."
    echo ""
    echo "To get this help message:"
    echo "  $0 -h"
    echo ""
    echo "To download the PDFs to this directory:"
    echo "  $0"
    echo ""
}

################################################
# Argument Processing
################################################

while getopts "h" opt; do
    case "$opt" in
        h) 
            help
            exit 1
            ;;
        \?) echo "Invalid option: -$OPTARG" >&2
            help
            exit 1
            ;;
    esac
done
shift $((OPTIND-1))

################################################
# Variables and Functions
################################################

NRC_DOCS_URL="https://www.nrc.gov/docs/ML1122/"

download_html_page() {
    curl -s $NRC_DOCS_URL > page.html
}

################################################
# main
################################################

if [[ ! -e "page.html" ]]; then
    echo "Retrieving available PDF names from: '$NRC_DOCS_URL'"
    curl -s $NRC_DOCS_URL > page.html
fi

PDFS=($(grep -io "<a[[:space:]]*href=\"[^\"]\+\.pdf\">" page.html | sed -E 's/.*"([^"]*)".*/\1/' | awk -F'/' '{print $NF}'))

NUMBER_OF_PDFS=${#PDFS[@]}

echo "Found $NUMBER_OF_PDFS available PDFs at '$NRC_DOCS_URL'"

i=1
speen="/-\|"
echo -n ' '
for pdf in "${PDFS[@]}";
do
    printf "\b${speen:i++%${#speen}:1}"
    if [[ ! -e $pdf ]]; then
        sleep 5
        #echo "Downloading $pdf"
        wget -q -r -l1 -H -t1 -nd -N -np -A.pdf "${NRC_DOCS_URL}${pdf}"
    fi
done
echo ''
echo 'Done!'

################################################
# eof
################################################
