# Makefile of the examples of Scheme+ for Gambit
# author: Damien Mattei

# make : converts the Scheme+ files of this directory (*+.scm) in output_files_directory/ (the files *-sweet+.scm ,
#        written in sweet-expressions (SRFI 110) , with sweet-infix2prefix4gambit , the other ones with
#        curly-infix2prefix4gambit) : a program NAME+.scm gives output_files_directory/NAME.scm , the library
#        matrix-by-vectors+.scm gives output_files_directory/matrix-by-vectors.sld (the library (matrix-by-vectors) :
#        no + in the name of a library of Gambit) ; then compiles the library (in
#        output_files_directory/matrix-by-vectors@gambitVERSION@C/) and the programs (gsc) : NAME.o1
# make sssdyna          : runs the compiled program SssDyna (the subset sum problem)
# make sssdyna-script   : runs it as a script (gsi interprets the program , the libraries are the compiled ones)
# make sweet            : runs the compiled program example-sweet (written in sweet-expressions , SRFI 110)
# make sweet-script     : runs it as a script
# make retro            : runs the compiled program of the back propagation v3 (by vectors , translated from Scheme+ for
#                         Racket by the way of Guile and Chez , the library of matrices (matrix-by-vectors) , a record , a
#                         fixed seed)
# make retro-script     : runs it as a script (about 10 times slower)
# make retro-exe        : builds the standalone executable output_files_directory/retro (gsc -exe , with all the
#                         libraries of Scheme+ : about one minute) and runs it ; its memory stays small on a long run
# make clean
# The libraries of Scheme+ for Gambit must be compiled first (make) in the directory SCHEME_PLUS_FOR_GAMBIT :
#   make SCHEME_PLUS_FOR_GAMBIT=/path/to/Scheme+/for/Gambit
# The lines "*** WARNING -- Variable ... used in module ... is undefined" that Gambit writes when it loads a compiled
# program are harmless (names of the libraries of Scheme+ that the program does not call) : they are removed here.
# The benchmarks are in benchmarks/ (benchmarks/run-benchmarks.sh).

SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c

# the directory of Scheme+ for Gambit , with its libraries compiled
SCHEME_PLUS_FOR_GAMBIT = ..
SP := $(abspath $(SCHEME_PLUS_FOR_GAMBIT))

# the gsc of Gambit 4.9.8 or later that compiled the libraries of Scheme+ (written by make in .gsc) , and its gsi
GSC ?= $(or $(shell cat $(SP)/.gsc 2>/dev/null),gsc)
GSI = $(patsubst %gsc,%gsi,$(GSC))

# the version of Gambit (409008 for 4.9.8) : the name of the directory of the compiled library
VERSION := $(if $(filter clean,$(MAKECMDGOALS)),,$(shell $(GSC) -e '(display (system-version))' 2>/dev/null))

PARSER = $(SP)/curly-infix2prefix4gambit
SWEET_PARSER = $(SP)/sweet-infix2prefix4gambit

# sub directory where the converted files and the compiled programs and library are written
MODULE_DIRECTORY = output_files_directory
OUT := $(abspath $(MODULE_DIRECTORY))

# the options of gsi and gsc : the directory of Scheme+ (~~userlib) , and the one of the library (matrix-by-vectors)
OPTIONS = -:~~userlib=$(SP),search=$(OUT)

# the harmless warnings of Gambit when it loads a compiled program , removed
NO_WARNINGS = sed '/^\*\*\* WARNING -- Variable .* is undefined$$/d'

PROGRAMS = SssDyna example-sweet exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gambit
RETRO = exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gambit
LIBRARY = matrix-by-vectors

CONVERTED = $(addprefix $(MODULE_DIRECTORY)/,$(addsuffix .scm,$(PROGRAMS)) $(LIBRARY).sld)
# the compiled library , found by Gambit beside $(LIBRARY).sld
COMPILED_LIBRARY = $(MODULE_DIRECTORY)/$(LIBRARY)@gambit$(VERSION)@C/$(LIBRARY).o1
COMPILED = $(COMPILED_LIBRARY) $(addprefix $(MODULE_DIRECTORY)/,$(addsuffix .o1,$(PROGRAMS)))

