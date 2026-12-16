#!/bin/bash
# run-benchmarks.sh : the benchmarks of Scheme+ for Gambit (translated from examples/benchmarks of Scheme+ for Racket) :
# the four programs written five times (bench-scheme.scm , bench-scheme+.scm , bench-annotated+.scm , bench-infix+.scm ,
# bench-infix-annotated+.scm) , the files of Scheme+ converted by curly-infix2prefix4gambit , then for each level of
# declarations one standalone executable (gsc -exe) with the five programs , and run ; a table of the times (the median
# of 7 cpu times in ms , bench-common.sld) by benchmark and version , and the check that all the versions give the same
# results.
# The levels of declarations , written at the beginning of each program :
#   none   : none (the default of gsc : safe , the procedures of Scheme are called as global variables)
#   std    : (declare (standard-bindings) (extended-bindings)) : the procedures of Scheme and of Gambit (+ , fl+ , fx+
#            ...) are not redefined by the program : inlined , with the checks of the types (safe)
#   unsafe : std and (not safe) : no checks of the types (a type error gives a wrong result , not an error)
# Usage : ./run-benchmarks.sh [level ...]   (default : none std unsafe) ; the libraries of Scheme+ must be compiled
# (make). To run on a machine at rest. With KEEP=1 the work directory (the programs , the executables , the outputs) is
# kept.
# Each program gets its own namespace (##namespace) : the five programs are modules of one executable and define the
# same names ; the main module bench-main runs them in their order. In a program importing (Scheme-PLUS) , declare is the declare of Scheme+ (types) : the declarations of
# Gambit are written ##declare.
B=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$B/../.." && pwd)                 # the directory of Scheme+ for Gambit
GSC=${GSC:-$(cat "$R/.gsc" 2>/dev/null || echo gsc)}
GSI=${GSI:-$(dirname "$GSC")/gsi}
export GSI
LEVELS=${*:-none std unsafe}
# the executable runs on one cpu (BENCH_CPU , by default 4) : on a processor with performance and efficiency cores (Intel
# 12th generation and later) a program runs about 4 times slower on an efficiency core , and the scheduler may put it on
# either ; give a performance core (lscpu -e : the cores with the highest MAXMHZ) ; BENCH_CPU=none : not pinned
BENCH_CPU=${BENCH_CPU:-4}
if [ "$BENCH_CPU" != none ] && command -v taskset > /dev/null; then PIN="taskset -c $BENCH_CPU"; else PIN=; fi
T=$(mktemp -d)
if [ -n "$KEEP" ]; then echo "the work directory is kept : $T"; else trap 'rm -rf $T' EXIT; fi # KEEP=1 : kept
VERSIONS="bench-scheme bench-scheme+ bench-annotated+ bench-infix+ bench-infix-annotated+"
module() { echo "$1" | sed 's/+$/-plus/; s/+/-plus-/g'; } # the module name of a version (no + in Gambit)
mkdir -p $T/prog
cp "$B/bench-scheme.scm" $T/prog/bench-scheme.scm
for v in $VERSIONS; do
  case $v in
    *+) "$R/curly-infix2prefix4gambit" "$B/$v.scm" > "$T/prog/$v.scm" || { echo "$v : the conversion failed"; exit 1; } ;;
  esac
done
for level in $LEVELS; do
  case $level in
    none) decl= ;;
    std) decl="(##declare (standard-bindings) (extended-bindings))" ;;
    unsafe) decl="(##declare (standard-bindings) (extended-bindings) (not safe))" ;;
    *) echo "unknown level $level (none , std , unsafe)"; exit 1 ;;
  esac
  # a clean copy of the repository (gsc -exe compiles all the modules) , with bench-common and the programs
  rm -rf $T/repo
  rsync -a --exclude='*@gambit*' --exclude='*.c' --exclude='*.o' --exclude='.git' --exclude=examples "$R/" $T/repo/
  cp "$B/bench-common.sld" $T/repo/
  mods=
  for v in $VERSIONS; do
    m=$(module $v)
    # the names defined at the top of the program , in its namespace ; the declarations after the imports
    names=$("$GSI" -e '(let loop () (let ((f (read)))
                           (unless (eof-object? f)
                             (when (and (pair? f) (memq (car f) (quote (define <+))) (pair? (cdr f)))
                               (display (let h ((x (cadr f))) (if (pair? x) (h (car x)) x))) (display " "))
                             (loop))))' < "$T/prog/$v.scm")
    [ -n "$names" ] || { echo "$v : no name defined at the top"; exit 1; }
    python3 -I - "$T/prog/$v.scm" "$T/repo/$m.scm" "$decl" "(##namespace (\"$m#\" $names))" <<'PYEOF'
import sys
src, dst, decl, ns = sys.argv[1:5]
s = open(src, encoding='utf-8').read()
i = s.index('(import')                      # the end of the import form : its closing parenthesis
depth = 0
for j in range(i, len(s)):
    if s[j] == '(': depth += 1
    elif s[j] == ')':
        depth -= 1
        if depth == 0: break
open(dst, 'w', encoding='utf-8').write(s[:j+1] + '\n' + ns + '\n' + decl + '\n' + s[j+1:])
PYEOF
    mods="$mods $m"
  done
  # the main module : the programs are run in their order (with -nopreload , a module not demanded is not run)
  for m in $mods; do echo "(##load-module '$m)"; done > $T/repo/bench-main.scm
  (cd $T/repo && "$GSC" -:~~userlib=$T/repo -o bench -exe -nopreload . $(cat "$B/modules.txt") bench-common $mods bench-main > $T/build-$level.log 2>&1) \
    || { grep -v 'WARNING\|:$' $T/build-$level.log | head -20; exit 1; }
  (cd / && $PIN $T/repo/bench) > $T/level-$level.txt || { cat $T/level-$level.txt; exit 1; }
  echo "declarations $level (times in ms) :"
  awk -F' ; ' '
    { if (!($2 in seen)) { seen[$2] = 1; b[++nb] = $2 }
      if (!($1 in seenv)) { seenv[$1] = 1; v[++nv] = $1 }
      t[$2, $1] = $3 ; r[$2, $1] = $4 }
    END {
      for (i = 1; i <= nb; i++) {
        printf "  %s :\n", b[i]; same = "#t"
        for (j = 1; j <= nv; j++) { printf "    %-26s %6d\n", v[j], t[b[i], v[j]]; if (r[b[i], v[j]] != r[b[i], v[1]]) same = "#f" }
        printf "    same results : %s (%s)\n", same, r[b[i], v[1]]
      } }' $T/level-$level.txt
done
