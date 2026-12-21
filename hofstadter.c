#define _POSIX_C_SOURCE 200809L

#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <time.h>

static int parse_limit(int argc, char **argv, size_t *limit)
{
  if (argc == 1)
  {
    *limit = 42;
    return 0;
  }

  if (argc != 2)
  {
    fprintf(stderr, "Usage: %s [limit]\n", argv[0]);
    return -1;
  }

  errno = 0;
  char *end;
  long parsed = strtol(argv[1], &end, 10);
  if (errno == ERANGE || end == argv[1] || *end != '\0' ||
      parsed < 1 || parsed > INT_MAX)
  {
    fprintf(stderr, "Invalid limit '%s': expected an integer from 1 to %d.\n",
            argv[1], INT_MAX);
    return -1;
  }

  *limit = (size_t)parsed;
  return 0;
}

int main(int argc, char **argv)
{
  size_t limit;
  if (parse_limit(argc, argv, &limit) != 0)
    return EXIT_FAILURE;

  if (limit > SIZE_MAX / sizeof(int) - 1)
  {
    fprintf(stderr, "Limit is too large to allocate the sequence cache.\n");
    return EXIT_FAILURE;
  }

  int *cache = calloc(limit + 1, sizeof(*cache));
  if (cache == NULL)
  {
    perror("Unable to allocate sequence cache");
    return EXIT_FAILURE;
  }

  cache[1] = 1;
  if (limit >= 2)
    cache[2] = 1;

  time_t rawtime1, rawtime2;
  struct timespec start, end;
  struct tm *timeinfo;

  printf("Hofstadter function\n");
  printf("===================\n\n");

  if (clock_gettime(CLOCK_MONOTONIC, &start) != 0)
  {
    perror("clock_gettime");
    free(cache);
    return EXIT_FAILURE;
  }

  time(&rawtime1);
  timeinfo = localtime(&rawtime1);
  printf("Current local time and date: %s\n", asctime(timeinfo));

  for (size_t n = 3; n <= limit; n++)
  {
    size_t first = n - (size_t)cache[n - 1];
    size_t second = n - (size_t)cache[n - 2];
    long long value = (long long)cache[first] + cache[second];
    if (value > INT_MAX)
    {
      fprintf(stderr, "Hofstadter value at %zu exceeds the supported range.\n", n);
      free(cache);
      return EXIT_FAILURE;
    }
    cache[n] = (int)value;
  }

  for (size_t n = 1; n <= limit; n++)
    printf("hof(%zu) = %d\n", n, cache[n]);

  time(&rawtime2);
  if (clock_gettime(CLOCK_MONOTONIC, &end) != 0)
  {
    perror("clock_gettime");
    free(cache);
    return EXIT_FAILURE;
  }

  timeinfo = localtime(&rawtime2);
  printf("Current local time and date: %s", asctime(timeinfo));
  double elapsed = (double)end.tv_sec - (double)start.tv_sec +
                   (double)(end.tv_nsec - start.tv_nsec) / 1000000000.0;
  printf("Program execution took %.6f seconds.\n", elapsed);

  free(cache);
  return 0;
}