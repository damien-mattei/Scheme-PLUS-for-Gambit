;; run-sweet-testsuite.scm : the test suite of the sweet-expression reader (SRFI 110) of the Readable project
;; (sweet-testsuite.txt : pairs of the expected S-expression , read by the read of Gambit , and the sweet-expression ,
;; read by the reader (SRFI-110 kernel)) , in the strict SRFI 105 mode (as the original reader) , then in the mode of
;; Scheme+ (the differences come only from the curly brackets). The exit code is 1 when a test of the strict mode fails.
;; Gambit : the expected results are read without the keywords of Gambit (x: is a symbol , as in Racket) ; the expected
;; results that the read of Gambit can not read are counted apart (as the #u8(...) of Racket) ; the known differences of
;; the read of Gambit would be counted apart (known-differences) , as in Scheme+ for Kawa , CHICKEN and Chez.
;; Translated from run-sweet-testsuite.ss of Scheme+ for Chez.
;; usage , in the directory of Scheme+ for Gambit , once built by make :
;;   gsi -:~~userlib=. tests/run-sweet-testsuite.scm

(import (gambit)
	(SRFI-110 kernel)
	(only (Scheme-PLUS parser-declarations) reset-declarations-for-parser!))

(define testsuite-file
  (path-expand "sweet-testsuite.txt" (path-directory (this-source-file)))) ; next to this script

;; the file in a string port , whose positions count the characters (for the text of a failed test)
(define testsuite-text (call-with-input-file testsuite-file (lambda (p) (read-line p #f))))

;; the tests whose expected result the read of Gambit reads differently from Racket and Guile (the sweet-expression is
;; read as by Racket and Guile)
(define known-differences
  '())

(define (skip-to-empty-line port)
  (let loop ()
    (let ((l (read-line port)))
      (unless (or (eof-object? l)
		  (string=? l ""))
	(loop)))))

;; the message of an error
(define (error-text e)
  (if (error-object? e)
      (error-object-message e)
      (call-with-output-string (lambda (p) (display-exception e p)))))

(define (run-testsuite title)
  (define port (open-input-string-with-text testsuite-text))
  (define n 0) ; tests
  (define ok 0)
  (define bad 0)
  (define unreadable 0) ; expected result not readable by read
  (define known 0) ; known differences of the read of Gambit
  (reset-declarations-for-parser!) ; the procedures defined by the previous run are forgotten
  ;; Gambit : x: is read as a symbol , not as a keyword (sweet-read reads it as a symbol)
  (input-port-readtable-set! port (readtable-keywords-allowed?-set (input-port-readtable port) #f))
  (display title) (newline)
  (let loop ()
    (let ((expected (with-exception-catcher (lambda (e) 'unreadable) (lambda () (read port)))))
      (cond ((eof-object? expected)
	     (display (string-append title " : " (number->string n) " tests , " (number->string ok) " passed , "
				     (number->string bad) " failed , " (number->string known)
				     " known differences of the read of Gambit , " (number->string unreadable)
				     " expected results not readable by read"))
	     (newline) (newline))
	    ((eq? expected 'unreadable)
	     (set! unreadable (+ unreadable 1))
	     (display "expected result not readable by read , after the test ") (display n) (newline)
	     (read-line port) ; Gambit : the end of the line of the expected result , where the read stopped
	     (skip-to-empty-line port)
	     (loop))
	    (else
	     (let* ((start (input-port-char-position port))
		    (got (with-exception-catcher
			  (lambda (e) (list 'sweet-read-error (error-text e)))
			  (lambda () (sweet-read port))))
		    (end (input-port-char-position port)))
	       (set! n (+ n 1))
	       (cond ((equal? expected got)
		      (set! ok (+ ok 1)))
		     ((assv n known-differences)
		      => (lambda (k)
			   (set! known (+ known 1))
			   (display "known difference , test ") (display n) (display " : ") (display (cdr k)) (newline)))
		     (else
		      (set! bad (+ bad 1))
		      (display "FAILED test ") (display n) (newline)
		      (display "  sweet-expression : ") (write (substring testsuite-text start end)) (newline)
		      (display "  expected : ") (write expected) (newline)
		      (display "  got      : ") (write got) (newline)))
	       (when (and (pair? got)
			  (eq? (car got) 'sweet-read-error))
		 (skip-to-empty-line port))
	       (loop))))))
  (close-input-port port)
  bad)

(sweet-read (open-input-string "BEGIN-STRICT-SRFI-105-REGION\nx\n"))
(define bad-strict (run-testsuite "Strict SRFI 105 mode (as the original reader)"))

(sweet-read (open-input-string "END-STRICT-SRFI-105-REGION\nx\n"))
(run-testsuite "Mode of Scheme+ (differences expected only for the curly brackets)")

(exit (if (= bad-strict 0) 0 1))
