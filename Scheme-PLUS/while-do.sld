;; Translated from Scheme+ for Guile (while-do.scm) for Gambit.

;; Translated from Scheme+ for Racket (while-do.rkt) for Guile.

;; This file is part of Scheme+

;; Copyright 2024 Damien MATTEI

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


(define-library (Scheme-PLUS while-do)

  (export
	while
	do
	do-while)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(except (Scheme-PLUS gambit-compat) do))

  (begin



  

   ;; backup original Scheme 'do'



;; warning: 'do is already part of R6RS (reserved keyword) 'while is not in R5RS,R6RS, R7RS-small

;; but 'do in Scheme has a painful syntax

;; syntax defined in this file are inspired from Pascal language, C , Java,Javascript

;; scheme@(guile-user)> (use-modules (Scheme+R6RS))
;; scheme@(guile-user)> (define i 0)
;; scheme@(guile-user)> (define do '())
;; scheme@(guile-user)> (while {i < 4}
;;                           do
;;                              (display i)
;;                              (newline)
;;                              {i <- {i + 1}})
;; 0
;; 1
;; 2
;; 3
;; $1 = #f

;; (while {i < 4}
;;    do
;;      (display i)
;;      (newline)
;;      {i <- {i + 1}})

;; (define-syntax while
;;   (syntax-rules (while do)
;;     ((_ pred do b1 ...)
;;      (let loop () (when pred b1 ... (loop))))))

;; bug: 1+ return #f with SRFI 105 reader of Racket

;; (do ((i 1 (1+ i))
;;      (p 3 (* 3 p)))
;;     ((> i 4)
;;      p)
;;   (format #t "3**~s is ~s\n" i p))
;; 3**1 is 3
;; 3**2 is 9
;; 3**3 is 27
;; 3**4 is 81
;; $1 = 243

;; scheme@(guile-user)> (do ((i 1 (1+ i))
;;      (p 3 (* 3 p)))
;;     ((> i 4)
;;      p)
;;   (set! p (+ p i)))
;; $1 = 417


;; with a definition inside only the new version works:
;; (do ((i 1 (+ 1 i))
;;      (p 3 (* 3 p)))
;;     ((> i 4)
;;      p)
;;   (define x 7)
;;   (set! p (+ p i x)))
;; $3 = 1257


;; 'do is redefined here only to allow 'define in body as allowed in Scheme+R6RS
;; ;; Gambit : the do of Scheme is the core form ##do (a renamed import would not be seen by the program that uses this
;; do) ; no pattern with something after an ellipsis ((do b1 ... while pred)) : do-while gathers the body until while
(define-syntax do
  (syntax-rules (while)
    ((do ((variable init step ...) ...) (test expr ...))
     (##do ((variable init step ...) ...) (test expr ...)))
    ((do ((variable init step ...) ...) (test expr ...) body ...)
     (##do ((variable init step ...) ...) (test expr ...) (let () body ... (void))))
    ((do b1 b2 ...) (do-while (b1) b2 ...))))

;; the name of the loop is not loop : the macros of Gambit are not hygienic , a loop of the body would be captured
(define-syntax do-while
  (syntax-rules (while)
    ((_ (b ...) while pred) (let do-while-iteration () b ... (when pred (do-while-iteration))))
    ((_ (b ...) x y ...) (do-while (b ... x) y ...))))

(define-syntax while
  (syntax-rules ()
    ((while condition body ...)
     (let while-iteration ()
       (when condition
	     body ...
	     (while-iteration))))))
 ; end library

  )) ; end define-library
