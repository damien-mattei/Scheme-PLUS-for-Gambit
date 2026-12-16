;; rackunit.sld

;; Gambit version , written for Scheme+ for Gambit after (tests rackunit) of Scheme+ for Chez and for CHICKEN.

;; The checks of Racket (rackunit) used by the tests of Scheme+ , for Gambit. Guile runs them under SRFI 64 ; Gambit has
;; no SRFI 64 : the checks are counted here , each failed check is printed with its form , the expected value and the
;; actual one , and (tests-report name) prints the counts and exits with the number of failures as status (0 : all
;; passed). The library gives also what the tests of Guile take from Racket and SRFI 1 and that Gambit has not (struct ,
;; sqr , build-vector , reduce) ; Gambit has fold , last and receive.
;; Gambit : its macros are not hygienic , they expand in the program : the procedures their templates call are exported
;; too (check-result , rackunit-same? , rackunit-value).

;; Copyright 2026 Damien MATTEI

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

(define-library (tests rackunit)

  (export check-equal? check-not-equal? check-eq? check-eqv? check-true check-false check-not-false check-pred
	  check-= check-exn check-not-exn
	  exn:fail? exn:fail:contract? exn:fail:syntax? exn:fail:contract:divide-by-zero?
	  struct displayln void? sqr build-vector foldl reduce
	  check-result rackunit-same? rackunit-value tests-report)

  (import (gambit)
	  (only (Scheme-PLUS gambit-compat) foldl displayln void? reduce))

  (begin

    (define passes 0)
    (define fails 0)

    ;; (check-result ok? form expected actual) : count the check , print it when it failed
    (define (check-result ok? form expected actual)
      (if ok?
	  (set! passes (+ passes 1))
	  (begin
	    (set! fails (+ fails 1))
	    (display "FAIL : ") (write form) (newline)
	    (display "     expected : ") (write expected) (newline)
	    (display "     actual   : ") (write actual) (newline))))

    ;; the counts of the checks , and the exit with the number of failures as status
    (define (tests-report name)
      (display name) (display " : ") (display passes) (display " checks passed , ") (display fails) (display " failed")
      (newline)
      (exit (min fails 255)))

    ;; the equality of check-equal? : the equal? of Gambit compares the records field by field and a NaN is equal to a
    ;; NaN , as in Racket and Guile
    (define (rackunit-same? a b) (equal? a b))

    ;; the value of the expression of a check : an error is a failed check (as in SRFI 64)
    (define (rackunit-value thunk)
      (with-exception-catcher
       (lambda (e) (list 'error (if (error-object? e)
				    (cons (error-object-message e) (error-object-irritants e))
				    (call-with-output-string (lambda (p) (display-exception e p))))))
       thunk))

    (define-syntax check-equal?
      (syntax-rules ()
	((_ actual expected . message)
	 (let* ((a (rackunit-value (lambda () actual))) (x expected))
	   (check-result (rackunit-same? a x) 'actual x a)))))

    (define-syntax check-not-equal?
      (syntax-rules ()
	((_ actual expected . message)
	 (let* ((a (rackunit-value (lambda () actual))) (x expected))
	   (check-result (not (rackunit-same? a x)) 'actual (list 'not x) a)))))

    (define-syntax check-eq?
      (syntax-rules ()
	((_ actual expected . message)
	 (let* ((a (rackunit-value (lambda () actual))) (x expected))
	   (check-result (eq? a x) 'actual x a)))))

    (define-syntax check-eqv?
      (syntax-rules ()
	((_ actual expected . message)
	 (let* ((a (rackunit-value (lambda () actual))) (x expected))
	   (check-result (eqv? a x) 'actual x a)))))

    (define-syntax check-true
      (syntax-rules ()
	((_ expr . message) (let ((a (rackunit-value (lambda () expr)))) (check-result (eq? a #t) 'expr #t a)))))

    (define-syntax check-false
      (syntax-rules ()
	((_ expr . message) (let ((a (rackunit-value (lambda () expr)))) (check-result (eq? a #f) 'expr #f a)))))

    (define-syntax check-not-false
      (syntax-rules ()
	((_ expr . message)
	 (let ((a (rackunit-value (lambda () expr))))
	   (check-result (and a (not (and (pair? a) (eq? (car a) 'error)))) 'expr 'true a)))))

    (define-syntax check-pred
      (syntax-rules ()
	((_ pred expr . message)
	 (let ((a (rackunit-value (lambda () expr)))) (check-result (pred a) '(pred expr) 'true a)))))

    (define-syntax check-=
      (syntax-rules ()
	((_ actual expected epsilon . message)
	 (let* ((a (rackunit-value (lambda () actual))) (x expected))
	   (check-result (and (number? a) (<= (abs (- a x)) epsilon)) 'actual x a)))))

    (define-syntax check-exn
      (syntax-rules ()
	((_ predicate thunk . message)
	 (check-result (with-exception-catcher (lambda (e) #t) (lambda () (thunk) #f)) '(thunk) 'an-error 'no-error))))

    (define-syntax check-not-exn
      (syntax-rules ()
	((_ thunk . message)
	 (check-result (with-exception-catcher (lambda (e) #f) (lambda () (thunk) #t)) '(thunk) 'no-error 'an-error))))

    (define (exn:fail? e) #t)
    (define (exn:fail:contract? e) #t)
    (define (exn:fail:syntax? e) #t)
    (define (exn:fail:contract:divide-by-zero? e) #t)

    ;; (struct name (field ...) option ...) of Racket : a record type struct:name , the constructor name , the predicate
    ;; name? and the accessors name-field ; the options (#:transparent) are ignored
    ;; (struct name (field ...) option ...) of Racket : a record type struct:name , the constructor name , the predicate
    ;; name? and the accessors name-field ; the options (#:transparent) are ignored
    ;; Gambit : define-macro (a transformer of a library has not with-syntax , and the syntax-case of Gambit does not
    ;; take a list of identifiers made by the transformer)
    (define-macro (struct name fields . options)
      (let ((n (symbol->string name)))
	`(define-record-type ,(string->symbol (string-append "struct:" n)) (,name ,@fields)
	   ,(string->symbol (string-append n "?"))
	   ,@(map (lambda (f) (list f (string->symbol (string-append n "-" (symbol->string f))))) fields))))

    (define (sqr x) (* x x))

    (define (build-vector n f)
      (let ((v (make-vector n)))
	(do ((i 0 (+ i 1))) ((= i n) v)
	  (vector-set! v i (f i)))))

    ))
