#!/bin/bash -eu

sections=(Terraform Python)

exec > .gitignore

separator=""
for section in "${sections[@]}"
do
    echo "$separator"
    echo "# --- $section.gitignore ---"
    echo
    curl -sL https://raw.githubusercontent.com/github/gitignore/refs/heads/main/$section.gitignore
    separator=$'\n'
done

cat << EOF
$separator
# --- Terraform (custom) ---

.terraform.lock.hcl

$separator
# --- Custom ---

*.iso
EOF