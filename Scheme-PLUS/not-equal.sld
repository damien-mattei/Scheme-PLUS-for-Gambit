;; Translated from Scheme+ for Guile (not-equal.scm) for Gambit.

;; Translated from Scheme+ for Racket (not-equal.rkt) for Guile.



(define-library (Scheme-PLUS not-equal)

  (export
	<>
	≠
	fx≠
	fl≠)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin



   ; or flonums

  


;; not equal operator for numbers

;; scheme@(guile-user)> (<> 1 2)
;; #t
;; scheme@(guile-user)> {1 <> 2}
;; #t
;; scheme@(guile-user)> {1 <> 1}
;; #f


(define (<> x y)
  (not (= x y)))

(define (≠ x y)
  (not (= x y)))

;; specialized versions of ≠ (and <>) for fixnums and flonums
(define (fx≠ x y)
  (not (fx= x y)))

(define (fl≠ x y)
  (not (fl= x y)))





 ; end library

  )) ; end define-library
