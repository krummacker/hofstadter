#!/bin/sh
set -eu

output=$(./hofstadter)

for expected in \
  "hof(1) = 1" \
  "hof(2) = 1" \
  "hof(3) = 2" \
  "hof(10) = 6" \
  "hof(20) = 12" \
  "hof(42) = 23"
do
  if ! printf '%s\n' "$output" | grep -Fqx "$expected"; then
    printf 'Missing expected output: %s\n' "$expected" >&2
    exit 1
  fi
done

value_count=$(printf '%s\n' "$output" | awk '/^hof\(/ { count++ } END { print count + 0 }')
if [ "$value_count" -ne 42 ]; then
  printf 'Expected 42 sequence values, got %s\n' "$value_count" >&2
  exit 1
fi

printf 'Hofstadter sequence checks passed.\n'