all: $(CONVERTED) $(COMPILED)

$(MODULE_DIRECTORY):
	mkdir $@

# an empty file after an error would stop the next calls of make
.DELETE_ON_ERROR:

# a file in sweet-expressions (the rule with the shorter stem is chosen by make)
$(MODULE_DIRECTORY)/%-sweet.scm: %-sweet+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(SWEET_PARSER) $< > $@

$(MODULE_DIRECTORY)/%.scm: %+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

$(MODULE_DIRECTORY)/$(LIBRARY).sld: $(LIBRARY)+.scm | $(MODULE_DIRECTORY)
	@echo CONVERTING $< :
	$(PARSER) $< > $@

# the library , compiled by its name
$(COMPILED_LIBRARY): $(MODULE_DIRECTORY)/$(LIBRARY).sld
	@echo COMPILING $< :
	$(GSC) $(OPTIONS) $(LIBRARY)

# a program , compiled after the library that it may import (gsc writes NAME.o2 when NAME.o1 exists : the old ones are
# removed first)
$(MODULE_DIRECTORY)/%.o1: $(MODULE_DIRECTORY)/%.scm $(COMPILED_LIBRARY)
	@echo COMPILING $< :
	rm -f $(MODULE_DIRECTORY)/$*.o[0-9]*
	$(GSC) $(OPTIONS) $<

sssdyna: $(MODULE_DIRECTORY)/SssDyna.o1
	$(GSI) $(OPTIONS) $< | $(NO_WARNINGS)

sssdyna-script: $(MODULE_DIRECTORY)/SssDyna.scm
	$(GSI) $(OPTIONS) $<

sweet: $(MODULE_DIRECTORY)/example-sweet.o1
	$(GSI) $(OPTIONS) $< | $(NO_WARNINGS)

sweet-script: $(MODULE_DIRECTORY)/example-sweet.scm
	$(GSI) $(OPTIONS) $<

retro: $(MODULE_DIRECTORY)/$(RETRO).o1
	$(GSI) $(OPTIONS) $< | $(NO_WARNINGS)

retro-script: $(MODULE_DIRECTORY)/$(RETRO).scm $(COMPILED_LIBRARY)
	$(GSI) $(OPTIONS) $<

# the executable : gsc -exe compiles all the libraries of Scheme+ to C , in a copy of Scheme+ without its compiled files
# (exe/) , with the library and the program ; -nopreload : only the last module (the program) is run at the start , the
# libraries when they are imported
$(MODULE_DIRECTORY)/retro: $(MODULE_DIRECTORY)/$(RETRO).scm $(MODULE_DIRECTORY)/$(LIBRARY).sld
	@echo BUILDING THE EXECUTABLE $@ :
	rm -rf $(MODULE_DIRECTORY)/exe
	rsync -a --exclude='*@gambit*' --exclude='*.c' --exclude='*.o' --exclude='*.o[0-9]*' --exclude='.git' \
	  --exclude=examples --exclude=tests $(SP)/ $(MODULE_DIRECTORY)/exe/
	cp $(MODULE_DIRECTORY)/$(LIBRARY).sld $(MODULE_DIRECTORY)/$(RETRO).scm $(MODULE_DIRECTORY)/exe/
	cd $(MODULE_DIRECTORY)/exe && $(GSC) -:~~userlib=$(OUT)/exe -o ../retro -exe -nopreload . \
	  $$(cat $(SP)/examples/benchmarks/modules.txt) $(LIBRARY) $(RETRO) > ../exe.log 2>&1 \
	  || { grep -v 'WARNING\|:$$' ../exe.log | head -20; exit 1; }
	rm -rf $(MODULE_DIRECTORY)/exe

retro-exe: $(MODULE_DIRECTORY)/retro
	$<

clean:
	rm -rf $(MODULE_DIRECTORY)

.PHONY: all clean sssdyna sssdyna-script sweet sweet-script retro retro-script retro-exe
