<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Gambit<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Gambit is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Gambit runs or compiles them , and the libraries of Scheme+ must be compiled).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chibi" target="_blank">Chibi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The loops for , while and do ... while of Scheme+ are faster with the type annotation : in a region ANNOTATION-ON
the parser translates them into loops whose variables are arguments , as the do of R7RS , instead of variables modified
by an assignment at each turn. The program does not change. The new pragmas <b>LOOPS-OFF</b> and <b>LOOPS-ON</b> stop and
start this translation by region. The conditions and the limits are in <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>. The same translation
is in Scheme+ for Racket version 23.0.</p>
<p>The operators written in the macros of Scheme+ (for-each-in , incf ...) keep their meaning of Gambit in a program that
overloads them : with an overloaded + , for-each-in called it at each turn , and with a comparison overloaded for the
numbers it could give a false result. The network of the back propagation example learns 2.7 times faster (its network SINE
: 22 s instead of 58 s). With the annotation , {a ≠ b} of two fixnums or of two flonums is written (not (= ...)).</p>

<h2><u>Version 22.0:</u></h2>
<p>The first version of Scheme+ for Gambit , at the level of the version 22.0 of the five other versions (Racket , Guile
, Kawa , CHICKEN , Chez Scheme) , declare-literal included : the libraries of Scheme+ and the parser are translated
from the Guile version , with the same features : infix with operator precedence (Pratt parser) , chained comparisons
that evaluate a middle operand once ({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def
with return , overloading , pragmas CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration
<code>(declare-literal op ...)</code>.</p>
<p>The libraries of Scheme+ are R7RS libraries (define-library) , compiled by gsc. The macros of Gambit are not hygienic
: the names that the macros of Scheme+ bind around the code of the program (the loops of for-each-in , for ...) are
renamed scheme+-NAME , so that they do not capture the variables of the program , the operators written in these macros keep their meaning of
Gambit in a program that overloads them (tests/test-macros-operators+.scm) , and a return written in the template of another macro used in
the body of def or lambda+ returns from it , as in Racket and Guile. for-each-in recognizes the in-range of Scheme+ at
expansion time.</p>
<p>The type annotation (ANNOTATION-ON) writes the operations of Gambit on flonums and fixnums (fl+ , fx+ ...) : see
<a href="#type-annotation">The type annotation</a> below. The programs can also be written with the sweet-expressions
(SRFI 110) : see <a href="#sweet-expressions">Sweet-expressions</a> below.</p>

<h3>Requirements and build</h3>
<p>Gambit 4.9.8 or later (developed and tested with Gambit 4.9.8 , built from the sources of
<a href="https://github.com/gambit/gambit" target="_blank">gambit/gambit</a> , under <b>Linux</b>) , and nothing else :
the procedures of SRFI 69 (hash tables) , SRFI 25 (arrays) and the forms of Racket and Guile that Scheme+ uses are given
by its library (Scheme-PLUS gambit-compat) , and match by (Scheme-PLUS match) (the portable match of Alex Shinn). The
Gambit 4.9.3 of a Linux distribution can not be used (its define-library and syntax-case are older).</p>
<p><b>The libraries of Scheme+ must be compiled</b>. In the directory of Scheme+ for Gambit :</p>
<pre>
make
</pre>
<p>compiles the libraries in the order of their dependencies (Scheme-PLUS/NAME.sld gives
Scheme-PLUS/NAME@gambit409008@C/NAME.o1) , the root library (Scheme-PLUS) , then the libraries of the parser (SRFI-105/)
and the reader of SRFI 110 (SRFI-110/kernel.sld) , in about 2 minutes. <b>make clean</b> removes them. <b>The gsc to
use</b> is given by GSC (<code>make GSC=/path/to/bin/gsc</code>) , else it is the gsc of the PATH : make checks that its
version is 4.9.8 or later , and writes its full path in .gsc : the scripts of the parsers , of the tests and of the
examples use it (and the gsi of its directory).</p>
<p>The library names have no + (Gambit refuses it) : the root library of Scheme+ is <b>(Scheme-PLUS)</b> , the others
(Scheme-PLUS assignment) , (Scheme-PLUS overload) ... Gambit finds them with the option
<code>-:~~userlib=&lt;dir&gt;</code> , where &lt;dir&gt; is the directory of Scheme+ for Gambit ; the macros of
Scheme+ also include files from it at expansion time.</p>

<p><b>Installation (optional)</b> : <b>make install</b> copies the libraries of Scheme+ (Scheme-PLUS.sld , Scheme-PLUS/)
and the readers (SRFI-105/ , SRFI-110/) into the directory of the libraries of the user of Gambit , ~~userlib (by
default ~/.gambit_userlib ; <code>make install USERLIB=/other/directory</code>) , and compiles them there (about 2
minutes). Gambit searches this directory by default : the programs then run without the option -:~~userlib :</p>
<pre>
gsi program.scm
gsc program.scm
gsi program.o1
</pre>
<p>Run <b>make install</b> again after an update of the directory of Scheme+ for Gambit : only the libraries changed (and
the ones that come after them) are compiled again ; an older copy in ~~userlib would be used instead of the new
libraries. <b>make uninstall</b> removes them from ~~userlib (only the files of Scheme+). The parsers
curly-infix2prefix4gambit and sweet-infix2prefix4gambit stay in the directory of Scheme+ for Gambit.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4gambit</b> , then run by gsi , or compiled by gsc :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4gambit program+.scm &gt; program.scm
gsi -:~~userlib=&lt;dir&gt; program.scm
gsc -:~~userlib=&lt;dir&gt; program.scm
gsi -:~~userlib=&lt;dir&gt; program.o1
</pre>
<p>A program begins with <code>(import (gambit) (Scheme-PLUS))</code>. The options of the parser : <b>--verbose</b> ,
<b>--help</b>. The comments are not copied into the converted file. The parser gives the same code as the parser of
Racket (curly-infix2prefix4racket.rkt) , checked on the 46 programs of Scheme+ in curly infix of its tests , and on
their 21 programs with the type annotation , before the final pass of Gambit :</p>
<ul>
<li><b>the imports</b> : the names given again by (Scheme-PLUS) (define , if , do , when , unless , break , declare ,
let-values , the fl and fx operations ...) are excluded from (gambit) : <code>(import (except (gambit) define do if ...)
(Scheme-PLUS))</code> , and the names that the program overloads too ;</li>
<li><b>the bodies</b> : an expression before a definition , in a body of procedure , is made a definition
(<code>(define scheme+-dummy-1 (begin expr #f))</code>) : Gambit evaluates the definitions of a body before its
expressions.</li>
</ul>
<p>Example :</p>
<pre>
(import (gambit) (Scheme-PLUS))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>The warnings of a compiled program</b> : gsi writes lines <code>*** WARNING -- Variable "..." used in module
"program" is undefined</code> when it loads a compiled program (.o1). They name internal procedures of the libraries of
Scheme+ that the program does not call : they are harmless (the Makefiles of the tests and of the examples remove
them).</p>
<p><b>A long computation</b> runs faster as a standalone executable (gsc -exe) than as a .o1 loaded by gsi : gsi keeps
in memory the libraries , the expander and the compiler , and the garbage collector works on all of them. The rule
retro-exe of <a href="examples/Makefile">examples/Makefile</a> builds one : gsc -exe compiles all the libraries of Scheme+
to C , in a copy of Scheme+ without its compiled files , with the program (<code>gsc -:~~userlib=&lt;copy&gt; -o prog
-exe -nopreload . &lt;the libraries&gt; program</code> , the list of the libraries in
examples/benchmarks/modules.txt).</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum
, v[i] of a vector ... into the operations of Gambit on flonums and fixnums (fl+ fl* fl- fl/ flsqrt flexp ... , fx+ fx*
fxquotient fxmodulo ...). A wrong type is an error of Gambit , as in Racket (an exact 3 given for a flonum : « (Argument 1) FLONUM
expected »). For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x)
  (fl+ 1. (fl* x (fl+ 2. (fl* x 3.)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>. The test <code>tests/test-loops+.scm</code> (29 checks).</p>
<p>The gain of the annotation depends on the declarations of Gambit. In the safe mode of Gambit (the default , the
types of the arguments checked) the generic operations are already fast on flonums and fixnums , and the gain is small ;
with <code>(not safe)</code> the fl and fx operations are compiled without checks. The declarations of Gambit are written
<b>##declare</b> in a program of Scheme+ (declare is the one of Scheme+ , that declares variables) , after the import :
</p>
<pre>
(##declare (standard-bindings) (extended-bindings) (not safe))
</pre>
<p>The times of the benchmarks of Scheme+ (examples/benchmarks , translated from Scheme+ for Racket ,
<b>examples/benchmarks/run-benchmarks.sh</b>) , compiled in one standalone executable , in ms (the median of 7 cpu
times , on one performance core) , without the annotation and with it (prefix source / infix source) :</p>
<table>
<tr><th>declarations</th><th></th><th>flonums</th><th>product of matrices</th><th>fixnums (Syracuse)</th><th>trapezoids</th></tr>
<tr><td rowspan="3">standard-bindings , extended-bindings (safe)</td><td>Scheme (without Scheme+)</td><td>455</td><td>1576</td><td>354</td><td>226</td></tr>
<tr><td>Scheme+ without the annotation</td><td>462 / 494</td><td>1594 / 1917</td><td>356 / 1651</td><td>230 / 257</td></tr>
<tr><td>Scheme+ with the annotation</td><td>456 / 589</td><td>1562 / 1655</td><td>367 / 479</td><td>219 / 244</td></tr>
<tr><td rowspan="3">and (not safe)</td><td>Scheme (without Scheme+)</td><td>470</td><td>1547</td><td>374</td><td>235</td></tr>
<tr><td>Scheme+ without the annotation</td><td>477 / 506</td><td>1554 / 1822</td><td>367 / 1605</td><td>239 / 258</td></tr>
<tr><td>Scheme+ with the annotation</td><td>141 / 175</td><td>866 / 868</td><td>312 / 363</td><td>116 / 127</td></tr>
</table>
<p>In the safe mode the annotation gains little on the prefix source ; with (not safe) it is 1.2 to 3.4 times faster. In
the unsafe mode an argument of a wrong type is no longer an error : the result is undefined. All the versions give the
same results. Scheme+ written in prefix without the annotation runs as fast as Scheme. Written in infix , with the loops
for and while of Scheme+ , it is a little slower , and on the integers more than 4 times slower without the annotation.</p>
<p><b>Speed : the garbage collector of Gambit.</b> Gambit starts with a small heap , and a program that allocates many
floats , vectors or closures can spend a part of its time in the garbage collector. A larger heap at the start (here 400
MB) , with the environment variable GAMBOPT or with the option -: of the program , can make it faster without any change
in the program :</p>
<pre>
GAMBOPT=min-heap=400M ./program
./program -:min-heap=400M
</pre>
<p>The back propagation (<b>make retro-exe</b> in examples/ , its network SINE with 50000 iterations) takes 17.5 s instead
of 21.3 s (the mean of 6 runs) , with the same results.</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Gambit : SRFI-110/kernel.sld) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4gambit , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4gambit program-sweet+.scm &gt; program.scm
</pre>
<p>Example :</p>
<pre>
import (gambit) (Scheme-PLUS)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the
import. An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a
line changes the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of
SRFI 105 , <code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of
Gambit. The parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated
ones , with the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the
other ones with curly-infix2prefix4gambit.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound.</li>
<li><b>The keywords</b> are written <b>#:name</b> , as in Racket : the parser writes them name: , the keywords of Gambit
(in Scheme+ , x: is a symbol : =: and +: are operators of Scheme+). The parameters #!optional , #!rest and #!key of
Gambit are kept :
<pre>
(define (point #!key (x 0) (y 0))
  (list x y))

(display (point #:y 5))
</pre>
displays <code>(0 5)</code>.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of Gambit and of
(Scheme-PLUS).</li>
<li>The overloaded operator gets its original from the current binding of its name , from Gambit for a name of Gambit ,
or from a library given by its name : <code>(overload-operator * (gambit) multiply-matrix-matrix (matrix?
matrix?))</code>. A library that overloads an operator excludes it from its imports and exports it (see
<a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a>) ; in a program , the first overload
of a name defines it in a namespace of the file : the other libraries keep the procedure of Gambit.</li>
<li>Gambit has no format : (Scheme-PLUS gambit-compat) gives the format of Racket and Guile (~a ~s ~% ...) ,
<code>(import (only (Scheme-PLUS gambit-compat) format))</code>.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) ,
that the square brackets read , are given by (Scheme-PLUS).</li>
<li>Gambit writes the flonums without the final 0 : <code>7.</code> , <code>.5</code> (Racket : 7.0 , 0.5).</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3>Rules of Gambit</h3>
<ul>
<li>A program can not use quasisyntax (#`) , quote-syntax nor let-syntax ; datum-&gt;syntax needs a syntax object as its
first argument (not #f).</li>
<li><b>A compiled program</b> that assigns a name never defined creates a global variable ; gsi stops with « Unbound
variable » , as Guile.</li>
<li><code>(log -0.)</code> of the generic log is the complex <code>-inf.0+3.141592653589793i</code> (Racket and Guile :
-inf.0) ; the annotated code (fllog) gives the result of Racket. <code>(exp 0)</code> is the exact 1 , as in Racket.</li>
<li>Some defects of Gambit 4.9.8 are avoided by the libraries of Scheme+ : the compiled let-values (Scheme+ gives its own
let-values , let*-values and define-values) , the order of the definitions of a body (the final pass of the parser).</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> (or tests/run-tests.sh) converts and runs by gsi the tests of Scheme+ for Guile , translated for
Gambit , tests/test-return+.scm (return and return-rec written in the template of another macro) ,
tests/test-defun+.scm (defun , the old name of def , with return) , tests/test-gambit+.scm (for-each-in on lists ,
#!optional , #!rest , #!key) , the test written in sweet-expressions tests/sweet-expressions-sweet+.scm (converted by
sweet-infix2prefix4gambit) , then the test suite of the sweet-expression reader of the
<a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/run-sweet-testsuite.scm ,
455 tests : in the strict SRFI 105 mode all pass ; one more test is not run , its expected result is not readable by
the read of Gambit ; in the mode of Scheme+ 448 pass , the 7 others are the curly brackets read as infix with
precedence , as in Guile , Kawa , CHICKEN and Chez Scheme) ; <b>make test-compiled</b> (tests/run-tests.sh --compiled)
compiles each converted test by gsc and loads it with gsi. Gambit has no SRFI 64 : the checks of rackunit are counted by
the library (tests rackunit) of tests/rackunit.sld , each failed check is displayed with its expected and actual values.
795 checks : 794 pass , the other one is the generic (log -0.) of Gambit (see above) ; compiled , 793 pass , one more is
the assignment of a name never defined (see above).</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted and compiled by <b>make</b> (the <a href="examples/Makefile">Makefile</a>
, the libraries of Scheme+ compiled in the parent directory) , or by <b>make examples</b> in the directory of Scheme+ for
Gambit : the converted files and the compiled programs and library are in output_files_directory/.</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b> (compiled) or <b>make sssdyna-script</b> (gsi).</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b> (compiled) or <b>make sweet-script</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gambit%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4gambit+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket (by the way of
Guile and Chez Scheme) , with the library <a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and ·
overloaded for the matrices , the square brackets of the matrices overloaded in the library and used by the program) and
the type annotation : the network is a record built by a procedure with named arguments
(<code>(make-ReseauRetroPropagation 'nc #(1 2 1) 'nbiter 5000 ...)</code>) , its methods are procedures , with a fixed
seed (SRFI 27) : the results are the same at each run. <b>make retro</b> (compiled) , <b>make retro-script</b> (gsi ,
about 10 times slower) or <b>make retro-exe</b> (a standalone executable , built in about one minute).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
