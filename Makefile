ROOT_DIR      := .
INCLUDE_DIR  	:= $(ROOT_DIR)/include
SRC_DIR      	:= $(ROOT_DIR)/src
TEST_DIR      := $(ROOT_DIR)/test
LIB_DIR      	:= $(ROOT_DIR)/lib


CC := clang

CFLAGS := -std=c11 -O3 -march=native -fno-math-errno -I$(INCLUDE_DIR)
CFLAGS_TEST := -std=c11 -g -O0 -I$(INCLUDE_DIR)

LDFLAGS = -L$(LIB_DIR)
LDLIBS = -lm -lmpfr -lgmp -lcore_exp -lvexp -lvmexp

UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_M),aarch64)
    CFLAGS += -DNO_ASSEMBLY_TIMING
    CFLAGS_TEST += -DNO_ASSEMBLY_TIMING
endif

ifeq ($(UNAME_S),Darwin)
    CFLAGS += -DNO_ASSEMBLY_TIMING
    CFLAGS_TEST += -DNO_ASSEMBLY_TIMING

    SDKROOT := $(shell xcrun --show-sdk-path)
    CFLAGS  += -isysroot $(SDKROOT) -I/opt/homebrew/include
    CFLAGS_TEST += -isysroot $(SDKROOT) -I/opt/homebrew/include
    LDFLAGS += -isysroot $(SDKROOT) -L/opt/homebrew/lib
endif


FUNC_SRCS = $(SRC_DIR)/vexp.c
FUNC_OBJS = $(FUNC_SRCS:.c=.o)

TEST_EXEC = vector_tester
TEST_SRC  = $(TEST_DIR)/vector_tester.c
TEST_OBJ  = $(TEST_SRC:.c=.o)



CORE_LIBS      = libcore_exp.a
CORE_LIBS_DIR  = $(LIB_DIR)/libcore_exp.a
CORE_SRC       = $(SRC_DIR)/core_exp.c
CORE_OBJ      := $(CORE_SRC:.c=.o)

VMEXP_LIBS      = libvmexp.a
VMEXP_LIBS_DIR  = $(LIB_DIR)/libvmexp.a
VMEXP_SRC  	   = $(SRC_DIR)/vlibm_exp.c
VMEXP_OBJ      := $(VMEXP_SRC:.c=.o)

VEXP_LIBS      = libvexp.a
VEXP_LIBS_DIR  = $(LIB_DIR)/libvexp.a
VEXP_SRC  	   = $(SRC_DIR)/vexp.c
VEXP_OBJ      := $(VEXP_SRC:.c=.o)

ALL_SRCS := $(wildcard $(SRC_DIR)/*.c) $(wildcard $(TEST_DIR)/*.c)
ALL_OBJS := $(ALL_SRCS:.c=.o)
ALL_ASM  := $(ALL_SRCS:.c=.s)


all: build $(CORE_LIBS) $(VEXP_LIBS) $(VMEXP_LIBS) $(TEST_EXEC)

build:
	mkdir -p $(LIB_DIR)

$(CORE_LIBS): $(CORE_OBJ) build
	ar $(ARFLAGS) $(CORE_LIBS_DIR) $(CORE_OBJ)
	ar x $(CORE_LIBS_DIR)

$(CORE_OBJ): $(CORE_SRC)
	$(CC) $(CFLAGS) -c $(CORE_SRC) -o $(CORE_OBJ)

$(VMEXP_LIBS): $(VMEXP_OBJ) build
	ar $(ARFLAGS) $(VMEXP_LIBS_DIR) $(VMEXP_OBJ)
	ar x $(VMEXP_LIBS_DIR)

$(VMEXP_OBJ): $(VMEXP_SRC)
	$(CC) $(CFLAGS) -c $(VMEXP_SRC) -o $(VMEXP_OBJ)

$(VEXP_LIBS): $(VEXP_OBJ) build
	ar $(ARFLAGS) $(VEXP_LIBS_DIR) $(VEXP_OBJ)
	ar x $(VEXP_LIBS_DIR)


$(VEXP_OBJ): $(VEXP_SRC)
	$(CC) $(CFLAGS) -c $(VEXP_SRC) -o $(VEXP_OBJ)

$(TEST_EXEC): $(FUNC_OBJS) $(TEST_OBJ) $(CORE_LIBS) $(VEXP_LIBS) $(VMEXP_LIBS)
	$(CC) -fno-lto -O0 -o $@ $(TEST_OBJ) $(LDFLAGS) $(LDLIBS)

$(TEST_OBJ): $(TEST_SRC)
	$(CC) $(CFLAGS_TEST) -c $< -o $@

asm: $(ALL_ASM)

%.s: %.c
	$(CC) $(CFLAGS) -S -fverbose-asm $< -o $@

obj: $(ALL_OBJS)

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

run-tests: $(TEST_EXEC)
	for i in 256 512 1024 2048 4096 8192 16384; do taskset 01 ./vector_tester exp 8 $$i 131072 1 1 3; done

clean:
	rm -f $(FUNC_OBJS) $(TEST_OBJ) $(TEST_EXEC) $(CORE_OBJ) $(VEXP_OBJ) $(VMEXP_OBJ) $(FUNC_SRC:.c=.s) $(TEST_SRC:.c=.s) $(ALL_OBJS) $(ALL_ASM)   *.s *.o *.a vexp_tester
	rm -r -f lib
	rm -f *.bin

.PHONY: all clean run-tests
