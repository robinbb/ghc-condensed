#!/usr/bin/env bash
# tc-irs.sh DIR FILE [GHC FLAGS...]: typecheck FILE from DIR with the built
# compiler, -fno-code, warnings off but -Wincomplete-record-selectors on;
# print the diagnostics only.
R=/home/anon/repos/robinbb/ghc-condensed
S=/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad
dir=$1; file=$2; shift 2
out=$S/chk/$(echo "$dir/$file" | tr '/' '_')
mkdir -p "$out"
(cd "$R/$dir" && "$R/_build-lateccs/stage1/bin/ghc" -fno-code -fforce-recomp -w -Wincomplete-record-selectors -outputdir "$out" "$@" "$file" > "$out.log" 2>&1)
echo "== $dir/$file (exit $?)"
grep -v '^\[' "$out.log" | grep -v '^$' | head -30
