;; bench-common.sld : what the benchmarks of Scheme+ for Gambit share (translated from run-benchmarks.rkt of Scheme+ for
;; Racket) : build-vector of Racket (Gambit has not it) , and the measure : the median of 7 cpu times in ms , after a
;; warm-up , printed with the result.
;; Author: Damien Mattei

(define-library (bench-common)
  (export build-vector run-benchmarks)
  (import (gambit))
  (begin

    (define (build-vector n f)
      (let ((v (make-vector n)))
	(do ((i 0 (+ i 1))) ((= i n) v)
	  (vector-set! v i (f i)))))

    (define (insert x l) ; in a sorted list
      (if (or (null? l) (<= x (car l))) (cons x l) (cons (car l) (insert x (cdr l)))))

    (define (median l)
      (list-ref (fold-left (lambda (acc x) (insert x acc)) '() l) (quotient (length l) 2)))

    (define (fold-left f acc l) (if (null? l) acc (fold-left f (f acc (car l)) (cdr l))))

    (define (measure thunk) ; the median of 7 cpu times in ms , after a warm-up , and the result
      (thunk)
      (let loop ((k 0) (times '()))
	(if (= k 7)
	    (cons (median times) (thunk))
	    (begin
	      (##gc)
	      (let* ((t0 (cpu-time)) (r (thunk)) (t1 (cpu-time)))
		(loop (+ k 1) (cons (round (* 1000 (- t1 t0))) times)))))))

    ;; the four benchmarks with the arguments of run-benchmarks.rkt , one line each : version ; benchmark ; time ; result
    (define (run-benchmarks version bench-float bench-matrix bench-integer bench-trapezoid)
      (for-each (lambda (name proc args)
		  (let ((tr (measure (lambda () (apply proc args)))))
		    (display version) (display " ; ") (display name) (display " ; ")
		    (display (inexact->exact (car tr))) (display " ; ") (write (cdr tr)) (newline)))
		'("floats (Horner , sigmoid)" "product of matrices 200x200" "integers (Syracuse)" "trapezoids")
		(list bench-float bench-matrix bench-integer bench-trapezoid)
		'((20000000) (200 20) (1000000) (20000000))))))
