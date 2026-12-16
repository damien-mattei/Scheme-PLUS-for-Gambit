#!/usr/bin/env gsi-script

;; sweet-infix2prefix4gambit.scm

;; The parser of Scheme+ for Gambit for the programs written in sweet-expressions (SRFI 110 : the indentation gives the
;; parenthesis , with the curly infix , the neoteric expressions and all of Scheme+ : infix with precedence , [ ] ,
;; superscripts , postfix , pragmas , type annotations). The code written with parenthesis gives the same forms as with
;; curly-infix2prefix4gambit.scm. It writes the program in prefix Scheme on the standard output.
;; As specified by SRFI 110 , a parsing directive written alone at the beginning of a line (not at the beginning of the
;; file) changes the reading from the next datum : #!curly-infix reads the rest of the file with the rules of SRFI 105 ,
;; #!sweet goes back to the sweet-expressions , #!no-sweet reads with the read of Gambit.
;; An empty line ends an expression.
;; Gambit has no reader that a library can replace (as #lang reader SRFI-105 in Racket) : the program is converted by
;; this parser , then the converted file is run by gsi or compiled by gsc.
;; The converted code is made for Gambit by the final pass of (SRFI-105 parser-common) : the imports of (gambit) without
;; the names of (Scheme-PLUS) , the names of the program that an import gives in the namespace of the program , the
;; expressions of a body before its definitions put in definitions.

;; usage , from the directory of Scheme+ for Gambit , once built by make :
;;   ./sweet-infix2prefix4gambit [--verbose] program-sweet+.scm > program.scm
;; or :
;;   gsi -:~~userlib=<directory of Scheme+ for Gambit> <directory of Scheme+ for Gambit>/sweet-infix2prefix4gambit.scm \
;;       [--verbose] program-sweet+.scm > program.scm

;; Translated from sweet-infix2prefix4guile.scm (Scheme+ for Guile) for Gambit , as curly-infix2prefix4gambit.scm.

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


(import (gambit)
	(SRFI-110 kernel)
	(only (SRFI-105 annot-plus) remove-annotation-markers)
	(SRFI-105 parser-common)
	(only (Scheme-PLUS parser-declarations) verify-if-declaration-for-parser-then-store-it reset-declarations-for-parser!)
	(only (Scheme-PLUS care-of-quotes) process-care-of-quotes))


(define version "3.4") ; the version of SRFI 110 for Racket that this parser follows
(define scheme+-version "22.0")

(define stderr (current-error-port))
(define stdout (current-output-port))

(define verbose #f)

;; the type annotation , the final pass of Gambit , the check of the assignments , the header of the file and the writer
;; of the converted code (write-form : the pp of Gambit , the code readable by Racket) are in (SRFI-105 parser-common) ,
;; shared with the parser of SRFI 105


;; read all the forms of the file , the pragmas and the declarations for the parser are processed (not kept)
(define (read-forms in src)
  (let loop ((acc '()))
    ;; the directives #!curly-infix , #!sweet , #!no-sweet of SRFI 110 change the reader of the file from the next datum
    (let ((result (read-with-directives in src)))
      (cond ((eof-object? result) (reverse acc))
	    ((begin
	       (process-annotation-pragma result) ; ANNOTATION-ON / ANNOTATION-OFF : stay in the code as markers of region
	       (or (process-strict-pragma result) ; BEGIN-STRICT-SRFI-105-REGION / END-STRICT-SRFI-105-REGION
		   (verify-if-declaration-for-parser-then-store-it result))) ; a declaration of postfix operators
	     (loop acc))
	    (else (loop (cons result acc)))))))


;; the text of a file
(define (file-text src)
  (call-with-input-file src
    (lambda (p)
      (let ((t (read-line p #f))) ; all the characters
	(if (eof-object? t) "" t)))))


(define (convert-file src)
  (set-annot-flag! #f) ; the pragmas act only on the file where they are written
  (set-annot-on-read! #f)
  (reset-srfi-strict!)
  (reset-declarations-for-parser!)
  (enable-sweet) ; SRFI 110 : a file starts in the indentation (sweet-expression) mode
  (when verbose
    (display (string-append "SRFI 110 Curly Infix , Neoteric and Sweet expressions v" version " for Scheme+ v"
			    scheme+-version " (Gambit) by Damien Mattei.")
	     stderr)
    (newline stderr)
    (display "(based on code from David A. Wheeler and Alan Manuel K. Gloria.)" stderr) (newline stderr) (newline stderr))
  ;; Gambit : receive and call-with-values (let-values is not compiled by Gambit 4.9.8)
  (let ((text (file-text src)))
    (receive (code flag-r6rs) (skip-header text)
      ;; the lines of the header , skipped , are given back as empty lines : the reader counts the lines of the file ;
      ;; Gambit : the port keeps its text , to look at the next characters (in (SRFI-110 kernel))
      (let* ((lines (string-append (make-string (count-lines (substring text 0 (- (string-length text) (string-length code))))
						#\newline)
				   code))
	     (in (open-input-string-with-text lines)))
	(if flag-r6rs
	    (let ((result (read-with-directives in src)))
	      (when (eof-object? result)
		(error "ERROR: EOF : End Of File : " result))
	      ;; the reader of Gambit does not read #!r6rs : a comment , except for the oracles (the code of Racket)
	      (display (if (getenv "SCHEME_PLUS_GAMBIT_NO_FINAL" #f) "#!r6rs" ";; #!r6rs")) (newline)
	      (write-form (remove-annotation-markers result) stdout)
	      (newline))
	    (let ((result (read-forms in src)))
	      (when (null? result)
		(error "ERROR: Empty program."))
	      (when verbose
		(display (if (get-annot-on-read) "type annotation : on" "type annotation : off") stderr) (newline stderr))
	      (let ((converted (annotate-or-remove-types (process-care-of-quotes result) (get-annot-on-read))))
		(check-assignments converted "sweet-infix2prefix4gambit.scm")
		(for-each (lambda (expr) (write-form expr stdout))
			  converted))))))))


(define (main . options)
  (when (member "--help" options)
    (display "sweet-infix2prefix4gambit.scm documentation:") (newline) (newline)
    (display "./sweet-infix2prefix4gambit [options] file2parse.scm") (newline)
    (display "  (from the directory of Scheme+ for Gambit , once built by make)") (newline)
    (display "or : gsi -:~~userlib=<Scheme+ for Gambit> <Scheme+ for Gambit>/sweet-infix2prefix4gambit.scm [options] file2parse.scm")
    (newline) (newline)
    (display "options:") (newline) (newline)
    (display "  --verbose : display information on stderr") (newline) (newline)
    (exit 0))
  (when (member "--verbose" options)
    (set! verbose #t))
  (when (null? options)
    (display "sweet-infix2prefix4gambit.scm : a file name is needed (see --help)" stderr) (newline stderr)
    (exit 1))
  (let ((file-name (car (reverse options))))
    (when (string-prefix? "--" file-name)
      (display "sweet-infix2prefix4gambit.scm : filename start with -- ,this is confusing with options." stderr)
      (newline stderr)
      (exit 1))
    (unless (file-exists? file-name)
      (display (string-append "sweet-infix2prefix4gambit.scm : no file " file-name) stderr) (newline stderr)
      (exit 1))
    ;; an error (of reading , of parsing) : its message only , without the REPL of Gambit
    (with-exception-catcher
     (lambda (e)
       (display-exception e stderr)
       (exit 1))
     (lambda ()
       (convert-file file-name)))))
