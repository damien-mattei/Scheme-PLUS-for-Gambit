;; Translated from Scheme+ for Guile (int.scm) for Gambit.

;; Translated from Scheme+ for Racket (int.rkt) for Guile.

(define-library (Scheme-PLUS int)

  (export
	int)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin



  


;; (int -3.7)
;; -3
(define (int x)
  (inexact->exact (truncate x)))

  )) ; end define-library
