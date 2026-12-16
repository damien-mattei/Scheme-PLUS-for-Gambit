;; Translated from Scheme+ for Guile (def.scm) for Gambit.

;; Translated from Scheme+ for Racket (def.rkt) for Guile.


;; This file is part of Scheme+

;; Copyright 2021-2025 Damien MATTEI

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





(define-library (Scheme-PLUS def)

  (export
	def
	return
	return-rec
	formals->list)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat)
	(Scheme-PLUS nfx)
	(Scheme-PLUS return))

  (begin



	

	
	  




;; Welcome to DrRacket, version 8.14 [cs].
;; Language: racket, with debugging; memory limit: 8192 MB.
;; > (require Scheme+/def)
;; > (def (foo) (display "hello") (newline) (return) (display "world") (newline))
;; > (foo)
;; hello
;; > (return)
;; return: can only be used inside def


;; scheme@(guile-user)> (def (foo) (when #t (return "hello") "bye"))
;; scheme@(guile-user)> (foo)
;;  "hello"

;; (def x)

;;(define return '()) ;; for debug of Typed Racket


;;(def (foo) (return 1 2 3))

;; (foo)
;; 1
;; 2
;; 3

;; list of the arguments from the formals of a procedure
;; (formals->list (a b)) -> (cons a (cons b '()))
;; (formals->list (a b . L)) -> (cons a (cons b L))
;; (formals->list L) -> L
(define-syntax formals->list

  (syntax-rules ()

    ((_ ()) '())
    ((_ (a . rest)) (cons a (formals->list rest)))
    ((_ r) r)))


;; the symbol sym is written in the datum d (the body of a def) : the call/cc of return and return-rec are made only
;; when they are used (a return produced by another macro of the body is not seen)
(begin
  (define (uses-symbol? sym d)
    (cond ((eq? d sym) #t)
	  ((pair? d) (or (uses-symbol? sym (car d))
			 (uses-symbol? sym (cdr d))))
	  ((vector? d) (uses-symbol? sym (vector->list d)))
	  (else #f))))


(define-syntax def

  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/def.scm")
    
      (let ((sc-in-1 stx)) (syntax-case sc-in-1 ()
 ((_ (var1 ...)) #'(begin (define var1 '()) ...))
 ((_ (<name> . <formals>) <body> <body>* ...) (if (let ((body (syntax->datum #'(<body> <body>* ...))))
	   (not (or (uses-symbol? 'return body)
		    (uses-symbol? 'return-rec body)))) #'(define (<name> . <formals>)
	     <body> <body>* ...) (syntax-case sc-in-1 ()
 ((_ (<name> . <formals>) <body> <body>* ...) (if (not (uses-symbol? 'return-rec (syntax->datum #'(<body> <body>* ...)))) #'(define (<name> . <formals>)
	     (call/cc
	      (lambda (ret-id)
		(let ((return ret-id))
<body> <body>* ...)))) (syntax-case sc-in-1 ()
 ((_ (<name> . <formals>) <body> <body>* ...)

	 #'(define (<name> . <formals>)

	     (call/cc

	      (lambda (ret-rec-id)
		;; In the body we adjust the 'return-rec' keyword so that calls
		;; to 'return-rec' are replaced with calls to the escape
		;; continuation.

		(let ((return-rec ret-rec-id))
(apply (letrec ((<name> (lambda <formals>

					   (call/cc

					    (lambda (ret-id)
					      ;; In the body we adjust the 'return' keyword so that calls
					      ;; to 'return' are replaced with calls to the escape
					      ;; continuation.
					      (let ((return ret-id))
<body> <body>* ...))))))
			  <name>)

			(formals->list <formals>)))))))
 ((_ var) #'(define var '()))
 ((_ var expr expr* ...) #'(define var ($nfx$-rec expr expr* ...)))
 ((_ . err) #'(error "Bad def form")))))
 ((_ (<name> . <formals>) <body> <body>* ...)

	 #'(define (<name> . <formals>)

	     (call/cc

	      (lambda (ret-rec-id)
		;; In the body we adjust the 'return-rec' keyword so that calls
		;; to 'return-rec' are replaced with calls to the escape
		;; continuation.

		(let ((return-rec ret-rec-id))
(apply (letrec ((<name> (lambda <formals>

					   (call/cc

					    (lambda (ret-id)
					      ;; In the body we adjust the 'return' keyword so that calls
					      ;; to 'return' are replaced with calls to the escape
					      ;; continuation.
					      (let ((return ret-id))
<body> <body>* ...))))))
			  <name>)

			(formals->list <formals>)))))))
 ((_ var) #'(define var '()))
 ((_ var expr expr* ...) #'(define var ($nfx$-rec expr expr* ...)))
 ((_ . err) #'(error "Bad def form")))))
 ((_ (<name> . <formals>) <body> <body>* ...) (if (not (uses-symbol? 'return-rec (syntax->datum #'(<body> <body>* ...)))) #'(define (<name> . <formals>)
	     (call/cc
	      (lambda (ret-id)
		(let ((return ret-id))
<body> <body>* ...)))) (syntax-case sc-in-1 ()
 ((_ (<name> . <formals>) <body> <body>* ...)

	 #'(define (<name> . <formals>)

	     (call/cc

	      (lambda (ret-rec-id)
		;; In the body we adjust the 'return-rec' keyword so that calls
		;; to 'return-rec' are replaced with calls to the escape
		;; continuation.

		(let ((return-rec ret-rec-id))
(apply (letrec ((<name> (lambda <formals>

					   (call/cc

					    (lambda (ret-id)
					      ;; In the body we adjust the 'return' keyword so that calls
					      ;; to 'return' are replaced with calls to the escape
					      ;; continuation.
					      (let ((return ret-id))
<body> <body>* ...))))))
			  <name>)

			(formals->list <formals>)))))))
 ((_ var) #'(define var '()))
 ((_ var expr expr* ...) #'(define var ($nfx$-rec expr expr* ...)))
 ((_ . err) #'(error "Bad def form")))))
 ((_ (<name> . <formals>) <body> <body>* ...)

	 #'(define (<name> . <formals>)

	     (call/cc

	      (lambda (ret-rec-id)
		;; In the body we adjust the 'return-rec' keyword so that calls
		;; to 'return-rec' are replaced with calls to the escape
		;; continuation.

		(let ((return-rec ret-rec-id))
(apply (letrec ((<name> (lambda <formals>

					   (call/cc

					    (lambda (ret-id)
					      ;; In the body we adjust the 'return' keyword so that calls
					      ;; to 'return' are replaced with calls to the escape
					      ;; continuation.
					      (let ((return ret-id))
<body> <body>* ...))))))
			  <name>)

			(formals->list <formals>)))))))
 ((_ var) #'(define var '()))
 ((_ var expr expr* ...) #'(define var ($nfx$-rec expr expr* ...)))
 ((_ . err) #'(error "Bad def form"))))))




;; (def t 3 * (+ 2 4) - 1)
;; t
;; 17


;; (def z (3 + 1) * (2 * (+ 2 1) - (sin 0.3)) + ((* 2 5) - 5))
;; z
;; 27.817919173354642


;; (def x 1 + 2 + 3)
;; x
;; 6


;; (def k 10.0 - 3.0 - 4.0 + 1 - 5.0 * 2.0 ** 3.0 / 7.0 ** 3.0)
;; k
;; 3.883381924198251


;; (def s 3 ² + 2 * 3 * 5 + 5 ²)
;; s
;; 64












 ; end module

  )) ; end define-library
