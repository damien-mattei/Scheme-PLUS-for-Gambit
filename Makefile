# Scheme+ for Gambit
#
# make       : compiles the libraries of Scheme+ (Scheme-PLUS/*.sld and the root Scheme-PLUS.sld , the library
#              (Scheme-PLUS)) , each after the libraries it imports : Scheme-PLUS/NAME.sld gives the directory
#              Scheme-PLUS/NAME@gambitVERSION@C/ (NAME.o1 , loaded by gsi) ; then the libraries of the parser
#              (SRFI-105/*.sld) , used by curly-infix2prefix4gambit , and the reader of SRFI 110 (SRFI-110/kernel.sld) ,
#              used by sweet-infix2prefix4gambit
# make test , make test-compiled : the tests (tests/run-tests.sh) , run by gsi , or compiled by gsc
# make examples : converts and compiles the examples (examples/Makefile , in examples/output_files_directory/)
# make clean : removes these directories , the compiled tests and the outputs of the examples (not .gsc , the gsc of the
#              previous make : rm .gsc forgets it)
#
# The parser : ./curly-infix2prefix4gambit [--verbose] program+.scm > program.scm converts a program written in Scheme+
# (curly infix , SRFI 105) to prefix Scheme+ for Gambit ; ./sweet-infix2prefix4gambit [--verbose] program-sweet+.scm
# converts a program written in sweet-expressions (SRFI 110).
#
# A program in prefix Scheme+ imports (Scheme-PLUS) , without the names of (gambit) that Scheme+ gives again :
#   (import (except (gambit) define if do when unless break declare fl+ ...) (Scheme-PLUS))
# and is run with the option -:~~userlib=<this directory> (the macros of Scheme+ include files from it at expansion
# time , and Gambit finds the libraries there) :
#   gsi -:~~userlib=<this directory> program.scm
#   gsc -:~~userlib=<this directory> program.scm ; gsi -:~~userlib=<this directory> program.o1
#
# GSC is the gsc of Gambit 4.9.8 or later (make GSC=/path/to/bin/gsc) : by default the one of the previous make (written
# in .gsc) , else gsc. A gsc of an older version first in the PATH , as the Gambit 4.9.3 of a distribution , would fail
# (its define-library and syntax-case are older) ; make writes the full path of GSC in .gsc .

GSC ?= $(or $(shell cat .gsc 2>/dev/null),gsc)

# the version of GSC , checked (except for make clean) : 409008 for 4.9.8
ifneq ($(MAKECMDGOALS),clean)
VERSION := $(shell $(GSC) -e '(display (system-version))' 2>/dev/null)
ifneq ($(shell [ "$(VERSION)" -ge 409008 ] 2>/dev/null && echo ok),ok)
$(error Scheme+ for Gambit needs Gambit 4.9.8 or later : '$(GSC)' gives the version '$(VERSION)' ; give the path of the gsc of Gambit 4.9.8 : make GSC=/path/to/bin/gsc)
endif
endif

# the libraries of Scheme+ , from the leaves to the root (the deprecated def-plus , lambda-x and rec-plus are not in
# (Scheme-PLUS) , make deprecated compiles them)
ORDER = gambit-compat match defvar alternating-parameters atom bitwise block condx conjunction declare disjunction \
	exponential exponentiation factorial flonum-fixnum increment insert int list little-greater-or-equal \
	map-nested modulo multiply not-equal overload recursive-apply replace return set-values-plus slice \
	source-locations square-and-cubic-root syntax when-unless while-do for-next-step lambda-plus def-function \
	defun operators-list infix if-parser range array superscript program-type operators if-then-else type \
	superscript-parser plus-minus-parser parser-declarations n-arity infix-prefix infix-prefix-postfix \
	in-equalities pratt-infix-parser infix-with-precedence-to-prefix parse-square-brackets nfx care-of-quotes \
	bracket-apply repeat-until def def-nfx assignment

