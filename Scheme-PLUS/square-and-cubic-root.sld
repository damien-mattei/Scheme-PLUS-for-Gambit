;; Translated from Scheme+ for Guile (square-and-cubic-root.scm) for Gambit.

;; Translated from Scheme+ for Racket (square-and-cubic-root.rkt) for Guile.

(define-library (Scheme-PLUS square-and-cubic-root)

  (export
	√
	∛)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin



  


  ;; (√ 2)
  ;; 1.4142135623730951
  (define √ sqrt)

  ;; (∛ 7)
  ;; 1.912931182772389
  (define ∛ (lambda (x) (expt x (/ 1 3))))

  )) ; end define-library
