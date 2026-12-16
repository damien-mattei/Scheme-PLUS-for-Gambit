;; Translated from Scheme+ for Guile (little-greater-or-equal.scm) for Gambit.

;; Translated from Scheme+ for Racket (little-greater-or-equal.rkt) for Guile.



(define-library (Scheme-PLUS little-greater-or-equal)

  (export
	≤
	≥)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin



  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

  )) ; end define-library
