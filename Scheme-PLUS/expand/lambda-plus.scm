;; The procedures of the macros of (Scheme-PLUS lambda-plus) at expansion time (the eval-when blocks of lambda+.scm for Guile) : each
;; transformer of the library includes this file (Gambit sees no procedure of a library at expansion time).

(define (uses-symbol? sym d)
	    (cond ((eq? d sym) #t)
		  ((pair? d) (or (uses-symbol? sym (car d))
				 (uses-symbol? sym (cdr d))))
		  ((vector? d) (uses-symbol? sym (vector->list d)))
		  (else #f)))

