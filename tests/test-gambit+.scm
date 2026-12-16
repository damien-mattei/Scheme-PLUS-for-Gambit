;; test-gambit+.scm

;; Gambit version only : the checks of three faults of Scheme+ for Gambit found with the examples , and fixed.
;;   - for-each-in on a sequence that is not an in-range (a list , a call that returns a list) , and (def var) : in the
;;     translation of a syntax-case with fenders , a clause after a clause with a fender was lost when the pattern of the
;;     clause with the fender did not match ;
;;   - #!optional , #!rest and #!key in the parameters of a procedure : the readers of SRFI 105 and SRFI 110 skipped
;;     them (Racket , Guile : #!xyz is a directive) , they are now read as the objects of Gambit. A keyword is written
;;     #:name , as in Racket (the parser writes name: , the keyword of Gambit) : in Scheme+ name: is a symbol (=: and +:
;;     are operators of Scheme+).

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

(import (gambit) (Scheme-PLUS) (tests rackunit))

;; for-each-in on a list , on a call that returns a list , on a reversed list
(define (collect-list L)
  {acc <+ '()}
  (for-each-in (e L)
	       {acc <- (cons e acc)})
  (reverse acc))

(define (collect-vector v)
  {acc <+ '()}
  (for-each-in (e (vector->list v))
	       {acc <- (cons {e * 10} acc)})
  (reverse acc))

(define (collect-reversed L)
  {acc <+ '()}
  (for-each-in (e (reversed L))
	       {acc <- (cons e acc)})
  (reverse acc))

(check-equal? (collect-list '(1 2 3)) '(1 2 3))
(check-equal? (collect-vector #(1 2 3)) '(10 20 30))
(check-equal? (collect-reversed '(1 2 3)) '(3 2 1))

;; for-each-in on an in-range , as before
(define (sum-range n)
  {s <+ 0}
  (for-each-in (i (in-range n))
	       {s <- s + i})
  s)

(check-equal? (sum-range 5) 10)

;; (def var) : the variable is the empty list
(define (def-var)
  (def x)
  x)

(check-equal? (def-var) '())

;; #!optional , #!rest and #!key : the parameters of Gambit
(define (opt a #!optional (b 10))
  {a + b})

(check-equal? (opt 1) 11)
(check-equal? (opt 1 2) 3)

(define (rest a #!rest r)
  (cons a r))

(check-equal? (rest 1 2 3) '(1 2 3))

(define (key #!key (x 1) (y 2))
  (list x y))

(check-equal? (key) '(1 2))
(check-equal? (key #:y 5) '(1 5))
(check-equal? (key #:x 7 #:y 8) '(7 8))

;; with def and return
(def (key-return #!key (n 0))
  (when {n > 2} (return 'big))
  'small)

(check-equal? (key-return #:n 5) 'big)
(check-equal? (key-return) 'small)

(tests-report "test-gambit")
