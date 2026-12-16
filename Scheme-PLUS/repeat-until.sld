;; Translated from Scheme+ for Guile (repeat-until.scm) for Gambit.

;; Translated from Scheme+ for Racket (repeat-until.rkt) for Guile.

; This file is part of Scheme+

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




(define-library (Scheme-PLUS repeat-until)

  (export
	repeat
	repeat-until)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat)
	(Scheme-PLUS nfx))

  (begin


	

  	


;; scheme@(guile-user)> (define i 5)
;; scheme@(guile-user)> (repeat (display i) (newline) (set! i (- i 1)) until (< i 0))
;; 5
;; 4
;; 3
;; 2
;; 1
;; 0

;; Gambit : no pattern with something after an ellipsis ((repeat b1 ... until pred)) : repeat-until gathers the body
;; until until ; the name of the loop is not loop (the macros of Gambit are not hygienic)
(define-syntax repeat
  (syntax-rules ()
    ((repeat b1 b2 ...) (repeat-until (b1) b2 ...))))

(define-syntax repeat-until
  (syntax-rules (until)
    ((_ (b ...) until pred) (let repeat-iteration () b ... (when (not pred) (repeat-iteration))))
    ((_ (b ...) x y ...) (repeat-until (b ... x) y ...))))
 ; end library

  )) ; end define-library