DEPRECATED = def-plus lambda-x rec-plus

# the libraries of the parser of SRFI 105 (SRFI-105/*.sld) , in their order
PARSER_ORDER = scheme-types racket-types SRFI-105-curly-infix annot-plus parser-common

# the compiled library of Scheme-PLUS/NAME.sld
compiled = Scheme-PLUS/$(1)@gambit$(VERSION)@C/$(1).o1

LIBRARIES = $(foreach lib,$(ORDER),$(call compiled,$(lib)))

ROOT = Scheme-PLUS@gambit$(VERSION)@C/Scheme-PLUS.o1

parser-compiled = SRFI-105/$(1)@gambit$(VERSION)@C/$(1).o1

PARSER_LIBRARIES = $(foreach lib,$(PARSER_ORDER),$(call parser-compiled,$(lib)))

# the reader of SRFI 110 (SRFI-110/kernel.sld) , used by sweet-infix2prefix4gambit with the parser of SRFI 105
SWEET_PARSER = SRFI-110/kernel@gambit$(VERSION)@C/kernel.o1

# the files included by the transformers at expansion time
EXPAND = $(wildcard Scheme-PLUS/expand/*.scm)

all: .gsc $(LIBRARIES) $(ROOT) $(PARSER_LIBRARIES) $(SWEET_PARSER)

deprecated: $(foreach lib,$(DEPRECATED),$(call compiled,$(lib)))

.gsc:
	@command -v $(GSC) > .gsc

# each library depends on its source , on the files of expand/ and on the library compiled before it : a change
# compiles again the libraries after it (the macros of Gambit are copied into the libraries that import them)
previous :=
$(foreach lib,$(ORDER),$(eval $(call compiled,$(lib)): Scheme-PLUS/$(lib).sld $(EXPAND) $(previous))$(eval previous := $(call compiled,$(lib))))

$(foreach lib,$(DEPRECATED),$(eval $(call compiled,$(lib)): Scheme-PLUS/$(lib).sld $(LIBRARIES)))

Scheme-PLUS/%.o1:
	@echo COMPILING $(firstword $^) :
	$(GSC) -:~~userlib=$(CURDIR) Scheme-PLUS/$(basename $(notdir $@))

$(ROOT): Scheme-PLUS.sld $(LIBRARIES)
	@echo COMPILING Scheme-PLUS.sld :
	$(GSC) -:~~userlib=$(CURDIR) Scheme-PLUS

# the libraries of the parser import libraries of Scheme+ (care-of-quotes , parser-declarations , superscript ...)
previous := $(ROOT)
$(foreach lib,$(PARSER_ORDER),$(eval $(call parser-compiled,$(lib)): SRFI-105/$(lib).sld $(previous))$(eval previous := $(call parser-compiled,$(lib))))

SRFI-105/%.o1:
	@echo COMPILING $(firstword $^) :
	$(GSC) -:~~userlib=$(CURDIR) SRFI-105/$(basename $(notdir $@))

$(SWEET_PARSER): SRFI-110/kernel.sld $(ROOT) $(PARSER_LIBRARIES)
	@echo COMPILING SRFI-110/kernel.sld :
	$(GSC) -:~~userlib=$(CURDIR) SRFI-110/kernel

# the tests (tests/run-tests.sh) : the programs run by gsi (test) , or compiled by gsc and loaded by gsi (test-compiled)
test: all
	tests/run-tests.sh

test-compiled: all
	tests/run-tests.sh --compiled

examples: all
	$(MAKE) -C examples

clean:
	rm -rf Scheme-PLUS/*@gambit*@C Scheme-PLUS@gambit*@C SRFI-105/*@gambit*@C SRFI-110/*@gambit*@C tests/*@gambit*@C tests/*.o[0-9]*
	$(MAKE) -C examples clean

.PHONY: all deprecated test test-compiled examples clean
