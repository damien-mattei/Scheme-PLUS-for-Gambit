#!/bin/bash
# run-r7rs.sh : runs the R7RS benchmarks in Scheme (NAME.scm) and in Scheme+ with the type annotation (NAME+.scm) , each program
# alone in its own process , one after the other ; a table of the times in ms (the median of the rounds , each one the median of 3
# elapsed times) , the ratio Scheme / Scheme+ (greater than 1 : Scheme+ is faster) , its geometric mean , and the check that the two
# versions give the same result.
# Usage : ./run-r7rs.sh [-r rounds] [-n] [name ...]   (default : 1 round , all the benchmarks ; -n : no build , the programs built
# before in .bench are run again)
# To run on a machine at rest ; on a processor with performance and efficiency cores , on the performance cores
# (taskset -c 0-11 ./run-r7rs.sh , see lscpu -e).
# Author: Damien Mattei
B=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$B/../../.." && pwd)              # the directory of Scheme+ for Gambit
T=$B/.bench                               # the converted and compiled programs
rounds=1; build=yes
while getopts r:n o; do case $o in r) rounds=$OPTARG ;; n) build=no ;; *) exit 1 ;; esac; done
shift $((OPTIND - 1))
names=${*:-fib tak nqueens primes quicksort puzzle mbrot pnpoly ray deriv fft gauss}
GSC=${GSC:-$(cat "$R/.gsc" 2>/dev/null || echo gsc)}
export GSC GSI=${GSI:-$(dirname "$GSC")/gsi}
module() { echo "bench-$1" | sed 's/+$/-plus/'; } # the module name of a program (no + in Gambit)
export -f module
# gsc -exe compiles all the modules : the programs are the modules of one executable , that runs only the one given by the variable
# PROGRAM ; the programs and bench-common are compiled in a copy of the repository
prepare() {
  mkdir -p "$T/repo" && rsync -a --exclude='*@gambit*' --exclude='*.c' --exclude='*.o' --exclude=.git --exclude=examples --exclude=tests "$R/" "$T/repo/" && cp "$B/bench-common.sld" "$T/repo/"; }
build_program() { # the names defined at the top of the program are put in its namespace ; the declaration : safe
  case $1 in *+) "$R/curly-infix2prefix4gambit" "$B/$1.scm" > "$T/$1.scm" || return 1 ;; *) cp "$B/$1.scm" "$T/" ;; esac
  names=$("$GSI" -e '(let loop () (let ((f (read)))
     (unless (eof-object? f)
       (when (and (pair? f) (memq (car f) (quote (define <+))) (pair? (cdr f)))
         (display (let h ((x (cadr f))) (if (pair? x) (h (car x)) x))) (display " "))
       (loop))))' < "$T/$1.scm")
  [ -n "$names" ] || return 1
  python3 -I -c '
import sys
s = open(sys.argv[1], encoding="utf-8").read()
i = j = s.index("(import"); depth = 0       # j : the end of the import form , its closing parenthesis
while True:
    depth += {"(": 1, ")": -1}.get(s[j], 0); j += 1
    if depth == 0: break
open(sys.argv[2], "w", encoding="utf-8").write(s[:j] + "\n" + sys.argv[3] + "\n(##declare (standard-bindings) (extended-bindings))\n" + s[j:])
' "$T/$1.scm" "$T/repo/$(module $1).scm" "(##namespace (\"$(module $1)#\" $names))"
}
finish() {
  mods=$(for n in $names; do module $n; module $n+; done)
  echo '(##load-module (string->symbol (getenv "PROGRAM")))' > "$T/repo/bench-main.scm"
  (cd "$T/repo" && "$GSC" -:~~userlib="$T/repo" -o bench -exe -nopreload . $(cat "$B/../modules.txt") bench-common $mods bench-main) > "$T/build.log" 2>&1 || { grep -v 'WARNING\|:$' "$T/build.log" | head -20; return 1; }
}
run_program() { PROGRAM=$(module $1) "$T/repo/bench"; }
mkdir -p "$T"
if [ $build = yes ]; then
  prepare || { echo "the preparation failed"; exit 1; }
  export -f build_program; export B R T
  for n in $names; do echo $n; echo $n+; done | xargs -P ${JOBS:-4} -I{} bash -c 'build_program "$1" > "$T/$1.log" 2>&1 || { cat "$T/$1.log"; echo "$1 : the build failed"; exit 255; }' _ {} || exit 1
  if declare -F finish > /dev/null; then finish || { echo "the build failed"; exit 1; }; fi
fi
: > "$T/times.txt"
for ((r = 0; r < rounds; r++)); do
  for n in $names; do
    if [ $((r % 2)) = 0 ]; then both="$n $n+"; else both="$n+ $n"; fi # the first one changes at each round
    for p in $both; do
      line=$(run_program $p < /dev/null 2> "$T/$p.err" | grep -a ' ; ' | tail -1)
      [ -n "$line" ] || { cat "$T/$p.err"; echo "$p failed"; line="$p ; $n ; 0 ; FAILED"; }
      echo "$p ; $line" >> "$T/times.txt"
    done
  done
done
awk -F' ; ' '
  function median(p,   i, j, x, a) { # of the times of the program p
    for (i = 1; i <= k[p]; i++) { x = t[p, i]; for (j = i - 1; j >= 1 && a[j] > x; j--) a[j + 1] = a[j]; a[j + 1] = x }
    return a[int(k[p] / 2) + 1] }
  { n = $1; sub(/\+$/, "", n); if (!(n in seen)) { seen[n] = 1; names[++nb] = n }
    t[$1, ++k[$1]] = $4 + 0; if (!(n in result)) result[n] = $5; else if (result[n] != $5) different[n] = $5 }
  END {
    printf "%-12s %8s %8s %6s  same result\n", "times in ms", "Scheme", "Scheme+", "ratio"
    for (i = 1; i <= nb; i++) {
      n = names[i]; s = median(n); p = median(n "+"); ratio = p > 0 ? s / p : 0; if (ratio > 0) { sum += log(ratio); count++ }
      printf "%-12s %8d %8d %6.2f  %s", n, s, p, ratio, n in different ? "DIFFERENT : " result[n] " , " different[n] : result[n]
      if (k[n] > 1) { printf "  Scheme"; for (j = 1; j <= k[n]; j++) printf " %d", t[n, j]; printf "  Scheme+"; for (j = 1; j <= k[n]; j++) printf " %d", t[n "+", j] }
      printf "\n" }
    if (count) printf "geometric mean of the ratios : %.2f\n", exp(sum / count) }' "$T/times.txt"
