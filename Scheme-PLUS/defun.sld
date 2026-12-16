;; Translated from Scheme+ for Guile (defun.scm) for Gambit.

;; Translated from Scheme+ for Racket (defun.rkt) for Guile.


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


;; should only allow return, not return-rec for time optimisation


(define-library (Scheme-PLUS defun)

  (export
	defun
	return
	return-rec)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat)
	(Scheme-PLUS nfx)
	(Scheme-PLUS return))

  (begin



	

	
	  




;; Welcome to DrRacket, version 8.14 [cs].
;; Language: racket, with debugging; memory limit: 8192 MB.
;; > (require Scheme+/defun)
;; > (defun (foo) (display "hello") (newline) (return) (display "world") (newline))
;; > (foo)
;; hello
;; > (return)
;; return: can only be used inside defun


;; scheme@(guile-user)> (defun (foo) (when #t (return "hello") "bye"))
;; scheme@(guile-user)> (foo)
;;  "hello"

;; (defun x)

;;(define return '()) ;; for debug of Typed Racket


;;(defun (foo) (return 1 2 3))

;; (foo)
;; 1
;; 2
;; 3

(define-syntax defun

  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
    
      (syntax-case stx ()

	;; Gambit : the pattern (x ...) of Gambit 4.9.8 matches an improper list too , as (baz a . L) , and its template then
	;; crashes Gambit (R7RS : it must not match) ; a fender does not help (the define of the template of a clause with a
	;; fender defines nothing at the top level) : the clauses (var1 ...) and (<name> <arg> ...) of Guile are written with
	;; a dotted pattern , and the proper list is tested in the clause , as in def

	;; multiple definitions without values assigned
	;; (defun (x y z))
	;; TODO: remove? redundant with (declare x y z)
	((_ (var1 . more))
	 (if (list? (cadr (syntax->datum stx)))
	     (syntax-case #'(var1 . more) () ((var ...) #'(begin (define var '()) ...)))
	     #'(define (var1 . more) '()))) ; Guile : the clause (_ var) below

	((_ (<name> . <formals>) <body> <body>* ...)
	 (if (list? (syntax->datum #'<formals>))

	     ;; (defun (foo a b) ...)
	     #'(define (<name> . <formals>)
		 ((rec <name> (lambda <formals>
				  (call/cc

				   (lambda (ret-id) ;(#,ret-id)
				     ;; In the body we adjust the 'return' keyword so that calls
				     ;; to 'return' are replaced with calls to the escape
				     ;; continuation.
				     (let ((return ret-id))
<body>
				      <body>*
				      ...))))) . <formals>))

	     (syntax-case #'<formals> ()

	       ;; variadic arguments in list
	       ;; (defun (foo a . L) (when #t (return (cons a L))))
	       ;; (foo 1 2 3)
	       ;; '(1 2 3)
	       ((<arg> . L)
		#'(define (<name> <arg> . L)
		    (apply (rec <name> (lambda (<arg> . L)
					 (call/cc

				   (lambda (ret-id) ;(#,ret-id)
				     ;; In the body we adjust the 'return' keyword so that calls
				     ;; to 'return' are replaced with calls to the escape
				     ;; continuation.
				     (let ((return ret-id))
<body>
				      <body>*
				      ...)))))
			   (cons <arg> L))))

	       ;; (defun (foo . L) ...) : Guile : the clause (_ var expr expr-optional ...) below
	       (_ #'(define (<name> . <formals>) ($nfx$-rec <body> <body>* ...))))))

	;; single definition without a value assigned
	;; (defun x)
	((_ var) #'(define var '()))

	;; (defun s  3 ² + 2 * 3 * 5 + 5 ²)
	;; 64
	;; DEPRECATED (Scheme+ 18.0) : kept for the compatibility but no more documented nor improved , its infix parsing
	;; is done at expansion time ($nfx$-rec) and knows only the procedures of Racket : use (defun s {3 ² + 2 * 3 * 5 + 5 ²})
	((_ var expr expr-optional ...) #'(define var ($nfx$-rec expr expr-optional ...))) ; expr expr-optional ...))

	((_) #'(error "Bad defun form"))
	
	;; (def x 7)
	;;((_ var expr) #`(define var expr))

	;;((_ err ...) #`(syntax-error "Bad def form"))

	)))




;; (defun t 3 * (+ 2 4) - 1)
;; t
;; 17


;; (defun z (3 + 1) * (2 * (+ 2 1) - (sin 0.3)) + ((* 2 5) - 5))
;; z
;; 27.817919173354642


;; (defun x 1 + 2 + 3)
;; x
;; 6


;; (defun k 10.0 - 3.0 - 4.0 + 1 - 5.0 * 2.0 ** 3.0 / 7.0 ** 3.0)
;; k
;; 3.883381924198251


;; (defun s 3 ² + 2 * 3 * 5 + 5 ²)
;; s
;; 64












 ; end library

  )) ; end define-library
