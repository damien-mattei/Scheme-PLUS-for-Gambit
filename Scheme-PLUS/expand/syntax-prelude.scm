;; syntax-prelude.scm : included at the beginning of each transformer (lambda (stx) ...) of Scheme+ for Gambit. The
;; syntax-case of Gambit is not hygienic and lacks these forms and procedures , used by the macros of Scheme+ for Guile.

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

;; (with-syntax ((pattern expr) ...) body ...) : several bindings , several forms in the body (the with-syntax of
;; Gambit , lib/_with-syntax-boot.scm , takes one binding and one form)
(##define-syntax with-syntax
  (lambda (src)
    (syntax-case src ()
      ((_ () e) #'e)
      ((_ () e1 e2 ...) #'(let () e1 e2 ...))
      ((_ ((p e) rest ...) b1 b2 ...)
       #'(syntax-case (syntax-wrap e) () (p (with-syntax (rest ...) b1 b2 ...)))))))

;; the syntax-case of Gambit matches only a source object : a list (of syntax objects or of data) is wrapped , its
;; elements too
(define (syntax-wrap x)
  (cond ((##source? x) x)
        ((pair? x) (##make-source (let loop ((l x))
                                    (cond ((pair? l) (cons (syntax-wrap (car l)) (loop (cdr l))))
                                          ((null? l) '())
                                          (else (syntax-wrap l))))
                                  #f))
        ((vector? x) (##make-source (list->vector (map syntax-wrap (vector->list x))) #f))
        (else (##make-source x #f))))

;; the elements of a syntax list (#'(e ...) is a source object in Gambit)
(define (syntax-elements s)
  (let ((c (if (##source? s) (##source-code s) s)))
    (if (list? c) c (error "syntax-elements: not a list" (syntax->datum s)))))

;; a new symbol , interned : the names of the temporaries of the macros (no hygiene : two expansions in a body must
;; not define the same name ; Gambit refuses an uninterned symbol , gensym , as a global variable of a compiled file)
(define (unique-symbol base)
  (let* ((var (##make-global-var 'Scheme-PLUS/syntax-prelude#counter))
         (n (let ((v (##global-var-ref var))) (if (fixnum? v) (+ v 1) 1))))
    (##global-var-set! var n)
    (string->symbol (string-append (symbol->string base) "-" (number->string n)))))

;; the identifiers are the symbols (no hygiene : two identifiers are the same when their names are)
(define (identifier? x) (symbol? (syntax->datum x)))
(define (free-identifier=? a b) (eq? (syntax->datum a) (syntax->datum b)))
(define (bound-identifier=? a b) (eq? (syntax->datum a) (syntax->datum b)))

(define (syntax-violation who message form . subform)
  (error (string-append (if who (call-with-output-string (lambda (p) (display who p) (display ": " p))) "")
                        message)
         (syntax->datum form)))

(define (generate-temporaries l)
  (datum->syntax l (map (lambda (x) (unique-symbol 'tmp)) (syntax->datum l))))
