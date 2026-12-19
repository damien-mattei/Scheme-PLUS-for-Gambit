;; Translated from Scheme+ for Guile (Scheme+.scm) for Gambit.

;; Translated from Scheme+ for Racket (Scheme+.rkt) for Guile.

;; This file is part of Scheme+

;; Copyright 2023-2025 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.

;; version 22.1

;; use: (import (Scheme-PLUS))

;; Gambit : without the deprecated libraries def+ , lambda-x and rec+ (Gambit refuses two imports of formals->list ,
;; defined by def and by def+) ; exports λ , define-syntax-rule , rec and the arrays of SRFI 25 (gambit-compat) ; exports
;; too the macros used by the templates of the exported macros (root-exports.rkt : the macros of Gambit are not
;; hygienic , they expand in the program , which must see them).


(define-library (Scheme-PLUS)

  (export
	λ
	define-syntax-rule
	;; Gambit : rec (gambit-compat) , written by the template of defun
	rec
	;; Gambit : let-values , let*-values and define-values of gambit-compat : the compiler of Gambit 4.9.8 does not
	;; compile the let-values of Gambit (fixed in the master branch of Gambit) , define-values is accepted in a body
	let-values
	let*-values
	define-values
	shape
	make-array
	array?
	array-rank
	array-start
	array-end
	array-ref
	array-set!
	def
	return
	return-rec
	define+
	lambda+
	defun
	<+
	+>
	⥆
	⥅
	:+
	|+:|
	declare
	$>
	$+>
	begin-def
	:
	$nfx$
	$bracket-apply$
	$bracket-apply-vector$
	$bracket-apply-string$
	$bracket-apply-vector-natural$
	$bracket-apply-vector-integer$
	$bracket-apply-string-natural$
	$bracket-apply-string-integer$
	$bracket-apply-hash-table$
	$bracket-apply-array$
	$bracket-apply-overloaded$
	<-
	->
	<-vector-vector*
	<-string-string*
	←
	→
	:=
	|=:|
	:=>
	<v
	v>
	⇜
	⇝
	for
	continue
	break
	for-basic
	for-next
	for-basic/break
	for-basic/break-cont
	for/break-cont
	for-each-in
	condx
	repeat
	<>
	≠
	fx≠
	fl≠
	≤
	≥
	**
	%
	<<
	>>
	&
	∣
	^
	·
	×
	~
	√
	∛
	&&
	∣∣
	int
	!
	overload-procedure
	require-overload-procedure
	define-overload-operator
	overload-operator
	define-overload-existing-operator
	define-overload-existing-operator-annot
	require-overload-operator
	overload-unary-operator
	require-overload-unary-operator
	define-overloaded-operator
	overload-existing-operator
	define-overload-n-ary-associative-operator
	overload-n-ary-operator
	define-overload-existing-n-ary-associative-operator
	define-overload-existing-n-ary-associative-operator-annot
	overload-existing-n-ary-operator
	overload-square-brackets
	require-overload-square-brackets
	find-getter-for-overloaded-square-brackets
	find-setter-for-overloaded-square-brackets
	!*prec-generic-infix-parser-runtime
	infix-operators-lst-for-parser
	declare-postfix-operator
	declare-prefix-operator
	declare-literal
	type
	orig-*
	orig--
	orig-·
	orig-×
	orig-/
	orig-**
	orig-expt
	orig-+
	orig-%
	orig-<
	orig->
	orig-<=
	orig->=
	orig-=
	orig-≠
	orig-<>
	flabs
	flmin
	flmax
	flsin
	flcos
	fltan
	flatan
	flexp
	flsqrt
	fllog
	flexpt
	flfloor
	flceiling
	flround
	fltruncate
	fl+
	fl-
	fl*
	fl/
	fl<
	fl>
	fl<=
	fl>=
	fl=
	fx+
	fx-
	fx*
	fxquotient
	fxmodulo
	fxnot
	fxremainder
	fxabs
	fxmin
	fxmax
	fx->fl
	fx<
	fx>
	fx<=
	fx>=
	fx=
	fl+/fx
	fx/fl+
	fl-/fx
	fx/fl-
	fl*/fx
	fx/fl*
	fl//fx
	fx/fl/
	flmin/fx
	fx/flmin
	fl</fx
	fx/fl<
	fl>/fx
	fx/fl>
	fl<=/fx
	fx/fl<=
	fl>=/fx
	fx/fl>=
	fl=/fx
	fx/fl=
	fl≠/fx
	fx/fl≠
	exact-flonum?
	generic-≠
	ANNOTATION-ON
	ANNOTATION-OFF
	LOOPS-ON
	LOOPS-OFF
	:print-type
	ℕ
	ℤ
	ℝ
	ℚ
	ℂ
	ℝ⁺
	ℤ*
	ℕ*
	||
	in-range
	reversed
	rest
	define-overload-procedure
	define-overload-existing-procedure
	overload-existing-procedure
	overload-function
	define-overload-n-arity-operator
	define-overload-existing-n-arity-operator
	overload-n-arity-operator
	overload-existing-n-arity-operator
	when
	unless
	define
	if
	do
	while
	assignment-argument-0
	define-or/and-set!-values
	set!-values-plus
	define-if-not-defined
	formals->list
	if-defined
	incf
	$nfx$-rec
	<+-chain
	<+-chain-values
	do-while
	repeat-until
	<v-chain)

  (import
	(except (gambit) break case cond declare define define-values do if let*-values let-values syntax->list unless when)
	(except (Scheme-PLUS gambit-compat) do)
	(Scheme-PLUS def)
	(Scheme-PLUS defvar)
	(Scheme-PLUS def-nfx)
	(Scheme-PLUS declare)
	(Scheme-PLUS block)
	(Scheme-PLUS return)
	(Scheme-PLUS lambda-plus)
	(Scheme-PLUS defun)
	(Scheme-PLUS slice)
	(Scheme-PLUS bracket-apply)
	(Scheme-PLUS assignment)
	(Scheme-PLUS nfx)
	(Scheme-PLUS if-then-else)
	(Scheme-PLUS for-next-step)
	(Scheme-PLUS condx)
	(Scheme-PLUS while-do)
	(Scheme-PLUS repeat-until)
	(Scheme-PLUS not-equal)
	(Scheme-PLUS exponentiation)
	(Scheme-PLUS bitwise)
	(Scheme-PLUS modulo)
	(Scheme-PLUS multiply)
	(Scheme-PLUS little-greater-or-equal)
	(Scheme-PLUS conjunction)
	(Scheme-PLUS disjunction)
	(Scheme-PLUS square-and-cubic-root)
	(Scheme-PLUS int)
	(Scheme-PLUS overload)
	(Scheme-PLUS infix-with-precedence-to-prefix)
	(Scheme-PLUS operators-list)
	(Scheme-PLUS factorial)
	;; Gambit : except , not only : a macro imported by only is lost by Gambit 4.9.8 (an unbound variable where it is used ,
	;; and in the macros that expand to it)
	(except (Scheme-PLUS parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(Scheme-PLUS type)
	(Scheme-PLUS flonum-fixnum)
	(rename (only (gambit) * - + / expt < > <= >= =) (* orig-*) (- orig--) (+ orig-+) (/ orig-/) (expt orig-expt) (< orig-<) (> orig->) (<= orig-<=) (>= orig->=) (= orig-=))
	(only (Scheme-PLUS range) in-range reversed)
	(only (Scheme-PLUS gambit-compat) rest)
	(except (Scheme-PLUS increment) add1)) ; Gambit : except , not only (the macro incf , used by for-next)

  (begin
 ; the do of Scheme+ (while-do) is exported

   ; the types nonzero-fixnum? and positive-fixnum? , reserved names


  

   ; end import



  ;; Gambit : orig-· , orig-× , orig-** , orig-≠ , orig-<> are defined here , not imported by (rename (only ...)) : in a
  ;; library that imports (Scheme-PLUS) with other libraries , as annot-plus , Gambit 4.9.8 lost the first name of
  ;; such a rename (· , ** , ≠ : unbound)
  (define orig-· ·)
  (define orig-× ×)
  (define orig-** **)
  (define orig-≠ ≠)
  (define orig-<> <>)

  ;; Guile : the version of Scheme+ (in Racket it is read in info.rkt)
  (define version "22.1")

  (define verbose #f) ; otherwise make garbage in curly-infix2prefix4racket
  
  (when verbose
    (newline)
    (display (string-append "Scheme+ v" version " by Damien Mattei.")) (newline)
    (newline))


  


;; Guile : the names of the previous versions of Scheme+ for Guile , kept for the programs written for them

(define || ∣∣) ; the procedure or (∣∣ is U+2223 , | is reserved in Racket)


;; when and unless with definitions allowed in the body : the ones of (Scheme+ racket-compat)



 ; end library


;; note: under Linux and on a PC (french) keyboard superscript characters
;; can be generated with the keystroke sequence: ^ n where n is  a number or sign
;; under MacOS the keystroke sequence is : Command Shift + n (you really need to type + key for superscript)

;; Using the text editor vim, one can produce subscripted and superscripted numbers by using the digraphs control-k-ns for subscription and control-k-nS for superscription, where n is an Arabic numeral.

  )) ; end define-library
