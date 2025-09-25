GPR_FILE = *.gpr
GPR_PATH = $(PROJECT_DIR)/$(GPR_FILE)

APEX_BINDINGS = apex_thick_95

JOBS =

ifneq (,${JOBS})
	GPRBUILD_JOBS=-j${JOBS}
endif

OBJECT_DIR = $(realpath $(OUTPUT_DIR))
OS ?= _unknown_
ifeq ($(OS),Windows_NT)
	OBJECT_DIR := $(shell cygpath -m $(OBJECT_DIR))
endif

IMAGE_TYPE = $(subst .,,$(suffix $(@:.dbg=)))

LINK_DRIVER = python3

ifeq ($(OS),Windows_NT)
	LINK_DEOS_PATH = $(shell cygpath -m $(LINK_DEOS)).py
else
	LINK_DEOS_PATH = $(LINK_DEOS).py
endif

FLAGS.cada = $(gccCppCompileDebug) $(gccCppCompileOptimization) $(gccCppCompileDirectories) $(gccCppCompileDefinedMacros)

ada_object.o: FORCE
	gprbuild -P $(GPR_PATH) -o $@ ${GPRBUILD_JOBS} \
		-XGPR_OBJ_DIR=$(OBJECT_DIR) -XRUNTIME=cert -XBINDING=$(APEX_BINDINGS) \
		--target=$(CROSS_COMPILER_TARGET) -cargs:Ada $(FLAGS.cada)

.PHONY: FORCE
FORCE:
