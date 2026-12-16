;; gambit-compat.sld
;; Gambit version (Gambit 4.9.8)
;; The libraries of Scheme+ for Gambit are translated from Scheme+ for Guile , itself translated from Scheme+ for
;; Racket. This library gives them the forms and procedures of racket/base , of Guile and of SRFI 1 , 13 and 69 they
;; use and that Gambit does not have , or has with another meaning (the racket-compat of Scheme+ for Guile) :
;;
;; - define-values in a body (Gambit accepts it only at the top level) ; let-values and let*-values (the compiler of
;;   Gambit 4.9.8 does not know them) ; when , unless , cond , case and do with
;;   internal definitions in their bodies (as in Racket and Guile : Gambit refuses a define in their bodies) ; written
;;   with define-macro and gensym : the macros of Gambit are not hygienic , a temporary of a macro must not capture a
;;   variable of the program ;
;; - format of Racket and of Guile (the directives ~a ~s ~v ~% ~n ~~) , printf , eprintf , fprintf , displayln of Racket ;
;; - the hash tables of Racket (make-hash , hash-ref with a default that can be a procedure , hash-set! ...) , of Guile
;;   (hashq-ref , hashq-set! , make-weak-key-hash-table) and of SRFI 69 (make-hash-table , hash-table? ,
;;   hash-table-ref ...) , on the tables of Gambit : hash-table? and hash? are true for all of them ;
;; - foldl , for/fold , andmap , ormap , list* , rest , empty , add1 , sub1 of Racket , and-map of Guile , and the
;;   procedures of SRFI 1 and 13 used by Scheme+ (append-map , delete-duplicates , find , map-in-order , span ,
;;   take-while , reduce , string-index , string-null?) ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) and raise-exception of Guile ;
;; - syntax? , syntax-e , syntax->list and raise-syntax-error of Racket , on the source objects of Gambit ;
;; - port-next-location , raise-read-error and raise-read-eof-error of Racket (the readers of Scheme+) ;
;; - procedure-name of Guile ;
;; - the arrays of SRFI 25 : shape , make-array , array? , array-rank , array-start , array-end , array-ref and
;;   array-set! , the indexes given one by one or in a vector , the value of array-set! after the indexes as in Racket ;
;; - λ , rec and define-syntax-rule.
;;
;; Gambit has already (not given here) : void , first ... fifth , last , any , every , fold , take , drop , filter ,
;; remove , delete , partition , count , iota , cons* , string-contains , string-prefix? , string-suffix? , the keywords
;; (string->keyword , keyword? , keyword->string) , arithmetic-shift , bitwise-and , bitwise-ior , bitwise-xor ,
;; bitwise-not , exact-integer? , force-output , list->u8vector , let-values , define-record-type , case-lambda , the
;; flonum and fixnum operations (fl+ , fx+ , fl< , fxquotient ...). Their fx operations check that the arguments and the
;; result are fixnums (the fx+ of Guile is the generic + ).

;; The macros of Gambit are not hygienic : their expansions use the core forms ##if , ##let , ##lambda , ##define ,
;; ##begin and ##letrec , and the full names of the procedures of this library (Scheme-PLUS/gambit-compat#name) , so that
;; the if of Scheme+ (if-then-else) or a variable of the program does not change them (when -> if -> cond -> if ...).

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


