;; Translated from Scheme+ for Guile (recursive-apply.scm) for Gambit.

;; Translated from Scheme+ for Racket (recursive-apply.rkt) for Guile.

(define-library (Scheme-PLUS recursive-apply)

  (export
	recursive-apply)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin



	

	;;(require Scheme+/atom)


	(define (recursive-apply L)

	  (cond ((not (list? L)) L) ;;((atom? L) L)
		;; now should be a list
		((null? L) L)
		((procedure? (car L)) ; something to evaluate
		 (apply (car L)
			(map recursive-apply (cdr L))))
		(else L))) ; a simple list of data
	



 ;  end library

  )) ; end define-library
