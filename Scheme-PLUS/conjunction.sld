;; Translated from Scheme+ for Guile (conjunction.scm) for Gambit.

;; Translated from Scheme+ for Racket (conjunction.rkt) for Guile.

(define-library (Scheme-PLUS conjunction)

  (export
	&&)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin


	

	(define (&& f . r)
	     
	   (cond ((null? r) f)
		 (f (apply && r))
		 (else #f)))
	



 ;  end library

  )) ; end define-library
