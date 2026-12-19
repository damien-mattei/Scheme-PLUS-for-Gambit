;; Translated from Scheme+ for Guile (parser-common.scm) for Gambit , then edited by hand (hand-edited.txt) :
;; known-binding? and skip-header without the modules and the regular expressions of Guile , the final pass of Gambit
;; (the imports , the names of the program , the bodies) , the writer of the converted code , no generic arithmetic of
;; Guile.

;; parser-common.scm

;; What the two parsers of Scheme+ for Gambit share : curly-infix2prefix4gambit.scm (SRFI 105 , curly infix) and
;; sweet-infix2prefix4gambit.scm (SRFI 110 , sweet-expressions) : the type annotation , the final pass of Gambit , the
;; check of the assignments , the header of the file , the writer of the converted code.

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


(define-library (SRFI-105 parser-common)

  (export
	annotate-or-remove-types
	check-assignments
	skip-header
	count-lines
	write-form)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat)
	;; Gambit : the macro init-annot-data of annot-plus writes := and $bracket-apply$ , expanded here (the macros of
	;; Gambit are not hygienic) : their libraries are imported , and those of the macros they expand to (if-defined ,
	;; return-values)
	(Scheme-PLUS assignment)
	(Scheme-PLUS bracket-apply)
	(Scheme-PLUS defvar)
	(except (Scheme-PLUS set-values-plus) set!-values-plus)
	;; Gambit : except , not only : the macro init-annot-data imported by only is lost by Gambit 4.9.8
	(except (SRFI-105 annot-plus) annot type-for-repl remove-expr annotation-active? annotation-marker? remove-annotation-markers))

  (begin

(define stderr (current-error-port))
(define stdout (current-output-port))

;; the tables of the type annotation , created by init-annot-data
(define ovrld-ht #f)
(define ovrld-ht-n-arity #f)
(define ovrld-ht-proc #f)
(define annot-ht-lst #f)


;; the type annotation when a pragma ANNOTATION-ON has been read in the file (annot-on-read? : get-annot-on-read of the
;; reader) , otherwise only the removal of the type forms and of the markers of the pragmas ; then the final pass of
;; Gambit , unless the environment variable SCHEME_PLUS_GAMBIT_NO_FINAL is set (the code of Racket , for the oracles)
;; Gambit : the flonum and fixnum operations written by the type annotation (fl+ , fx* ...) are kept (the generic
;; arithmetic of the parser of Guile is not used)
(define (annotate-or-remove-types forms-read annot-on-read?)
  (define forms (insert-top-level-markers-in-module forms-read))
  (define converted
    (cond ((null? forms) '()) ; only pragmas , no code
	  (annot-on-read?
	   (let* ((module-form? (and (null? (cdr forms)) ; the file is a single (module ...) form
				     (list? (car forms))
				     (not (null? (car forms)))
				     (eq? 'module (car (car forms)))))
		  (modul (if module-form?
			     (car forms)
			     `(module aschemeplusprogram gambit ,@forms)))) ; the annotation parser gets a module
	     (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
	     (let ((annotated (annot-and-loops modul ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
	       (if module-form?
		   (list annotated)
		   (cdddr annotated))))) ; remove the envelope : keep the forms of the file
	  (else
	   (remove-types-and-annotation-markers forms))))
  (if (getenv "SCHEME_PLUS_GAMBIT_NO_FINAL" #f)
      converted
      (gambit-final-pass (if annot-on-read? (direct-not-equal converted) converted))))

;; (fx≠ a b) and (fl≠ a b) , written by the type annotation , -> (not (fx= a b)) and (not (fl= a b)) , their definitions :
;; fx≠ and fl≠ are procedures of a library , that Gambit does not compile inline
(define (direct-not-equal x)
  (cond ((not (pair? x)) x)
	((memq (car x) '(quote quasiquote syntax quasisyntax)) x)
	((and (memq (car x) '(fx≠ fl≠)) (list? x) (= (length x) 3))
	 `(not (,(if (eq? (car x) 'fx≠) 'fx= 'fl=) ,@(direct-not-equal (cdr x)))))
	(else (cons (direct-not-equal (car x)) (direct-not-equal (cdr x))))))


;; ---------- the final pass of Gambit
;; What Gambit needs , and that Racket and Guile do not :
;; - the imports : a program (or a library) of Scheme+ imports (gambit) (or (scheme base) ...) and (Scheme-PLUS) , that
;;   both give define , if , do , when , unless , break ... : Gambit refuses two bindings of a name ("Duplicate import").
;;   The names given by the imports of Scheme+ are removed (except) from the other imports ;
;; - the names of a program : a program of Gambit has no namespace , its (define length ...) would replace the global
;;   length , used by Gambit and by the libraries of Scheme+ (and its (define in-range ...) the in-range of Scheme+).
;;   The names defined at the top of the program that an import gives are put in the namespace of the program ,
;;   (##namespace ("scheme-plus-program#" name ...)) after the imports. The overloaded names are not : the overload
;;   forms of Scheme+ put them in a namespace themselves ;
;; - the bodies : Gambit wants the definitions of a body before its expressions (Racket and Guile mix them) : an
;;   expression before a definition is written (define scheme+-dummy-N (begin expression #f)). The compiler of
;;   Gambit 4.9.8 does not keep the order of the definitions of a body (https://github.com/gambit/gambit/issues/1073) :
;;   after a scheme+-dummy-N , the value v of a definition (define y v) (or (<+ y v)) that is not a procedure is written
;;   (##first-argument v scheme+-dummy-N) , the same value , computed after the scheme+-dummy-N.

(define (gambit-final-pass forms)
  (if (and (= (length forms) 1) (library-form? (car forms)))
      (list (final-library (car forms)))
      (final-program forms)))

(define (library-form? f) ; (define-library name declaration ...)
  (and (list? f) (>= (length f) 2) (eq? (car f) 'define-library)))

(define (import-form? f) (and (list? f) (pair? f) (eq? (car f) 'import)))

(define (final-program forms)
  (let* ((sets (apply append (map cdr (filter import-form? forms))))
	 (rewrite-set (imports-rewriting sets))
	 (own (own-names sets forms))
	 (last-import (let loop ((fs forms) (i 0) (last -1))
			(cond ((null? fs) last)
			      ((import-form? (car fs)) (loop (cdr fs) (+ i 1) i))
			      (else (loop (cdr fs) (+ i 1) last)))))
	 (namespace (if (null? own) '() (list `(##namespace ("scheme-plus-program#" ,@own))))))
    (let loop ((fs forms) (i 0) (acc '()))
      (cond ((null? fs) (reverse acc))
	    ((import-form? (car fs))
	     (let ((f `(import ,@(map rewrite-set (cdr (car fs))))))
	       (loop (cdr fs) (+ i 1) (if (= i last-import) (append (reverse namespace) (cons f acc)) (cons f acc)))))
	    (else (loop (cdr fs) (+ i 1) (cons (walk-bodies (car fs)) acc)))))))

;; (define-library name (export ...) (import ...) (begin body ...) ...) : the imports rewritten , the bodies of the begin
;; walked (the top of a library is like the top of a program : the definitions and the expressions can be mixed)
(define (final-library lib)
  (let* ((decls (cddr lib))
	 (sets (apply append (map cdr (filter import-form? decls))))
	 (rewrite-set (imports-rewriting sets)))
    `(define-library ,(cadr lib)
       ,@(map (lambda (d)
		(cond ((import-form? d) `(import ,@(map rewrite-set (cdr d))))
		      ((and (pair? d) (eq? (car d) 'begin) (list? d)) `(begin ,@(map walk-bodies (cdr d))))
		      (else d)))
	      decls))))


;; ---------- the imports

;; the library of an import set
(define (import-set-library s)
  (if (and (pair? s) (memq (car s) '(only except rename prefix)) (pair? (cdr s)))
      (import-set-library (cadr s))
      s))

(define (scheme+-library? lib) (and (pair? lib) (eq? (car lib) 'Scheme-PLUS)))

;; the file of a library (a b c) : ~~userlib/a/b/c.sld , ~~userlib/a/b/c/c.sld , then the same in ~~lib ; #f when none
(define (library-file lib)
  (let* ((parts (map symbol->string lib))
	 (path (let loop ((ps parts)) (if (null? (cdr ps)) (car ps) (string-append (car ps) "/" (loop (cdr ps))))))
	 (last (car (last-pair parts)))
	 (candidates (apply append
			    (map (lambda (dir)
				   (list (string-append dir "/" path ".sld")
					 (string-append dir "/" path "/" last ".sld")))
				 (list (path-expand "~~userlib") (path-expand "~~lib"))))))
    (let loop ((cs candidates))
      (cond ((null? cs) #f)
	    ((file-exists? (car cs)) (car cs))
	    (else (loop (cdr cs)))))))

;; the names exported by a library , read in the export clauses of its file ; #f when no file is found
(define library-names-cache '())

(define (library-names lib)
  (cond ((assoc lib library-names-cache) => cdr)
	(else
	 (let* ((file (and (list? lib) (pair? lib) (every symbol? lib) (library-file lib)))
		(form (and file (with-exception-catcher (lambda (e) #f) (lambda () (call-with-input-file file read)))))
		(names (and form (pair? form) (eq? (car form) 'define-library) (list? form)
			    (apply append
				   (map (lambda (d)
					  (if (and (pair? d) (eq? (car d) 'export))
					      (apply append
						     (map (lambda (s)
							    (cond ((symbol? s) (list s))
								  ((and (pair? s) (eq? (car s) 'rename) (= (length s) 3)) (list (caddr s)))
								  (else '())))
							  (cdr d)))
					      '()))
					(cddr form))))))
	   (set! library-names-cache (cons (cons lib names) library-names-cache))
	   names))))

;; the names given by an import set , #f when unknown
(define (set-names s)
  (cond ((not (pair? s)) #f)
	((and (memq (car s) '(only except prefix rename)) (pair? (cdr s)))
	 (let ((inner (set-names (cadr s))))
	   (and inner
		(case (car s)
		  ((only) (filter (lambda (n) (memq n inner)) (cddr s)))
		  ((except) (filter (lambda (n) (not (memq n (cddr s)))) inner))
		  ((prefix) (map (lambda (n) (string->symbol (string-append (symbol->string (caddr s)) (symbol->string n))))
				 inner))
		  ((rename) (map (lambda (n) (let ((r (assq n (cddr s)))) (if r (cadr r) n))) inner))
		  (else inner)))))
	(else (library-names s))))

;; the rewriting of an import set : the names given by the import sets of Scheme+ are removed from the others
(define (imports-rewriting sets)
  (let* ((scheme+-sets (filter (lambda (s) (scheme+-library? (import-set-library s))) sets))
	 (scheme+-names (apply append (map (lambda (s) (or (set-names s) '())) scheme+-sets))))
    (lambda (s)
      (if (member s scheme+-sets)
	  s
	  (let ((drop (filter (lambda (n) (memq n scheme+-names)) (or (set-names s) '()))))
	    (cond ((null? drop) s)
		  ((and (pair? s) (eq? (car s) 'except)) `(except ,(cadr s) ,@(cddr s) ,@drop))
		  (else `(except ,s ,@drop))))))))

(define overload-forms
  '(overload-operator overload-unary-operator overload-procedure
    define-overloaded-operator define-overload-existing-operator define-overload-existing-n-ary-associative-operator
    define-overload-existing-procedure define-overload-existing-n-arity-operator
    define-overload-operator define-overload-n-ary-associative-operator define-overload-procedure
    define-overload-n-arity-operator
    define-overload-existing-operator-annot define-overload-existing-n-ary-associative-operator-annot))

(define (overload-form? f)
  (and (list? f) (pair? f) (pair? (cdr f)) (symbol? (cadr f)) (memq (car f) overload-forms) #t))

;; the names overloaded at the top of the forms (in their begin too)
(define (overloaded-names forms)
  (let loop ((fs forms) (names '()))
    (cond ((null? fs) names)
	  ((and (pair? (car fs)) (eq? (car (car fs)) 'begin) (list? (car fs)))
	   (loop (append (cdr (car fs)) (cdr fs)) names))
	  ((overload-form? (car fs)) (loop (cdr fs) (cons (cadr (car fs)) names)))
	  (else (loop (cdr fs) names)))))

;; the names defined at the top of the forms (in their begin too)
(define (top-defined-names forms)
  (define (formals-head x) ; (f a b) , ((f a) b) (curried define) -> f
    (if (pair? x) (formals-head (car x)) x))
  (define (symbols x) ; a name or a list of names (<+ (a b) e) , (define-values (a b . c) e)
    (cond ((symbol? x) (list x))
	  ((pair? x) (append (symbols (car x)) (symbols (cdr x))))
	  (else '())))
  (let loop ((fs forms) (names '()))
    (if (null? fs)
	names
	(let ((f (car fs)))
	  (cond ((not (and (pair? f) (list? f) (pair? (cdr f)))) (loop (cdr fs) names))
		((eq? (car f) 'begin) (loop (append (cdr f) (cdr fs)) names))
		((memq (car f) '(define def define+ defun <+ ⥆ :+ define-values))
		 (loop (cdr fs) (append (if (memq (car f) '(<+ ⥆ :+ define-values)) (symbols (cadr f)) (list (formals-head (cadr f))))
					names)))
		((eq? (car f) 'declare) (loop (cdr fs) (append (filter symbol? (cdr f)) names)))
		(else (loop (cdr fs) names)))))))

;; the names defined at the top of the program that an import set gives , not overloaded : they go in the namespace of
;; the program
(define (own-names sets forms)
  (let ((imported (apply append (map (lambda (s) (or (set-names s) '())) sets)))
	(overloaded (overloaded-names forms)))
    (let loop ((ns (reverse (top-defined-names forms))) (acc '()))
      (cond ((null? ns) (reverse acc))
	    ((and (symbol? (car ns)) (memq (car ns) imported) (not (memq (car ns) overloaded)) (not (memq (car ns) acc)))
	     (loop (cdr ns) (cons (car ns) acc)))
	    (else (loop (cdr ns) acc))))))


;; ---------- the bodies

(define dummy-counter 0)

(define (new-dummy)
  (set! dummy-counter (+ dummy-counter 1))
  (string->symbol (string-append "scheme+-dummy-" (number->string dummy-counter))))

(define definition-heads
  '(define define* define-values define-syntax define-record-type define-syntax-rule define+ def defun declare defvar
    <+ ⥆ :+ +> +: ⥅ overload-operator overload-unary-operator overload-procedure define-macro define-type
    define-structure))

(define (definition? f)
  (and (pair? f) (symbol? (car f))
       (or (memq (car f) definition-heads)
	   (let ((s (symbol->string (car f))))
	     (and (> (string-length s) 7) (string=? (substring s 0 7) "define-")))
	   (and (eq? (car f) 'begin) (list? f) (pair? (cdr f)) (every definition? (cdr f))))
       #t))

;; the value v of a definition (define y v) or (<+ y v) that is not a procedure , in a list , else #f
(define (variable-definition-value f)
  (and (list? f) (= (length f) 3) (memq (car f) '(define <+)) (symbol? (cadr f))
       (let ((v (caddr f)))
	 (and (not (and (pair? v) (memq (car v) '(lambda λ case-lambda))))
	      (list v)))))

;; the forms of a body : each expression before the last definition is put in a definition ; after it , the value of a
;; definition of a variable is computed after it (##first-argument)
(define (wrap-body forms)
  (let ((last (let loop ((fs forms) (i 0) (last -1))
		(cond ((null? fs) last)
		      ((definition? (car fs)) (loop (cdr fs) (+ i 1) i))
		      (else (loop (cdr fs) (+ i 1) last))))))
    (let loop ((fs forms) (i 0) (dummy #f) (acc '()))
      (cond ((null? fs) (reverse acc))
	    ((and (< i last) (not (definition? (car fs))))
	     (let ((d (new-dummy)))
	       (loop (cdr fs) (+ i 1) d (cons `(define ,d (begin ,(car fs) #f)) acc))))
	    ((and dummy (<= i last) (variable-definition-value (car fs)))
	     => (lambda (v)
		  (let ((f (car fs)))
		    (loop (cdr fs) (+ i 1) dummy
			  (cons `(,(car f) ,(cadr f) (##first-argument ,(car v) ,dummy)) acc)))))
	    (else (loop (cdr fs) (+ i 1) dummy (cons (car fs) acc)))))))

;; the forms not walked : data , macros (their templates)
(define not-walked '(quote quasiquote syntax quasisyntax syntax-rules syntax-case define-syntax let-syntax letrec-syntax
			   define-macro))

(define (list-head l k)
  (if (= k 0) '() (cons (car l) (list-head (cdr l) (- k 1)))))

;; (head x ... body ...) : the body from the index i
(define (with-body x i)
  (if (> (length x) i)
      (append (list-head x i) (wrap-body (list-tail x i)))
      x))

(define (clauses-bodies clauses) ; (test body ...) , (test => f) kept
  (map (lambda (c)
	 (if (and (list? c) (>= (length c) 2) (not (eq? (cadr c) '=>)))
	     (cons (car c) (wrap-body (cdr c)))
	     c))
       clauses))

(define (walk-bodies x)
  (cond ((not (pair? x)) x)
	((not (list? x)) x)
	((memq (car x) not-walked) x)
	(else
	 (let ((x (map walk-bodies x))
	       (h (car x)))
	   (cond ((not (symbol? h)) x)
		 ((and (memq h '(define define* def defun define+)) (>= (length x) 3) (pair? (cadr x))) (with-body x 2))
		 ((memq h '(lambda λ lambda+ lambda* when unless parameterize with-syntax
				   let* letrec letrec* let-values let*-values letrec-values while for for-each-in))
		  (with-body x 2))
		 ((eq? h 'let) (with-body x (if (and (>= (length x) 3) (symbol? (cadr x))) 3 2)))
		 ((memq h '($+> begin-def)) (with-body x 1))
		 ((eq? h 'case-lambda) (cons h (clauses-bodies (cdr x))))
		 ((memq h '(cond condx)) (cons h (clauses-bodies (cdr x))))
		 ((and (eq? h 'case) (>= (length x) 2)) (cons h (cons (cadr x) (clauses-bodies (cddr x)))))
		 ((and (eq? h 'guard) (>= (length x) 2) (pair? (cadr x)) (list? (cadr x)))
		  (with-body (cons h (cons (cons (car (cadr x)) (clauses-bodies (cdr (cadr x)))) (cddr x))) 2))
		 (else x))))))


;; ---------- the check of the assignments
;; In Gambit <- and := only assign (in Racket they define a name not yet bound) : an assignment to a name that is
;; defined nowhere in the program (nor in Gambit , nor in Scheme+) is reported on stderr , the definition is written
;; with <+ (or define , declare). The test is made on the whole file : a name bound anywhere in it (definition ,
;; parameter , variable of a let or a do ...) is accepted , and a variable of an imported library of the program can not
;; be known : it is a warning , the conversion is made.

(define assignment-operators-first '(<- ← := :=> <v ⇜)) ; (<- target ... expr)
(define assignment-operators-last '(-> → |=:| v> ⇝)) ; (-> expr target ...)

(define (formals->names f) ; the names of formal parameters , with (name default)
  (cond ((symbol? f) (list f))
	((pair? f) (append (formals->names (car f)) (formals->names (cdr f))))
	(else '())))

(define (bound-names forms)
  (define names (make-hash-table))
  (define (add! l) (for-each (lambda (n) (when (symbol? n) (hash-set! names n #t))) l))
  (define (bindings->names bs) ; ((x e) ...) or (((a b) e) ...)
    (if (list? bs)
	(apply append (map (lambda (b) (if (pair? b) (formals->names (car b)) (formals->names b))) bs))
	'()))
  (let walk ((x forms))
    (when (pair? x)
      (let ((head (car x)) (args (cdr x)))
	(when (and (symbol? head) (pair? args))
	  (case head
	    ((define define* define-values define-syntax define-public define-macro def defvar <+ ⥆ :+ declare
	      define-syntax-rule define-record-type define-inline)
	     (add! (formals->names (if (memq head '(declare)) args (car args)))))
	    ((+> |+:| ⥅) (add! (formals->names (cdr args))))
	    ((lambda lambda* λ lambda+ case-lambda)
	     (if (eq? head 'case-lambda)
		 (for-each (lambda (c) (when (pair? c) (add! (formals->names (car c))))) args)
		 (add! (formals->names (car args)))))
	    ((let let* letrec letrec* let-values let*-values letrec-values do)
	     (if (symbol? (car args)) ; named let
		 (begin (add! (list (car args)))
			(when (pair? (cdr args)) (add! (bindings->names (cadr args)))))
		 (add! (bindings->names (car args)))))
	    (else #f))))
      (walk (car x))
      (walk (cdr x))))
  names)

;; Gambit : a name exported by (gambit) or by (Scheme-PLUS) (read in the files of the libraries)
(define (known-binding? name)
  (or (memq name (or (library-names '(gambit)) '()))
      (memq name (or (library-names '(Scheme-PLUS)) '()))))

;; parser : the name of the parser , for the messages
(define (check-assignments forms parser)
  (define names (bound-names forms))
  (define reported (make-hash-table))
  (define (check! target form)
    (for-each (lambda (n)
		(when (and (symbol? n)
			   (not (hash-ref names n #f))
			   (not (known-binding? n))
			   (not (hash-ref reported n #f)))
		  (hash-set! reported n #t)
		  (display parser stderr)
		  (display " : warning : " stderr)
		  (write n stderr)
		  (display " is assigned but defined nowhere in the program , in : " stderr)
		  (write form stderr) (newline stderr)
		  (display "  (in Gambit <- and := only assign : define it with <+ , define or declare)" stderr)
		  (newline stderr)))
	      (cond ((symbol? target) (list target))
		    ((and (list? target) (pair? target) (not (eq? (car target) '$bracket-apply$))
			  (every symbol? target))
		     target) ; (a b ...) of values
		    (else '()))))
  (let walk ((x forms))
    (when (pair? x)
      (when (and (symbol? (car x)) (list? x) (>= (length x) 3))
	(cond ((memq (car x) assignment-operators-first)
	       (for-each (lambda (t) (check! t x)) (reverse (cdr (reverse (cdr x))))))
	      ((memq (car x) assignment-operators-last)
	       (for-each (lambda (t) (check! t x)) (cddr x)))))
      (unless (memq (car x) '(quote quasiquote syntax quasisyntax))
	(walk (car x))
	(walk (cdr x))))))


;; ---------- the header of the file
;; Spaces and comments ; the directives #!curly-infix , #lang reader SRFI-105 (or SRFI-110) , #reader SRFI-105 (or
;; SRFI-110) (a file written for Racket) skipped (as by curly-infix2prefix4racket.rkt of SRFI 105 and of SRFI 110) ; the
;; first line of a script of Racket (#!...racket...) kept as a comment ; the first line of a script of Gambit (#!
;; /usr/bin/env gsi) kept ; #!r6rs.
;; Gambit : without the regular expressions of Guile.
;; Returns two values : the text after the header , and #t when the directive #!r6rs has been read.
(define (skip-header text)
  (define n (string-length text))
  (define (at? i s)
    (let ((k (string-length s)))
      (and (<= (+ i k) n) (string=? (substring text i (+ i k)) s))))
  (define (line-end i) ; the index after the end of the line (its newline)
    (let loop ((j i))
      (cond ((= j n) n)
	    ((char=? (string-ref text j) #\newline) (+ j 1))
	    (else (loop (+ j 1))))))
  (define (blanks-to-eol? i) ; only blanks from i to the end of the line
    (let loop ((j i))
      (cond ((= j n) #t)
	    ((char=? (string-ref text j) #\newline) #t)
	    ((memv (string-ref text j) '(#\space #\tab)) (loop (+ j 1)))
	    (else #f))))
  (define (line-contains? i s) ; s in the line from i
    (let ((e (line-end i)) (k (string-length s)))
      (let loop ((j i))
	(cond ((> (+ j k) e) #f)
	      ((string=? (substring text j (+ j k)) s) #t)
	      (else (loop (+ j 1)))))))
  (define (directive? i) ; #!curly-infix , #!sweet ... followed by a blank , a newline or a ;
    (any (lambda (d)
	   (and (at? i d)
		(let ((j (+ i (string-length d))))
		  (and (< j n) (memv (string-ref text j) '(#\space #\tab #\newline #\;)) #t))))
	 '("#!curly-infix" "#!sweet" "#!no-sweet" "#!fold-case" "#!no-fold-case" "#!r6rs")))
  (let loop ((i 0) (r6rs? #f))
    (cond ((= i n) (values "" r6rs?))
	  ((char-whitespace? (string-ref text i)) (loop (+ i 1) r6rs?))
	  ((char=? (string-ref text i) #\;) (loop (line-end i) r6rs?))
	  ((and (at? i "#!curly-infix") (blanks-to-eol? (+ i 13))) (loop (line-end i) r6rs?))
	  ((or (at? i "#lang reader SRFI-105") (at? i "#lang reader SRFI-110")
	       (at? i "#reader SRFI-105") (at? i "#reader SRFI-110"))
	   (loop (line-end i) r6rs?))
	  ((and (at? i "#!") (not (directive? i)) (line-contains? i "racket")) ; a file written for Racket : kept as a comment
	   (display ";; " stdout)
	   (display (substring text i (line-end i)) stdout)
	   (loop (line-end i) r6rs?))
	  ((and (at? i "#!r6rs") (blanks-to-eol? (+ i 6)))
	   (display "Detected R6RS code: #!r6rs" stderr) (newline stderr) (newline stderr)
	   (loop (line-end i) #t))
	  ((and (at? i "#!") (not (directive? i)) (< (+ i 2) n) (memv (string-ref text (+ i 2)) '(#\space #\/)))
	   ;; the first line of a script of Gambit (#! /usr/bin/env gsi) : kept
	   (display (substring text i (line-end i)) stdout)
	   (loop (line-end i) r6rs?))
	  (else (values (substring text i n) r6rs?)))))


;; ---------- the writer of the converted code
;; The pretty-print of Gambit (pp) , with the code readable by Gambit and by Racket (the oracles compare it to the code
;; converted by Racket) :
;; - without the final pass (SCHEME_PLUS_GAMBIT_NO_FINAL , the code of Racket for the oracles) , a symbol with a bar (||
;;   of logiki) , that Gambit writes |\|\|| (Racket reads \ between bars as a character) , is written with backslashes ,
;;   \|\| (the reader of Gambit reads \ as the beginning of the infix syntax : the code for Gambit keeps |\|\||) ;
;; - the characters that Racket can not read by the name written by Gambit (#\alarm , #\escape , #\delete) are written
;;   #\xHH.
;; These atoms are replaced by marker symbols before pp , then the markers by their text.
(define (write-form form port)
  (define texts '()) ; (marker-name . text) ...
  (define (marker text)
    (let ((name (string-append "SCHEMEPLUSMARKER" (number->string (length texts)) "Z")))
      (set! texts (cons (cons name text) texts))
      (string->symbol name)))
  (define for-racket? (getenv "SCHEME_PLUS_GAMBIT_NO_FINAL" #f))
  (define (symbol-text s) ; #f when written as Gambit writes it
    (let ((name (symbol->string s)))
      (and for-racket?
	   (string-index name #\|)
	   (every (lambda (c) (or (char=? c #\|) (char-alphabetic? c) (char-numeric? c) (memv c '(#\- #\_ #\& #\+ #\*))))
		  (string->list name))
	   (apply string-append (map (lambda (c) (if (char=? c #\|) "\\|" (string c))) (string->list name))))))
  (define (mark x)
    (cond ((and (symbol? x) (symbol-text x)) => marker)
	  ((and (char? x) (memv x '(#\alarm #\escape #\delete)))
	   (marker (string-append "#\\x" (number->string (char->integer x) 16))))
	  ((pair? x) (cons (mark (car x)) (mark (cdr x))))
	  ((vector? x) (list->vector (map mark (vector->list x))))
	  (else x)))
  (let* ((marked (mark form))
	 (text (call-with-output-string (lambda (p) (pp marked p)))))
    (display (if (null? texts) text (replace-markers text texts)) port)))

;; the text with each marker replaced by its text (the markers end by Z : no one is the beginning of another)
(define (replace-markers text texts)
  (let ((out (open-output-string)) (n (string-length text)) (k (string-length "SCHEMEPLUSMARKER")))
    (let loop ((i 0))
      (cond ((= i n) (get-output-string out))
	    ((and (<= (+ i k) n) (string=? (substring text i (+ i k)) "SCHEMEPLUSMARKER"))
	     (let find-z ((j (+ i k)))
	       (if (char=? (string-ref text j) #\Z)
		   (let ((p (assoc (substring text i (+ j 1)) texts)))
		     (display (if p (cdr p) (substring text i (+ j 1))) out)
		     (loop (+ j 1)))
		   (find-z (+ j 1)))))
	    (else (write-char (string-ref text i) out) (loop (+ i 1)))))))


(define (count-lines s)
  (let loop ((i 0) (n 0))
    (cond ((= i (string-length s)) n)
	  ((char=? (string-ref s i) #\newline) (loop (+ i 1) (+ n 1)))
	  (else (loop (+ i 1) n)))))

  )) ; end define-library
