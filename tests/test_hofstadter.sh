#!/bin/sh
set -eu

output=$(./hofstadter)

if ! printf '%s\n' "$output" | grep -Eq '^Program execution took [0-9]+\.[0-9]{6} seconds\.$'; then
  printf 'Elapsed time should be reported with fractional-second precision.\n' >&2
  exit 1
fi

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

custom_output=$(./hofstadter 50)
if ! printf '%s\n' "$custom_output" | grep -Fqx "hof(43) = 24" ||
   ! printf '%s\n' "$custom_output" | grep -Fqx "hof(50) = 25"; then
  printf 'Custom limit did not produce the expected sequence value.\n' >&2
  exit 1
fi

custom_value_count=$(printf '%s\n' "$custom_output" | awk '/^hof\(/ { count++ } END { print count + 0 }')
if [ "$custom_value_count" -ne 50 ]; then
  printf 'Expected 50 sequence values for custom limit, got %s\n' "$custom_value_count" >&2
  exit 1
fi

single_output=$(./hofstadter 1)
if ! printf '%s\n' "$single_output" | grep -Fqx "hof(1) = 1"; then
  printf 'Limit of 1 did not produce the base value.\n' >&2
  exit 1
fi

if ./hofstadter 0 >/dev/null 2>&1; then
  printf 'Zero limit should be rejected.\n' >&2
  exit 1
fi

if ./hofstadter not-a-number >/dev/null 2>&1; then
  printf 'Non-numeric limit should be rejected.\n' >&2
  exit 1
fi

if ./hofstadter 999999999999999999999999 >/dev/null 2>&1; then
  printf 'Out-of-range limit should be rejected.\n' >&2
  exit 1
fi

if ./hofstadter 10 20 >/dev/null 2>&1; then
  printf 'Multiple limits should be rejected.\n' >&2
  exit 1
fi

printf 'Hofstadter sequence checks passed.\n'