(define-library (Scheme-PLUS gambit-compat)

  (export when unless cond case do define-values let-values let*-values
	  add1 sub1 rest empty empty? void? bytes?
	  format printf eprintf fprintf displayln open-output-nowhere
	  make-hash hash? hash-ref hash-set! hash-keys hash-has-key?
	  hashq-ref hashq-set! make-weak-key-hash-table
	  make-hash-table hash-table? hash-table-ref hash-table-ref/default hash-table-set! hash-table-delete!
	  hash-table-exists? hash-table-update! hash-table-update!/default hash-table-walk hash-table->alist
	  hash-table-keys hash-table-values hash-table-count
	  foldl for/fold andmap ormap and-map list*
	  append-map delete-duplicates find map-in-order span take-while reduce
	  string-index string-null?
	  with-handlers call-with-handlers exn:fail? exn-message raise-exception
	  syntax? syntax-e syntax->list raise-syntax-error
	  port-next-location raise-read-error raise-read-eof-error
	  procedure-name
	  shape make-array array? array-rank array-start array-end array-ref array-set!
	  λ rec define-syntax-rule
	  ->fl fx->fl)

  (import (except (gambit) when unless cond case do define-values let-values let*-values syntax->list))

  (begin

    ;; ---------- when , unless , cond , case , do : internal definitions in the bodies

    (define-macro (when test . body)
      `(##if ,test (##let () ,@body)))

    (define-macro (unless test . body)
      `(##if ,test #f (##let () ,@body)))

    ;; the body of a macro sees no procedure of the library at expansion time : all the code is in it
    (define-macro (cond . clauses)
      (let loop ((cs clauses))
	(if (null? cs)
	    '(##if #f #f)
	    (let* ((c (car cs)) (test (car c)) (body (cdr c)))
	      (if (eq? test 'else)
		  `(##let () ,@body)
		  (if (null? body)
		      (let ((t (gensym 't)))
			`(##let ((,t ,test)) (##if ,t ,t ,(loop (cdr cs)))))
		      (if (eq? (car body) '=>)
			  (let ((t (gensym 't)))
			    `(##let ((,t ,test)) (##if ,t (,(cadr body) ,t) ,(loop (cdr cs)))))
			  `(##if ,test (##let () ,@body) ,(loop (cdr cs))))))))))

    (define-macro (case key . clauses)
      (let ((k (gensym 'key)))
	`(##let ((,k ,key))
	   ,(let loop ((cs clauses))
	      (if (null? cs)
		  '(##if #f #f)
		  (let* ((c (car cs)) (data (car c)) (body (cdr c))
			 (action (if (and (pair? body) (eq? (car body) '=>))
				     `(,(cadr body) ,k)
				     `(##let () ,@body))))
		    (if (eq? data 'else)
			action
			`(##if (memv ,k ',data) ,action ,(loop (cdr cs))))))))))

    (define-macro (do bindings test-and-result . commands)
      (let ((loop (gensym 'loop)))
	`(##let ,loop ,(map (lambda (b) (list (car b) (cadr b))) bindings)
	   (##if ,(car test-and-result)
	       ,(if (null? (cdr test-and-result)) '(##if #f #f) `(##let () ,@(cdr test-and-result)))
	       (##begin
		 ,@(if (null? commands) '() `((##let () ,@commands)))
		 (,loop ,@(map (lambda (b) (if (pair? (cddr b)) (caddr b) (car b))) bindings)))))))

    ;; define-values : Gambit accepts it only at the top level , not in a body ; here it is made of definitions , the
    ;; values kept in a vector ; the formals can be improper , (a b . rest) or rest. The vector is in a variable of an
    ;; interned name , define-values-temporary-N (N counted in the global variable
    ;; Scheme-PLUS/gambit-compat#define-values-counter) : a gensym defined at the top level of a compiled file gives
    ;; « invalid uninterned global variable »
    (define-macro (define-values formals expr)
      (let ((vars (let loop ((f formals)) (if (pair? f) (cons (car f) (loop (cdr f))) (if (null? f) '() (list f)))))
	    (tmp (let* ((counter (##make-global-var 'Scheme-PLUS/gambit-compat#define-values-counter))
			(n (let ((v (##global-var-ref counter))) (if (fixnum? v) (+ v 1) 1))))
		   (##global-var-set! counter n)
		   (string->symbol (string-append "define-values-temporary-" (number->string n))))))
	`(##begin
	   (##define ,tmp (call-with-values (##lambda () ,expr) (##lambda ,formals (vector ,@vars))))
	   ,@(let loop ((vs vars) (i 0))
	       (if (null? vs) '() (cons `(##define ,(car vs) (vector-ref ,tmp ,i)) (loop (cdr vs) (+ i 1))))))))

;; let-values and let*-values : the compiler of Gambit 4.9.8 does not know the form ##let-values that they give (only
    ;; the interpreter does : compiled , the variables are unbound) ; here they are made of call-with-values , the
    ;; values first given to temporaries , then to the variables (the expressions of let-values see none of them)
    (define-macro (let-values bindings . body)
      (letrec ((rename (lambda (f) (cond ((pair? f) (cons (gensym (car f)) (rename (cdr f))))
					  ((null? f) '())
					  (else (gensym f)))))
	       (pairs (lambda (f r) (cond ((pair? f) (cons (list (car f) (car r)) (pairs (cdr f) (cdr r))))
					 ((null? f) '())
					 (else (list (list f r)))))))
	(let ((renamed (map (lambda (b) (rename (car b))) bindings)))
	  (let loop ((bs bindings) (rs renamed))
	    (if (null? bs)
		`(##let ,(apply append (map (lambda (b r) (pairs (car b) r)) bindings renamed)) ,@body)
		`(call-with-values (##lambda () ,(cadr (car bs))) (##lambda ,(car rs) ,(loop (cdr bs) (cdr rs)))))))))

    (define-macro (let*-values bindings . body)
      (if (null? bindings)
	  `(##let () ,@body)
	  `(let-values (,(car bindings)) (let*-values ,(cdr bindings) ,@body))))

    ;; ---------- output

    ;; (format form v ...) of Racket : a string ; (format destination form v ...) of Guile : #f a string , #t the
    ;; current output port , or a port ; the directives ~a ~s ~v ~% ~n ~~
    (define (format form-or-dest . args)
      (cond ((string? form-or-dest) (apply format-string form-or-dest args))
	    ((not form-or-dest) (apply format-string args))
	    (else (display (apply format-string args) (if (eq? form-or-dest #t) (current-output-port) form-or-dest)))))

    (define (format-string form . args)
      (call-with-output-string
       (lambda (port)
	 (let ((n (string-length form)))
	   (let loop ((i 0) (args args))
	     (if (< i n)
		 (let ((c (string-ref form i)))
		   (if (and (char=? c #\~) (< (+ i 1) n))
		       (let ((d (char-downcase (string-ref form (+ i 1)))))
			 (case d
			   ((#\a) (display (car args) port) (loop (+ i 2) (cdr args)))
			   ((#\s #\v) (write (car args) port) (loop (+ i 2) (cdr args)))
			   ((#\% #\n) (newline port) (loop (+ i 2) args))
			   ((#\~) (write-char #\~ port) (loop (+ i 2) args))
			   (else (error "format: unknown directive" (string #\~ d)))))
		       (begin (write-char c port) (loop (+ i 1) args))))))))))

    (define (printf form . args) (display (apply format form args)))
    (define (eprintf form . args) (display (apply format form args) (current-error-port)))
    (define (fprintf port form . args) (display (apply format form args) port))
    (define (displayln x . port) (apply display x port) (apply newline port))
    (define (open-output-nowhere) (open-output-string))

    ;; ---------- Racket

    (define (add1 x) (+ x 1))
    (define (sub1 x) (- x 1))
    (define (rest lst) (cdr lst))
    (define empty '())
    (define (empty? x) (null? x))
    (define (void? x) (eq? x (void)))
    (define (bytes? x) (u8vector? x))
    (define (->fl x) (exact->inexact x))
    (define (fx->fl x) (exact->inexact x))

    ;; ---------- hash tables , on the tables of Gambit

    (define absent (list 'absent)) ; a value that no table holds

    (define (make-hash . assocs)
      (let ((h (make-table test: equal?)))
	(if (pair? assocs)
	    (for-each (lambda (p) (table-set! h (car p) (cdr p))) (car assocs)))
	h))
    (define (hash? x) (table? x))
    (define (hash-ref h key . default)
      (let ((v (table-ref h key absent)))
	(cond ((not (eq? v absent)) v)
	      ((null? default) (error "hash-ref: no value found for key" key))
	      ((procedure? (car default)) ((car default)))
	      (else (car default)))))
    (define (hash-set! h key value) (table-set! h key value))
    (define (hash-keys h) (map car (table->list h)))
    (define (hash-has-key? h key) (not (eq? (table-ref h key absent) absent)))

    ;; Guile
    (define (hashq-ref h key . default) (table-ref h key (if (pair? default) (car default) #f)))
    (define (hashq-set! h key value) (table-set! h key value))
    (define (make-weak-key-hash-table . size) (make-table test: eq? weak-keys: #t))

    ;; SRFI 69
    (define (make-hash-table . test-and-hash)
      (if (and (pair? test-and-hash) (procedure? (car test-and-hash)))
	  (make-table test: (car test-and-hash))
	  (make-table test: equal?)))
    (define (hash-table? x) (table? x))
    (define (hash-table-ref h key . thunk-and-success)
      (let ((v (table-ref h key absent)))
	(cond ((eq? v absent)
	       (if (pair? thunk-and-success)
		   ((car thunk-and-success))
		   (error "hash-table-ref: no value for key" key)))
	      ((and (pair? thunk-and-success) (pair? (cdr thunk-and-success))) ((cadr thunk-and-success) v))
	      (else v))))
    (define (hash-table-ref/default h key default) (table-ref h key default))
    (define (hash-table-set! h key value) (table-set! h key value))
    (define (hash-table-delete! h key) (table-set! h key))
    (define (hash-table-exists? h key) (not (eq? (table-ref h key absent) absent)))
    (define (hash-table-update! h key proc . thunk)
      (table-set! h key (proc (apply hash-table-ref h key thunk))))
    (define (hash-table-update!/default h key proc default)
      (table-set! h key (proc (table-ref h key default))))
    (define (hash-table-walk h proc) (table-for-each proc h))
    (define (hash-table->alist h) (table->list h))
    (define (hash-table-keys h) (map car (table->list h)))
    (define (hash-table-values h) (map cdr (table->list h)))
    (define (hash-table-count h) (table-length h))

    ;; ---------- lists : Racket , SRFI 1

    ;; (foldl proc init lst) : proc receives the element then the accumulator , as fold of SRFI 1
    (define foldl fold)
    (define list* cons*)
    (define (andmap p l . ls) (apply every p l ls))
    (define (ormap p l . ls) (apply any p l ls))
    (define (and-map p l) (every p l)) ; Guile

    ;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
    (define-macro (for/fold acc-init e-lst . body)
      (let ((acc (car (car acc-init))) (init (cadr (car acc-init)))
	    (e (car (car e-lst))) (lst (cadr (car e-lst))))
	`(fold (##lambda (,e ,acc) ,@body) ,init ,lst)))

    (define (append-map f l . ls) (apply append (apply map f l ls)))
    (define (delete-duplicates l . eq)
      (let ((same? (if (pair? eq) (car eq) equal?)))
	(let loop ((l l) (acc '()))
	  (cond ((null? l) (reverse acc))
		((any (lambda (x) (same? x (car l))) acc) (loop (cdr l) acc))
		(else (loop (cdr l) (cons (car l) acc)))))))
    (define (find p l) (let loop ((l l)) (cond ((null? l) #f) ((p (car l)) (car l)) (else (loop (cdr l))))))
    (define (map-in-order f l . ls)
      (if (null? ls)
	  (let loop ((l l) (acc '())) (if (null? l) (reverse acc) (loop (cdr l) (cons (f (car l)) acc))))
	  (let loop ((ls (cons l ls)) (acc '()))
	    (if (any null? ls) (reverse acc) (loop (map cdr ls) (cons (apply f (map car ls)) acc))))))
    (define (span p l)
      (let loop ((l l) (acc '()))
	(if (and (pair? l) (p (car l))) (loop (cdr l) (cons (car l) acc)) (values (reverse acc) l))))
    (define (take-while p l)
      (let loop ((l l) (acc '())) (if (and (pair? l) (p (car l))) (loop (cdr l) (cons (car l) acc)) (reverse acc))))
    (define (reduce f ridentity l)
      (if (null? l) ridentity (fold f (car l) (cdr l))))

    ;; ---------- strings : SRFI 13

    ;; (string-index s pred-or-char [start end]) : the index of the first character that matches , or #f
    (define (string-index s p . start-end)
      (let ((test (if (char? p) (lambda (c) (char=? c p)) p))
	    (start (if (pair? start-end) (car start-end) 0))
	    (end (if (and (pair? start-end) (pair? (cdr start-end))) (cadr start-end) (string-length s))))
	(let loop ((i start)) (cond ((>= i end) #f) ((test (string-ref s i)) i) (else (loop (+ i 1)))))))
    (define (string-null? s) (= (string-length s) 0))

    ;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket

    (define-macro (with-handlers handlers . body)
      `(Scheme-PLUS/gambit-compat#call-with-handlers (list ,@(map (lambda (h) `(cons ,(car h) ,(cadr h))) handlers)) (##lambda () ,@body)))
    (define (call-with-handlers handlers thunk)
      (with-exception-catcher
       (lambda (e)
	 (let loop ((hs handlers))
	   (cond ((null? hs) (raise e))
		 (((caar hs) e) ((cdar hs) e))
		 (else (loop (cdr hs))))))
       thunk))
    ;; every error of Gambit is an exn:fail of Racket
    (define (exn:fail? e) #t)
    (define (exn-message e)
      (if (error-object? e)
	  (error-object-message e)
	  (call-with-output-string (lambda (p) (display-exception e p)))))
    (define (raise-exception e) (raise e))

    ;; ---------- syntax objects : the source objects of Gambit

    (define (syntax? x) (##source? x))
    ;; syntax-e : the datum of an identifier or of a literal (the parser uses it only on them)
    (define (syntax-e s) (if (##source? s) (##desourcify s) s))
    ;; syntax->list : the list of the syntax objects of a syntax list , #f when it is not a list
    (define (syntax->list s)
      (let ((d (if (##source? s) (##source-code s) s)))
	(and (list? d) d)))
    ;; (raise-syntax-error name message [expr [sub-expr]])
    (define (raise-syntax-error name message . exprs)
      (error (string-append (if name (format "~a: " name) "") message)
	     (if (pair? exprs) (syntax-e (car exprs)) #f)))

    ;; ---------- ports and the errors of the reader (syntax/readerr of Racket)

    ;; (port-next-location port) : the line (from 1) , the column (from 0) and the position (from 1) as in Racket
    (define (port-next-location port)
      (values (input-port-line port) (- (input-port-column port) 1) (+ 1 (input-port-char-position port))))
    (define (raise-read-error message source line column position span . rest)
      (error (string-append (if source (format "~a:~a:~a: " source line column) "") message)))
    (define (raise-read-eof-error message source line column position span)
      (error (string-append (if source (format "~a:~a:~a: " source line column) "") message)))

    ;; ---------- Guile

    (define (procedure-name p) (##procedure-name p))

    ;; ---------- the arrays of SRFI 25 : a subset , the arrays of any rank stored by rows in a vector ; (shape lo1 hi1
    ;; lo2 hi2 ...) gives the bounds ; (make-array shape [fill]) ; the indexes of array-ref and array-set! are given one
    ;; by one or in a vector , array-set! takes the value after the indexes as in Racket

    (define-record-type array
      (%make-array lows highs data)
      array?
      (lows array-lows)
      (highs array-highs)
      (data array-data))

    (define (shape . bounds) ; a list (lo1 hi1 lo2 hi2 ...) , checked
      (if (not (even? (length bounds))) (error "shape: an even number of bounds is required" bounds))
      bounds)

    (define (shape-lows s) (if (null? s) '() (cons (car s) (shape-lows (cddr s)))))
    (define (shape-highs s) (if (null? s) '() (cons (cadr s) (shape-highs (cddr s)))))

    (define (make-array s . fill)
      (let* ((lows (shape-lows s))
	     (highs (shape-highs s))
	     (size (apply * (map - highs lows))))
	(%make-array (list->vector lows) (list->vector highs)
		     (if (pair? fill) (make-vector size (car fill)) (make-vector size)))))

    (define (array-rank a) (vector-length (array-lows a)))
    (define (array-start a k) (vector-ref (array-lows a) k))
    (define (array-end a k) (vector-ref (array-highs a) k))

    (define (array-index a indexes) ; the position in the data vector of the indexes (a list)
      (let ((lows (array-lows a)) (highs (array-highs a)))
	(if (not (= (length indexes) (vector-length lows)))
	    (error "array: wrong number of indexes" indexes))
	(let loop ((k 0) (is indexes) (pos 0))
	  (if (null? is)
	      pos
	      (let ((i (car is)) (lo (vector-ref lows k)) (hi (vector-ref highs k)))
		(if (not (and (exact-integer? i) (<= lo i) (< i hi)))
		    (error "array: index out of range" i))
		(loop (+ k 1) (cdr is) (+ (* pos (- hi lo)) (- i lo))))))))

    (define (indexes-list indexes) ; the indexes one by one or in a vector
      (if (and (= (length indexes) 1) (vector? (car indexes)))
	  (vector->list (car indexes))
	  indexes))

    (define (array-ref a . indexes)
      (vector-ref (array-data a) (array-index a (indexes-list indexes))))

    (define (array-set! a . indexes-and-value)
      (let* ((rev (reverse indexes-and-value))
	     (value (car rev))
	     (indexes (reverse (cdr rev))))
	(vector-set! (array-data a) (array-index a (indexes-list indexes)) value)))

    ;; ---------- forms of Racket , Guile and SRFI 31

    (define-macro (λ . rest) `(##lambda ,@rest))

    ;; (rec name expr) , (rec (name . formals) body ...)
    (define-macro (rec name-or-sig . body)
      (if (pair? name-or-sig)
	  `(##letrec ((,(car name-or-sig) (##lambda ,(cdr name-or-sig) ,@body))) ,(car name-or-sig))
	  `(##letrec ((,name-or-sig ,(car body))) ,name-or-sig)))

    (define-macro (define-syntax-rule sig . body)
      `(define-syntax ,(car sig)
	 (syntax-rules () ((_ . ,(cdr sig)) ,@body))))

    )) ; end define-library
