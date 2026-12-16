;; The procedures of the macros of (Scheme-PLUS for-next-step) at expansion time (the eval-when blocks of for-next-step.scm for Guile) : each
;; transformer of the library includes this file (Gambit sees no procedure of a library at expansion time).

(define (uses-symbol? sym d)
    (cond ((eq? d sym) #t)
	  ((pair? d) (or (uses-symbol? sym (car d))
			 (uses-symbol? sym (cdr d))))
	  ((vector? d) (uses-symbol? sym (vector->list d)))
	  (else #f)))

;; is id the in-range (or reversed) of Scheme+ ? Gambit : no hygiene and no introspection of the bindings (Guile used
;; syntax-local-binding and the modules) : the name is enough ; a program that defines its own in-range in a for-each-in
;; gets the in-range of Scheme+
(define (scheme+-range-binding? id name)
  (and (identifier? id)
       (eq? (syntax->datum id) name)))
