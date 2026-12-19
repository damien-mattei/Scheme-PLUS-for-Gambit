(import (gambit) (Scheme-PLUS) (Scheme-PLUS array) (tests rackunit))

;; Gambit version only : the operators written in the macros of Scheme+ keep their meaning of Gambit in a program that
;; overloads them. The macros of Gambit are not hygienic : the + of the template of for-each-in was the overloaded + of
;; the program. An overloaded + , - , * or / keeps its value for the numbers (a slow call at each turn) , but not a
;; comparison : the ones below are false for the numbers , a macro that uses one of them gives a false result.

(define (false-value a b) 1000)
(define (false-test a b) #f)

(overload-operator + false-value (number? number?))
(overload-operator - false-value (number? number?))
(overload-operator < false-test (number? number?))
(overload-operator > false-test (number? number?))
(overload-operator >= false-test (number? number?))
(overload-operator = false-test (number? number?))

(define (collect-1 n) (define l '()) (for-each-in (i (in-range n)) (set! l (cons i l))) (reverse l))
(define (collect-2 a b) (define l '()) (for-each-in (i (in-range a b)) (set! l (cons i l))) (reverse l))
(define (collect-3 a b s) (define l '()) (for-each-in (i (in-range a b s)) (set! l (cons i l))) (reverse l))
(define (collect-reversed a b) (define l '()) (for-each-in (i (reversed (in-range a b))) (set! l (cons i l))) (reverse l))

;; the overloads are active in the program
(check-equal? (+ 1 2) 3) ; the fast path of the arithmetic operators
(check-equal? (< 1 2) #f)

(check-equal? (collect-1 4) '(0 1 2 3))
(check-equal? (collect-2 2 5) '(2 3 4))
(check-equal? (collect-3 0 10 3) '(0 3 6 9))
(check-equal? (collect-3 5 0 -2) '(5 3 1))
(check-equal? (collect-3 0. 1. .25) '(0. .25 .5 .75))
(check-equal? (collect-reversed 1 4) '(3 2 1))

;; the arguments of in-range are expressions of the program , computed before the loop
(define (collect-argument) (define c 0) (for-each-in (i (in-range 990 (+ 990 10))) (set! c (fx+ c 1))) c)
(check-equal? (collect-argument) 10)

(define x 5)
(incf x)
(check-equal? x 6)

(check-equal? (vector-length (make-array-2d 3 2 0)) 3)
(check-equal? (vector-ref (make-array-2d 3 2 7) 2) '#(7 7))

;; an argument of a wrong type is still an error
(check-equal? (with-exception-catcher (lambda (e) 'error) (lambda () (collect-1 'a))) 'error)
(check-equal? (with-exception-catcher (lambda (e) 'error) (lambda () (collect-3 0 5 'a))) 'error)

(tests-report "test-macros-operators")
