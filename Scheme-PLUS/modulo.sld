;; Translated from Scheme+ for Guile (modulo.scm) for Gambit.

;; Translated from Scheme+ for Racket (modulo.rkt) for Guile.



(define-library (Scheme-PLUS modulo)

  (export
	%
	orig-%)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin



  


  (define % modulo)
  (define orig-% modulo)
  




 ;  end library

  )) ; end define-library
