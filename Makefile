CFLAGS = -g -Wall
SOURCES = hofstadter.c
TARGET = hofstadter

.PHONY: all clean test

default: all

all: $(TARGET)

$(TARGET): $(SOURCES)
	gcc $< $(CFLAGS) -o $@

test: $(TARGET)
	sh tests/test_hofstadter.sh

clean:
	rm -f $(TARGET)
	rm -rf $(TARGET).dSYM