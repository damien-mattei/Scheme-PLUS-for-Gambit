;; Translated from Scheme+ for Guile (factorial.scm) for Gambit.

;; Translated from Scheme+ for Racket (factorial.rkt) for Guile.

(define-library (Scheme-PLUS factorial)

  (export
	!)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin


  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

  )) ; end define-library
