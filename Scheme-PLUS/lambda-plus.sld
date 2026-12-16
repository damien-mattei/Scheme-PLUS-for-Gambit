;; Translated from Scheme+ for Guile (lambda+.scm) for Gambit.

;; Translated from Scheme+ for Racket (lambda+.rkt) for Guile.

;; lambda+ : a lambda with return. The infix is written as everywhere between { } and converted by the reader at the
;; reading (lambda-x , the lambda+ of before , converts also its body at the expansion with $nfx$-rec).

(define-library (Scheme-PLUS lambda-plus)

  (export
	lambda+)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat)
	(Scheme-PLUS return))

  (begin


	

	


	;; (define foo (lambda+ () 7))
	;; (foo)
	;; 7

	;; > (define foo (lambda+ () (return {3 * 5 + 2})
	;;                        'not_good))
	;; > (foo)
	;; 17

	;; the symbol sym is written in the datum d (the body of a lambda+) : the call/cc of return is made only when
	;; return is used (a return produced by another macro of the body is not seen)
	(begin
	  (define (uses-symbol? sym d)
	    (cond ((eq? d sym) #t)
		  ((pair? d) (or (uses-symbol? sym (car d))
				 (uses-symbol? sym (cdr d))))
		  ((vector? d) (uses-symbol? sym (vector->list d)))
		  (else #f))))

	(define-syntax lambda+
	  (lambda (stx)
 (include "~~userlib/Scheme-PLUS/expand/syntax-prelude.scm")
 (include "~~userlib/Scheme-PLUS/expand/lambda-plus.scm")
  	    (let ((sc-in-1 stx)) (syntax-case sc-in-1 ()
 ((_ <formals> <body> <body>* ...) (if (not (uses-symbol? 'return (syntax->datum #'(<body> <body>* ...)))) #'(lambda <formals> <body> <body>* ...) (syntax-case sc-in-1 ()
 ((_ <formals> <body> <body>* ...)

	       #'(lambda <formals>
		   (call/cc
		    (lambda (ret-id)
		      ;; In the body we adjust the 'return' keyword so that calls
		      ;; to 'return' are replaced with calls to the escape
		      ;; continuation.
		      (let ((return ret-id))
<body>
		       <body>*
		       ...))))))))
 ((_ <formals> <body> <body>* ...)

	       #'(lambda <formals>
		   (call/cc
		    (lambda (ret-id)
		      ;; In the body we adjust the 'return' keyword so that calls
		      ;; to 'return' are replaced with calls to the escape
		      ;; continuation.
		      (let ((return ret-id))
<body>
		       <body>*
		       ...)))))))))

	


 ; end module

  )) ; end define-library
