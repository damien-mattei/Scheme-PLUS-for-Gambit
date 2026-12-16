;; Translated from Scheme+ for Guile (return.scm) for Gambit.

;; Translated from Scheme+ for Racket (return.rkt) for Guile.

(define-library (Scheme-PLUS return)

  (export
	return
	return-rec)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin


	

	

#;(define err-string "can only be used inside def,def+,lambda+")
#;(define err-string "can only be used inside def") ; def+ and lambda-x are deprecated
(define err-string "can only be used inside def or lambda+")
	
(define (return-rec . args) (error "return-rec: can only be used inside def"))

(define (return . args) (error "return: can only be used inside def or lambda+"))

  )) ; end define-library
