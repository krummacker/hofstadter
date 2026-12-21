# Hofstadter Function

A small C program that calculates and prints terms of the Hofstadter Q-sequence:

```text
Q(1) = Q(2) = 1
Q(n) = Q(n - Q(n - 1)) + Q(n - Q(n - 2)), for n >= 3
```

The sequence is computed iteratively, with previously calculated values kept
in a dynamically allocated cache. The program also prints local start and end
times and the elapsed duration measured with a monotonic clock.

## Build and run

Build with GCC:

```sh
make
```

Run with the default limit of 42:

```sh
./hofstadter
```

Pass one positive integer to choose a different limit. The limit is inclusive:

```sh
./hofstadter 50
```

The limit must be between 1 and `INT_MAX`. Large limits require more memory
and produce correspondingly more output; the program reports allocation
failures and values that exceed the supported `int` range.

## Tests

Build and run the regression tests with:

```sh
make test
```
