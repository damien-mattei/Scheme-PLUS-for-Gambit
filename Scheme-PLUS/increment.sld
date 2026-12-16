;; Translated from Scheme+ for Guile (increment.scm) for Gambit.

;; Translated from Scheme+ for Racket (increment.rkt) for Guile.



(define-library (Scheme-PLUS increment)

  (export
	incf
	add1)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(except (Scheme-PLUS gambit-compat) add1))

  (begin


  
    


;; increment variable
;; this is different than add1 in DrRacket
(define-syntax incf
  (syntax-rules ()
    ((_ x)   (begin (set! x (+ x 1))
		    x))))

(define-syntax add1
  (syntax-rules ()
    ((_ x)   (+ x 1))))




 ; end library

  )) ; end define-library
