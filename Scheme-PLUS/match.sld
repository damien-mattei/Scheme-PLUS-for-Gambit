;; match.sld
;; Gambit version (Gambit 4.9.8)
;; A pattern matcher for Scheme+ for Gambit : the subset of (ice-9 match) of Guile that Scheme+ uses (assignment) ,
;; written with define-macro and gensym : the macros of Gambit are not hygienic , and the portable matcher of Alex Shinn
;; relies on the hygiene (its temporaries would capture the variables of the program).
;;
;; (match expr (pattern body ...) ...) , the clauses tried in order , an error when none matches. A pattern is :
;;   _                     anything
;;   a symbol              anything , bound to the symbol in the body
;;   (? predicate pat ...) (predicate value) is true and the value matches each pat
;;   'datum , a literal    equal? to the value
;;   ()  (p1 . p2)  (p ...) the lists , proper or not

;; The expansion uses the core forms ##if , ##let and ##lambda : the macros of Gambit are not hygienic , the if of
;; Scheme+ (if-then-else) must not change it.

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


(define-library (Scheme-PLUS match)

  (export match)

  (import (gambit))

  (begin

    ;; the body of a macro sees no procedure of the library at expansion time : all the code is in it
    (define-macro (match expr . clauses)

      ;; the code that tests the value in the variable x against pat : k when it matches (the variables of pat bound) ,
      ;; else fail
      (define (compile pat x k fail)
	(cond ((eq? pat '_) k)
	      ((symbol? pat) `(##let ((,pat ,x)) ,k))
	      ((null? pat) `(##if (null? ,x) ,k ,fail))
	      ((and (pair? pat) (eq? (car pat) '?))
	       `(##if (,(cadr pat) ,x)
		    ,(let loop ((subs (cddr pat)))
		       (if (null? subs) k (compile (car subs) x (loop (cdr subs)) fail)))
		    ,fail))
	      ((and (pair? pat) (eq? (car pat) 'quote)) `(##if (equal? ,x ',(cadr pat)) ,k ,fail))
	      ((pair? pat)
	       (let ((a (gensym 'a)) (d (gensym 'd)))
		 `(##if (pair? ,x)
		      (##let ((,a (car ,x)) (,d (cdr ,x)))
			,(compile (car pat) a (compile (cdr pat) d k fail) fail))
		      ,fail)))
	      (else `(##if (equal? ,x ',pat) ,k ,fail))))

      (let ((v (gensym 'v)))
	`(##let ((,v ,expr))
	   ,(let loop ((cs clauses))
	      (if (null? cs)
		  `(error "match: no matching pattern" ,v)
		  (let ((fail (gensym 'fail)))
		    ;; the next clauses in a procedure : the code of a failure is a call , not a copy
		    `(##let ((,fail (##lambda () ,(loop (cdr cs)))))
		       ,(compile (car (car cs)) v `(##let () ,@(cdr (car cs))) `(,fail)))))))))

    )) ; end define-library
