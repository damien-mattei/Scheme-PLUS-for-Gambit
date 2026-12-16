;; Translated from Scheme+ for Guile (def-nfx.scm) for Gambit.

;; Translated from Scheme+ for Racket (def-nfx.rkt) for Guile.

;; This file is part of Scheme+

;; Copyright 2021-2024 Damien MATTEI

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





(define-library (Scheme-PLUS def-nfx)

  (export
	define+
	define)

  (import
	(except (gambit) case cond define define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat)
	(Scheme-PLUS nfx))

  (begin


	;; DEPRECATED (Scheme+ 18.0) : the forms with an infix value , (define x a b c ...) and define+ , are kept for the
	;; compatibility with old programs but they are no more documented nor improved. Their infix parsing is done at
	;; expansion time ($nfx$-rec) and knows only the procedures of Racket , not those of the program.
	;; Use define with the curly brackets { } : (define x {3 * 5 + 2}) instead of (define x 3 * 5 + 2)


	

	


	;; TODO remove define

	;; > (define z  3 * 5 + 2)

	;; (define z 3 * 5 + 2)
	;; $nfx$-rec : parsed-args=(.#<syntax +> (.#<syntax *> .#<syntax 3> .#<syntax 5>) .#<syntax 2>)

	;; #<eof>
	;; > z

	;; z
	;; 17

	;;  (define x   - 3)
	;; x
	;; -3

	;; (define+ x (5 - 3) ⁴)
	;; 16

	;; (define x (5 - 3) ⁴)
	;; 16
	
;; Gambit : no pattern with something after an ellipsis ((name arg ... . rest-id)) : (name . formals) takes the
;; proper and the improper lists ; the define of Scheme is the core form ##define (a renamed import would not be seen
;; by the program that uses these macros)
(define-syntax define
  (syntax-rules ()
    ((define (name . formals) body ...)
     (##define (name . formals) body ...))
    ((define name arg1 arg2 arg3 ...)
     (##define name ($nfx$-rec arg1 arg2 arg3 ...)))  ; call the recursive version of infix/prefix parser of expressions
    ((define name arg1)
     (##define name arg1))
    ((define name)
     (##define name '()))))

(define-syntax define+
  (syntax-rules ()
    ((define+ (name . formals) body ...)
     (##define (name . formals) ($nfx$-rec body) ...))
    ((define+ name arg1 arg2 ...) (##define name ($nfx$-rec arg1 arg2 ...)))
    ((define+ name)
     (##define name '()))))

  )) ; end define-library
