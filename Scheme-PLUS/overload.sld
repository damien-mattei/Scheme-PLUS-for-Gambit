;; Translated from Scheme+ for Guile (overload.scm) for Gambit.

;; overload.scm

;; Guile Scheme version

;; Damien Mattei

;; This file is part of Scheme+

;; Copyright 2021-2026 Damien MATTEI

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


;; The overloading of operators and procedures , in Guile.
;;
;; The mechanism is the one of the previous versions of Scheme+ for Guile : the overloaded operator is a procedure
;; (a closure) that keeps the original operator , the program redefines the operator with it :
;;    (define + <the overloaded + , that falls back on the original +>)
;; There is no table indexed by the names of the operators and no definition introduced by a macro at the top level
;; (in Guile two expansions of a macro that introduce a top-level definition of the same name share one variable).
;; The overloads of an operator are kept with its closure : each overloaded operator has its own state (a record
;; found by the procedure itself , in a weak table).
;;
;; The interface is the one of Scheme+ for Racket (overload.rkt) :
;;   (overload-operator + (vector?) vector-append (vector? vector?)) ; 2 predicates : binary overload
;;   (overload-operator + string-append (string?))                   ; 1 predicate : n-ary overload
;;   (overload-unary-operator - vector-negate (vector?))              ; unary overload
;;   (overload-procedure length vector-length (vector?))             ; procedure : exact number of arguments
;;   (overload-operator proc (module name) funct (pred ...))         ; the original operator is taken from a module
;; The optional list of the return values ((vector?) above) is only read by the type annotation pass.
;; The first overload of a name defines the overloaded operator (its original is the current binding of the name ,
;; or the one of the given module) , the next ones add an overload.
;; A call tries , in order : the arithmetic operators (+ - * / · ×) with numbers only go straight to the original
;; operator ; the overloads with an exact number of arguments (binary , unary , procedures) , the most recent first ;
;; the n-ary overloads (all the arguments satisfy the predicate) ; for more than 2 arguments and an operator with
;; binary overloads , the left associativity : (op a b c) = (op (op a b) c) ; the original operator ; else an error.
;; The predicates must accept any value and answer #t or #f , never raise an error.
;;
;; The two steps macros of the old versions (define-overload-operator , overload-existing-operator ...) are kept for
;; compatibility.


