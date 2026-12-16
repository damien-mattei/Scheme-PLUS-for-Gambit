#!/bin/bash
# run-tests.sh : the tests of Scheme+ for Gambit
# each tests/<name>+.scm (Scheme+) is converted by curly-infix2prefix4gambit (sweet-infix2prefix4gambit for the files
# <name>-sweet+.scm , written in sweet-expressions) , then run by gsi (default) or compiled by gsc into a module loaded by
# gsi (--compiled) ; the failed checks are printed (tests/rackunit.sld) , then the counts of each test. Then the test
# suite of the sweet-expression reader (run-sweet-testsuite.scm) when all the tests are run.
# The libraries must be built before (make in the directory of Scheme+ for Gambit).
# Gambit : a compiled module loaded by gsi writes , when it is loaded , a warning « Variable "..." used in module "..."
# is undefined » for each procedure of Scheme+ it calls (the values are right) : these lines are not shown.
# Usage : tests/run-tests.sh [--compiled] [name ...]   (default : all the tests)
# GSI , GSC : the gsi and gsc of Gambit (by default the ones of the last make , written in .gsc)
R=$(cd "$(dirname "$0")/.." && pwd)
if [ -z "$GSC" ]; then
  if [ -s "$R/.gsc" ]; then GSC=$(cat "$R/.gsc"); else GSC=gsc; fi
fi
GSI=${GSI:-$(dirname "$GSC")/gsi}
[ -x "$GSI" ] || GSI=gsi
export GSI
O="-:~~userlib=$R"
mode=script
[ "$1" = --compiled ] && mode=compiled && shift
OUT=$(mktemp -d)
trap 'rm -rf $OUT' EXIT
# the library (tests rackunit) , compiled when its source is newer (compiled mode : a compiled program finds only the
# compiled libraries)
if [ $mode = compiled ]; then
  ro1=$(ls $R/tests/rackunit@gambit*@C/rackunit.o1 2>/dev/null | head -1)
  if [ -z "$ro1" ] || [ $R/tests/rackunit.sld -nt "$ro1" ]; then
    rm -rf $R/tests/rackunit@gambit*@C
    (cd $R && "$GSC" $O tests/rackunit) || exit 1 # Gambit : from the repository , by the name of the library (as make)
  fi
fi
names="$*"
all=no
[ -z "$names" ] && all=yes && names=$(cd $R/tests && ls *+.scm | sed 's/+\.scm$//')
status=0
for n in $names; do
  case $n in *-sweet) parser=sweet-infix2prefix4gambit ;; *) parser=curly-infix2prefix4gambit ;; esac
  if ! $R/$parser $R/tests/$n+.scm > $OUT/$n.scm 2> $OUT/$n.err; then
    echo "$n : conversion failed" ; tail -5 $OUT/$n.err ; status=1 ; continue
  fi
  if [ $mode = compiled ]; then
    if ! (cd $OUT && "$GSC" $O $n.scm > $OUT/$n.comp 2>&1) || [ ! -f $OUT/$n.o1 ]; then
      echo "$n : compilation failed" ; tail -15 $OUT/$n.comp ; status=1 ; continue
    fi
    (cd $R/tests && "$GSI" $O $OUT/$n.o1 2>&1 ; exit ${PIPESTATUS[0]}) \
      | grep -v '^\*\*\* WARNING -- Variable ".*" used in module ".*" is undefined$'
    [ ${PIPESTATUS[0]} = 0 ] || status=1
  else
    (cd $R/tests && "$GSI" $O $OUT/$n.scm) || status=1
  fi
done
# the test suite of the sweet-expression reader (the Readable project) : the counts of its two modes
if [ $all = yes ]; then
  (cd $R && "$GSI" $O tests/run-sweet-testsuite.scm 2>&1 | grep "tests ," ; exit ${PIPESTATUS[0]}) || status=1
fi
exit $status
