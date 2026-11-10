#!/usr/bin/env bash
# Rebuilds the files SpoonInstall downloads from this repository:
#   Spoons/<Name>.spoon.zip  one zip per spoon in Source/
#   docs/docs.json           the index SpoonInstall reads to find each spoon
# Run it after changing anything in Source/ and commit the results.
set -euo pipefail

cd "$(dirname "$0")"
mkdir -p Spoons docs

# Prints the value of a metadata line such as: obj.version = "1.0"
metadata() {
	sed -nE "s/^obj\.$1 = \"(.*)\"$/\1/p" "$2"
}

# Prints the first line of the module description after the "--- === Name ===" header
description() {
	awk 'NR > 1 && /^--- [^=]/ { sub(/^--- /, ""); print; exit }' "$1"
}

entries=()
for dir in Source/*.spoon; do
	name=$(basename "$dir" .spoon)
	init="$dir/init.lua"

	rm -f "Spoons/$name.spoon.zip"
	(cd Source && zip -qrX "../Spoons/$name.spoon.zip" "$name.spoon" -x '*.DS_Store')

	entries+=("$(jq -n \
		--arg name "$name" \
		--arg desc "$(description "$init")" \
		--arg version "$(metadata version "$init")" \
		--arg author "$(metadata author "$init")" \
		--arg homepage "$(metadata homepage "$init")" \
		--arg license "$(metadata license "$init")" \
		'{name: $name, type: "Module", desc: $desc, version: $version, author: $author, homepage: $homepage, license: $license}')")
	echo "Built Spoons/$name.spoon.zip"
done

printf '%s\n' "${entries[@]}" | jq -s 'sort_by(.name)' >docs/docs.json
echo "Wrote docs/docs.json"
