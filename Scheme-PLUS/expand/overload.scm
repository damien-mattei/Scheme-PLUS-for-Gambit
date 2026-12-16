;; The procedures of the macros of (Scheme-PLUS overload) at expansion time : each transformer of the library includes
;; this file (Gambit sees no procedure of a library at expansion time).
;; Gambit version : no introspection of the modules (Guile looked for the original of a name in the modules). The
;; original is taken at run time (overload-current). At expansion time , only the names already overloaded are kept ,
;; by file and by name , in a global variable of the expander : the first overload of a name in a file defines the
;; name , the next ones change it. In a body , the overloads of a name must be in one body only (a second body of the
;; same file would only change the name with set!).

;; the source file of the form being expanded , or #f
(define (form-file stx)
  (with-exception-catcher
   (lambda (e) #f)
   (lambda ()
     (let ((loc (and (##source? stx) (##source-locat stx))))
       (and loc (##container->path (##locat-container loc)))))))

;; notes that the name of id is overloaded in the file of the form stx ; answers #t when it was already
(define (already-overloaded! stx id)
  (let* ((var (##make-global-var 'Scheme-PLUS/overload-expansion#overloaded-names))
	 (names (let ((v (##global-var-ref var))) (if (pair? v) v '())))
	 (key (cons (form-file stx) (syntax->datum id))))
    (or (and (member key names) #t)
	(begin (##global-var-set! var (cons key names)) #f))))

;; a module name (gambit) , (Scheme-PLUS matrix) , (srfi 1) , and not a list of predicates for the return values
;; ((vector?)) : symbols not ending with ? , and integers
(define (module-name? stx)
  (let ((d (syntax->datum stx)))
    (and (pair? d)
	 (list? d)
	 (let loop ((l d))
	   (or (null? l)
	       (and (or (exact-integer? (car l))
			(and (symbol? (car l))
			     (let ((s (symbol->string (car l))))
			       (not (char=? (string-ref s (- (string-length s) 1)) #\?)))))
		    (loop (cdr l))))))))

;; the kind of overload of an operator : one predicate , n-ary (all the arguments of that type) ; two , binary
(define (operator-overload-kind stx preds-stx)
  (case (length (syntax->datum preds-stx))
    ((1) 'n-ary)
    ((2) 'exact)
    (else (syntax-violation 'overload-operator
			    "expected 1 predicate (n-ary overload : all arguments of that type) or 2 predicates (binary overload)"
			    stx preds-stx))))

;; the name of a temporary variable : interned (Gambit refuses an uninterned symbol , gensym , as a global variable
;; of a compiled file) , made unique by a counter of the expander
(define (temporary-name proc)
  (let* ((var (##make-global-var 'Scheme-PLUS/overload-expansion#counter))
	 (n (let ((v (##global-var-ref var))) (if (fixnum? v) (+ v 1) 1))))
    (##global-var-set! var n)
    (string->symbol (string-append "overload-temporary-" (symbol->string proc) "-" (number->string n)))))

;; the expression of the original of proc : its current value , or the procedure of the module
(define (current-expression proc module-stx)
  `(Scheme-PLUS/overload#overload-current (lambda () ,proc) ',proc ,(if module-stx `',(syntax->datum module-stx) #f)))

;; the first overload of proc in a file : its original is kept in a temporary , then proc is put in a namespace of the
;; file and defined there. Without the namespace , a program would define the global variable of Gambit (+ , length
;; ...) : the overloaded procedure would replace it for all the libraries , Scheme+ and Gambit included , and itself
;; (an overload of length , used by the overloaded procedures , would call itself for ever).
;; In a library (a file .sld) , no namespace of the file : the names defined by a library are already in its namespace
;; (LIBRARY#proc) , and the library exports the overloaded name under it.
(define (first-definition stx proc original-expr make)
  (let ((original (temporary-name proc))
	(file (form-file stx)))
    (if (library-file? file)
	`(begin
	   (define ,original ,original-expr)
	   (define ,proc ,(make original)))
	`(begin
	   (define ,original ,original-expr)
	   (##namespace (,(string-append "Scheme-PLUS-overloaded" (or file "") "#") ,proc))
	   (define ,proc ,(make original))))))

;; a file of a library : its name ends with .sld
(define (library-file? file)
  (and (string? file)
       (>= (string-length file) 4)
       (string=? (substring file (- (string-length file) 4) (string-length file)) ".sld")))

;; the first overload of proc in the file defines it , the next ones change it : (define temporary (begin (set! proc
;; ...) #f)) , a definition because in a body an expression can not come before a definition ; with a module given ,
;; always a definition
(define (define-or-change stx id module-stx make)
  (let ((proc (syntax->datum id)))
    (datum->syntax stx
		   (if (and (already-overloaded! stx id) (not module-stx))
		       `(define ,(temporary-name proc) (begin (set! ,proc ,(make proc)) #f))
		       (first-definition stx proc (current-expression proc module-stx) make)))))

(define (overload-expansion stx proc-stx module-stx kind overload-kind funct-stx preds-stx)
  (let ((preds (syntax->datum preds-stx)))
    (if (not (list? preds)) (syntax-violation 'overload "expected a list of predicates" stx preds-stx))
    (define-or-change stx proc-stx module-stx
      (lambda (current)
	`(Scheme-PLUS/overload#overload-add! ,current ',(syntax->datum proc-stx) ',kind ',overload-kind
					     ,(syntax->datum funct-stx) (list ,@preds))))))

(define (definition-expansion stx proc-stx module-stx kind)
  (define-or-change stx proc-stx module-stx
    (lambda (current)
      `(Scheme-PLUS/overload#overloaded-procedure-of ,current ',(syntax->datum proc-stx) ',kind))))
