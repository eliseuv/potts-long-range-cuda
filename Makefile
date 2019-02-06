# NEW COMMENT
# Where is it compiled HOME/CLUSTER
LOCAL := CLUSTER

# System and Application to be compiled
SYS := PottsLongRange
APP := Evolution

# C Compiler
COMPILER := g++
CCFLAGS := -std=c++11 #-O3
# CUDA compiler
CUDA_COMPILER := nvcc
CUDA_FLAGS := -std=c++11 #-O3
# Linker
LINKER := $(CUDA_COMPILER)
LDFLAGS := $(CUDA_FLAGS)

# CUDA path
ifeq ($(LOCAL), HOME)
	CUDA_PATH := /opt/cuda
else ifeq ($(LOCAL), CLUSTER)
	CUDA_PATH := /opt/cuda-9.0/lib64
endif

# Libraries
CUDA_LIBS := -L$(CUDA_PATH)/lib -lcudart -lcurand

# Execution
ifeq ($(LOCAL), HOME)
	CUDA_EXEC := optirun nvprof
else ifeq ($(LOCAL), CLUSTER)
	CUDA_EXEC := nvprof
endif

#########################################################################

# System paths
SYS_SRC_FILES := $(wildcard ./sys/$(SYS)/src/*.cpp) $(wildcard ./sys/$(SYS)/src/*.cu)
SYS_OBJ_FILES := $(SYS_SRC_FILES)
SYS_OBJ_FILES := $(patsubst ./sys/$(SYS)/src/%.cpp, ./sys/$(SYS)/obj/%.o, $(SYS_OBJ_FILES))
SYS_OBJ_FILES := $(patsubst ./sys/$(SYS)/src/%.cu, ./sys/$(SYS)/obj/%.o, $(SYS_OBJ_FILES))

SYS_INCS  := -I./sys/$(SYS)/inc
SYS_LIBS := $(CUDA_LIBS)

# Application paths
APP_SRC_FILES := $(wildcard ./app/$(APP)/src/*.cpp) $(wildcard ./app/$(APP)/src/*.cu)
APP_OBJ_FILES := $(APP_SRC_FILES)
APP_OBJ_FILES := $(patsubst ./app/$(APP)/src/%.cpp, ./app/$(APP)/obj/%.o, $(APP_OBJ_FILES))
APP_OBJ_FILES := $(patsubst ./app/$(APP)/src/%.cu, ./app/$(APP)/obj/%.o, $(APP_OBJ_FILES))

APP_INCS  := $(SYS_INCS) -I./app/$(APP)/inc
APP_LIBS := $(SYS_LIBS)

OBJ_FILES := $(SYS_OBJ_FILES) $(APP_OBJ_FILES)

#########################################################################

# System objects rule
./sys/$(SYS)/obj/%.o: ./sys/$(SYS)/src/%.cpp
	$(COMPILER) -c $< -o $@ $(CCFLAGS) $(SYS_INCS) $(SYS_LIBS)
./sys/$(SYS)/obj/%.o: ./sys/$(SYS)/src/%.cu
	$(CUDA_COMPILER) -c $< -o $@ $(CUDA_FLAGS) $(SYS_INCS) $(SYS_LIBS)

# Application objects rule
./app/$(APP)/obj/%.o: ./app/$(APP)/src/%.cpp
	$(CUDA_COMPILER) -c $< -o $@ $(CUDA_FLAGS) $(APP_INCS) $(APP_LIBS)
./app/$(APP)/obj/%.o: ./app/$(APP)/src/%.cu
	$(CUDA_COMPILER) -c $< -o $@ $(CUDA_FLAGS) $(APP_INCS) $(APP_LIBS)

#########################################################################

# CUDA compilation
all: clean cuda_build

dirs:
	mkdir -p ./sys/$(SYS)/obj ./app/$(APP)/obj ./app/$(APP)/bin

cuda_build: dirs $(OBJ_FILES)
	$(LINKER) $(OBJ_FILES) $(LDFLAGS) $(CUDA_LIBS) -o ./app/$(APP)/bin/$(APP)_cuda

cuda_run: cuda_build
	$(CUDA_EXEC) ./app/$(APP)/bin/$(APP)_cuda

# Clean build
clean:
	rm -rf ./sys/$(SYS)/obj ./app/$(APP)/obj ./app/$(APP)/bin