(define-library (Scheme-PLUS overload)

  (export
	overload-operator
	overload-unary-operator
	overload-procedure
	require-overload-operator
	require-overload-unary-operator
	require-overload-procedure
	define-overload-operator
	define-overloaded-operator
	define-overload-existing-operator
	define-overload-existing-operator-annot
	overload-existing-operator
	define-overload-n-ary-associative-operator
	define-overload-existing-n-ary-associative-operator
	define-overload-existing-n-ary-associative-operator-annot
	overload-n-ary-operator
	overload-existing-n-ary-operator
	define-overload-procedure
	define-overload-existing-procedure
	overload-existing-procedure
	overload-function
	define-overload-n-arity-operator
	define-overload-existing-n-arity-operator
	overload-n-arity-operator
	overload-existing-n-arity-operator
	$ovrld-square-brackets-lst$
	overload-square-brackets
	require-overload-square-brackets
	find-getter-for-overloaded-square-brackets
	find-setter-for-overloaded-square-brackets
	overloaded?
	check-arguments
	overload-add!
	overloaded-procedure-of
	overload-current
	module-value)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin

(include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")



;; ---------- the state of an overloaded operator or procedure

(define-record-type <overloaded>
  (make-overloaded name kind original exact n-ary)
  overloaded-state?
  (name overloaded-name) ; the symbol , for the messages
  (kind overloaded-kind) ; operator or procedure
  (original overloaded-original) ; the original procedure , or #f for a new one
  (exact overloaded-exact set-overloaded-exact!) ; list of (funct . predicates) , exact number of arguments
  (n-ary overloaded-n-ary set-overloaded-n-ary!)) ; list of (funct . predicate) , any number of arguments

;; the overloaded procedure -> its state
(define states (make-weak-key-hash-table))

(define (overloaded? p) (and (procedure? p) (hashq-ref states p) #t))

;; the arithmetic operators keep a fast path for numbers
(define arithmetic-names '(+ - * / · ×))

;; (check-arguments (list number? string?) '(3 "a")) -> #t : as many arguments as predicates , each one satisfies its
;; predicate
(define (check-arguments pred-list args)
  (and (= (length pred-list) (length args))
       (every (lambda (pred arg) (pred arg)) pred-list args)))

;; create the overloaded procedure of name (a symbol) , with original (a procedure or #f)
(define (make-overloaded-procedure name kind original)
  (define state (make-overloaded name kind original '() '()))
  (define fast? (and original (eq? kind 'operator) (memq name arithmetic-names) #t))
  (define (overloaded . args)
    (cond
     ((and fast? (every number? args)) (apply original args))
     ((any (lambda (entry) (and (check-arguments (cdr entry) args) entry))
	   (overloaded-exact state))
      => (lambda (entry) (apply (car entry) args)))
     ((and (pair? args)
	   (any (lambda (entry) (and (every (cdr entry) args) entry))
		(overloaded-n-ary state)))
      => (lambda (entry) (apply (car entry) args)))
     ((and (eq? kind 'operator)
	   (> (length args) 2)
	   (pair? (overloaded-exact state)))
      ;; left associativity : (op a b c ...) = (op (op a b) c ...)
      (apply overloaded (cons (overloaded (first args) (second args)) (cddr args))))
     (original (apply original args))
     (else (error 'overload
		  (format #f "failed because procedure ~a can not be applied to arguments list ~a" name args)))))
  (hashq-set! states overloaded state)
  overloaded)

;; the overloaded procedure of name : current if it is already one , else a new one that falls back on current
;; (a procedure , or #f when the name was not bound)
(define (overloaded-procedure-of current name kind)
  (if (overloaded? current)
      current
      (make-overloaded-procedure name kind current)))

;; add an overload to the overloaded procedure of name , made from current if needed , and return it
;; kind of overload : exact (binary , unary , procedure) or n-ary
(define (overload-add! current name kind overload-kind funct preds)
  (define p (overloaded-procedure-of current name kind))
  (define state (hashq-ref states p))
  (case overload-kind
    ((exact) (set-overloaded-exact! state (cons (cons funct preds) (overloaded-exact state))))
    ((n-ary) (set-overloaded-n-ary! state (cons (cons funct (car preds)) (overloaded-n-ary state))))
    (else (error 'overload "unknown kind of overload" overload-kind)))
  p)


;; ---------- the original of the name , at run time (Gambit : no introspection of the modules)

;; the value of the global variable sym (its full name : the procedures of Gambit are in the empty namespace) , or #f
(define (global-value sym)
  (let ((v (##global-var-ref (##make-global-var sym))))
    (and (procedure? v) v)))

;; the procedure given under the name by the module : (gambit) , (scheme ...) , (srfi ...) , (guile) and (racket ...)
;; are the global variables of Gambit , another library (A B) is the variable A/B#name
(define (module-value module name)
  (global-value
   (if (memq (car module) '(gambit scheme srfi guile racket))
       name
       (string->symbol
	(string-append (call-with-output-string
			(lambda (port)
			  (display (car module) port)
			  (for-each (lambda (x) (display "/" port) (display x port)) (cdr module))))
		       "#"
		       (symbol->string name))))))

;; the original of an overloaded name : the procedure of the module when one is given , else the current value of the
;; name (thunk) , else the global variable of that name (the procedure of Gambit). In a body the name being defined
;; is not yet initialized (#!unbound , or #!void when compiled) ; out of a body , an unbound variable raises an error.
(define (overload-current thunk name module)
  (if module
      (module-value module name)
      (let ((v (with-exception-catcher (lambda (e) #f) thunk)))
	(if (procedure? v) v (global-value name)))))


;; ---------- the macros : the first overload of a name in a file defines it , the next ones change it (set! in a
;; definition of a temporary : in a body , an expression can not come before a definition)

(define-syntax overload-operator
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc funct preds)
       (overload-expansion stx #'proc #f 'operator (operator-overload-kind stx #'preds) #'funct #'preds))
      ((_ proc x funct preds)
       (overload-expansion stx #'proc (and (module-name? #'x) #'x) 'operator (operator-overload-kind stx #'preds)
			   #'funct #'preds))
      ((_ proc module-name (ret-val ...) funct preds)
       (overload-expansion stx #'proc #'module-name 'operator (operator-overload-kind stx #'preds) #'funct #'preds)))))

;; unary : one predicate , the type of the single argument
(define-syntax overload-unary-operator
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (define (check preds-stx)
      (if (not (= 1 (length (syntax->datum preds-stx))))
	  (syntax-violation 'overload-unary-operator "expected 1 predicate (the type of the single argument)"
			    stx preds-stx)))
    (syntax-case stx ()
      ((_ proc funct preds)
       (begin (check #'preds) (overload-expansion stx #'proc #f 'operator 'exact #'funct #'preds)))
      ((_ proc x funct preds)
       (begin (check #'preds)
	      (overload-expansion stx #'proc (and (module-name? #'x) #'x) 'operator 'exact #'funct #'preds)))
      ((_ proc module-name (ret-val ...) funct preds)
       (begin (check #'preds) (overload-expansion stx #'proc #'module-name 'operator 'exact #'funct #'preds))))))

;; a procedure : exact number of arguments , one predicate per argument
(define-syntax overload-procedure
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc funct preds)
       (overload-expansion stx #'proc #f 'procedure 'exact #'funct #'preds))
      ((_ proc x funct preds)
       (overload-expansion stx #'proc (and (module-name? #'x) #'x) 'procedure 'exact #'funct #'preds))
      ((_ proc module-name (ret-val ...) funct preds)
       (overload-expansion stx #'proc #'module-name 'procedure 'exact #'funct #'preds)))))

;; the overloads are done at run time : nothing to require at expansion time
(define-syntax require-overload-operator
  (syntax-rules () ((_ . args) (if #f #f))))

(define-syntax require-overload-unary-operator
  (syntax-rules () ((_ . args) (if #f #f))))

(define-syntax require-overload-procedure
  (syntax-rules () ((_ . args) (if #f #f))))


;; ---------- the macros of the old versions , in two steps : a definition , then the overloads

(define-syntax define-overload-operator ; a new binary operator
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #f 'operator)))))

(define-syntax define-overload-n-ary-associative-operator ; a new n-ary operator
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #f 'operator)))))

(define-syntax define-overloaded-operator ; an operator , existing or not
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #f 'operator))
      ((_ proc module-name) (definition-expansion stx #'proc #'module-name 'operator)))))

(define-syntax define-overload-existing-operator ; an existing operator (of Gambit by default)
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #'(gambit) 'operator))
      ((_ proc module-name) (definition-expansion stx #'proc #'module-name 'operator)))))

(define-syntax define-overload-existing-n-ary-associative-operator
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #'(gambit) 'operator))
      ((_ proc module-name) (definition-expansion stx #'proc #'module-name 'operator)))))

;; orig-proc : the original procedure , for the type annotation pass
(define-syntax define-overload-existing-operator-annot
  (syntax-rules ()
    ((_ proc orig-proc) (define-overload-existing-operator-annot proc orig-proc (gambit)))
    ((_ proc orig-proc module-name)
     (begin
       (define orig-proc (Scheme-PLUS/overload#module-value 'module-name 'proc))
       (define-overload-existing-operator proc module-name)))))

(define-syntax define-overload-existing-n-ary-associative-operator-annot
  (syntax-rules ()
    ((_ proc orig-proc) (define-overload-existing-n-ary-associative-operator-annot proc orig-proc (gambit)))
    ((_ proc orig-proc module-name)
     (begin
       (define orig-proc (Scheme-PLUS/overload#module-value 'module-name 'proc))
       (define-overload-existing-n-ary-associative-operator proc module-name)))))

(define-syntax overload-existing-operator ; binary : exact number of arguments
  (syntax-rules ()
    ((_ proc funct (pred ...)) (Scheme-PLUS/overload#overload-add! proc 'proc 'operator 'exact funct (list pred ...)))
    ((_ proc (ret-val ...) funct (pred ...)) (overload-existing-operator proc funct (pred ...)))))

(define-syntax overload-n-ary-operator ; n-ary : all the arguments satisfy the predicate
  (syntax-rules ()
    ((_ proc funct (pred ...)) (Scheme-PLUS/overload#overload-add! proc 'proc 'operator 'n-ary funct (list pred ...)))
    ((_ proc (ret-val ...) funct (pred ...)) (overload-n-ary-operator proc funct (pred ...)))))

(define-syntax overload-existing-n-ary-operator
  (syntax-rules ()
    ((_ proc funct (pred ...)) (Scheme-PLUS/overload#overload-add! proc 'proc 'operator 'n-ary funct (list pred ...)))
    ((_ proc (ret-val ...) funct (pred ...)) (overload-existing-n-ary-operator proc funct (pred ...)))))


;; ---------- the names of the previous versions of Scheme+ for Guile

(define-syntax define-overload-procedure ; a new procedure
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #f 'procedure)))))

(define-syntax define-overload-existing-procedure ; an existing procedure (of Gambit by default)
  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/overload.scm")
    (syntax-case stx ()
      ((_ proc) (definition-expansion stx #'proc #'(gambit) 'procedure))
      ((_ proc module-name) (definition-expansion stx #'proc #'module-name 'procedure)))))

(define-syntax overload-existing-procedure
  (syntax-rules ()
    ((_ proc funct (pred ...)) (Scheme-PLUS/overload#overload-add! proc 'proc 'procedure 'exact funct (list pred ...)))))

;; (overload-function (proc (arg pred) ...) body ...) : an overload written as a lambda
(define-syntax overload-function
  (syntax-rules ()
    ((_ (proc (arg pred) ...) body ...)
     (Scheme-PLUS/overload#overload-add! proc 'proc 'procedure 'exact (lambda (arg ...) body ...) (list pred ...)))))

(define-syntax define-overload-n-arity-operator
  (syntax-rules () ((_ . args) (define-overload-n-ary-associative-operator . args))))
(define-syntax define-overload-existing-n-arity-operator
  (syntax-rules () ((_ . args) (define-overload-existing-n-ary-associative-operator . args))))
(define-syntax overload-n-arity-operator
  (syntax-rules () ((_ . args) (overload-n-ary-operator . args))))
(define-syntax overload-existing-n-arity-operator
  (syntax-rules () ((_ . args) (overload-existing-n-ary-operator . args))))


;; ---------- the square brackets : T[i ...] for a type of the program (as in Scheme+ for Racket)

(define $ovrld-square-brackets-lst$ '()) ; list of ((pred ...) (getter . setter))

(define-syntax overload-square-brackets
  (syntax-rules ()
    ;; with the list of the return values of the getter , for the type annotation pass (ignored here) :
    ;; (overload-square-brackets (flonum?) matrix-vect-ref matrix-vect-set! (matrix-vect? number? number?))
    ((_ (ret-val ...) getter setter (pred-arg pred-arg1 ...))
     (overload-square-brackets getter setter (pred-arg pred-arg1 ...)))
    ((_ getter setter (pred-arg pred-arg1 ...)) ; getter setter and list of predicate to check the arguments
     (Scheme-PLUS/overload#modify-$ovrld-square-brackets-lst$ (list (list pred-arg pred-arg1 ...)
					       (cons getter setter))))))

(define-syntax require-overload-square-brackets
  (syntax-rules () ((_ . args) (if #f #f))))

(define (modify-$ovrld-square-brackets-lst$ arg)
  (set! $ovrld-square-brackets-lst$ (cons arg $ovrld-square-brackets-lst$)))

;; the (getter . setter) whose predicates match the arguments (the container and the indexes)
(define (find-getter-and-setter-for-overloaded-square-brackets args-lst)
  (or (any (lambda (pred-proc-list)
	     (and (check-arguments (car pred-proc-list) args-lst)
		  (cadr pred-proc-list)))
	   $ovrld-square-brackets-lst$)
      (error '$bracket-apply$
	     (format #f "no matching found in $ovrld-square-brackets-lst$ : failed with those arguments list ~a" args-lst))))

(define (find-getter-for-overloaded-square-brackets args-lst)
  (car (find-getter-and-setter-for-overloaded-square-brackets args-lst)))

(define (find-setter-for-overloaded-square-brackets args-lst)
  (cdr (find-getter-and-setter-for-overloaded-square-brackets args-lst)))

  )) ; end define-library
