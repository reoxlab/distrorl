# DistroRL cpu-build: proyecto C fijo (sustituto ligero de build-linux-kernel)
# Compila con gcc -O2. El binario imprime un checksum que debe coincidir.
# Compilador fijo: gcc en las 6 distros (no el `cc` por defecto de make).
CC = gcc
CFLAGS ?= -O2 -Wall
LDFLAGS ?= -lm
SRCS = main.c ray.c hash.c sort.c matmul.c prime.c
OBJS = $(SRCS:.c=.o)
BIN = cbuild

all: $(BIN)

$(BIN): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $(OBJS) $(LDFLAGS)

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) $(BIN)

check: $(BIN)
	./$(BIN)

.PHONY: all clean check
