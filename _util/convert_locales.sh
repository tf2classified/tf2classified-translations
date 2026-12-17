#!/usr/bin/env bash

set -e

fValidateOnly=false

if [[ "${1:-}" == "--validate-only" ]]; then
	fValidateOnly=true
	shift
fi

SourceDir="$(realpath "${1:?Usage: $0 [--validate-only] <SourceDir>}")"
OutputDir="converted_$(basename "$SourceDir")"
nErrors=0

if [[ "$fValidateOnly" == false ]]; then
	mkdir -p "$OutputDir"
fi

while IFS= read -r -d '' File; do
	if [[ "$File" != *.txt ]]; then
		echo "::error file=$File::Unexpected file $File"
		(( nErrors+=1 ))
		continue
	fi

	if [[ "$(LC_ALL=C head -c 3 "$File" | od -An -tx1 | tr -d ' \n')" != "efbbbf" ]]; then
		echo "::error file=$File::$File is not UTF-8-BOM"
		(( nErrors+=1 ))
		continue
	fi

	if [[ "$fValidateOnly" == false ]]; then
		Out="$OutputDir/${File#"$SourceDir"/}"
		mkdir -p "$(dirname "$Out")"
		iconv -f UTF-8 -t UTF-16LE "$File" -o "$Out"
	fi
done < <( find "$SourceDir" -type f -print0 )

exit "$nErrors"