;; Translated from Scheme+ for Guile (flonum-fixnum.scm) for Gambit.

;; Translated from Scheme+ for Racket (flonum-fixnum.rkt) for Guile.

(define-library (Scheme-PLUS flonum-fixnum)

  (export
	fl+/fx
	fx/fl+
	fl-/fx
	fx/fl-
	fl*/fx
	fx/fl*
	fl//fx
	fx/fl/
	flmin/fx
	fx/flmin
	fl</fx
	fx/fl<
	fl>/fx
	fx/fl>
	fl<=/fx
	fx/fl<=
	fl>=/fx
	fx/fl>=
	fl=/fx
	fx/fl=
	fl≠/fx
	fx/fl≠
	;; Gambit : the macros used by the templates of the exported macros (the macros of Gambit are not hygienic)
	exact-flonum?
	generic-≠)

  (import
	(except (gambit) case cond define-values do let*-values let-values syntax->list unless when)
	(Scheme-PLUS gambit-compat))

  (begin


  ;; the operations of a flonum and a fixnum , written by the type annotation (annot+.rkt of SRFI-105) for {x + i} ,
  ;; {i * x} , {x < i} ... when x is typed flonum? (or ℝ⁺) and i fixnum? (or ℕ) : fl+/fx when the fixnum is the second
  ;; argument , fx/fl+ when it is the first. The fixnum is converted with fx->fl and the flonum operation is used , with
  ;; the same result as the generic operation : when the conversion would change it , the generic operation is called
  ;; (a guard , tested at run time) :
  ;;   + - * / : the exact 0 ((+ -0.0 0) is -0.0 but (fl+ -0.0 0.0) is 0.0 , (* x 0) is the exact 0 , (/ x 0) raises an
  ;;             error) ; x - i and min need no guard
  ;;   < > <= >= = ≠ : |i| > 2^53 (fx->fl rounds i , the generic comparison is exact)
  ;; The macros are hygienic : their variables can not meet the names of the program , and the procedures of their
  ;; bodies are the ones of this module. Each argument is computed once , from the left.

  

  

  ;; a macro of Gambit is not hygienic : a + written in a template would be the + of the program , overloaded or not ;
  ;; (##namespace ("" +)) gives it back its meaning of Gambit (the arguments are variables , computed before)
  ;; the generic operation when the fixnum is the exact 0
  ;; Gambit : the definitions written by the macro define-guarded-on-zero of Guile , written out (the macro is
  ;; removed) : a macro defined by the expansion of another macro at the top level of a library is not seen as a macro
  ;; by the programs that import it (Gambit 4.9.8 : Unbound variable Scheme-PLUS/flonum-fixnum#fl+/fx)
  (define-syntax fl+/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (fx= i 0) (let () (##namespace ("" +)) (+ x i)) (fl+ x (fx->fl i)))))))
  (define-syntax fx/fl+ (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (fx= i 0) (let () (##namespace ("" +)) (+ i x)) (fl+ (fx->fl i) x))))))
  (define-syntax fl*/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (fx= i 0) (let () (##namespace ("" *)) (* x i)) (fl* x (fx->fl i)))))))
  (define-syntax fx/fl* (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (fx= i 0) (let () (##namespace ("" *)) (* i x)) (fl* (fx->fl i) x))))))
  (define-syntax fl//fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (fx= i 0) (let () (##namespace ("" /)) (/ x i)) (fl/ x (fx->fl i)))))))
  (define-syntax fx/fl/ (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (fx= i 0) (let () (##namespace ("" /)) (/ i x)) (fl/ (fx->fl i) x))))))

  ;; x - i : (- -0.0 0) and (fl- -0.0 0.0) are -0.0 , no guard ; i - x : (- 0 0.0) is -0.0 but (fl- 0.0 0.0) is 0.0
  (define-syntax fl-/fx (syntax-rules () ((_ e1 e2) (fl- e1 (fx->fl e2)))))

  (define-syntax fx/fl- (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (fx= i 0) (let () (##namespace ("" -)) (- i x)) (fl- (fx->fl i) x))))))

  ;; min : no guard (max stays generic : flmax returns the first or the second of 0.0 and -0.0 according to the
  ;; compilation in Racket CS 9.2)
  (define-syntax flmin/fx (syntax-rules () ((_ e1 e2) (flmin e1 (fx->fl e2)))))

  (define-syntax fx/flmin (syntax-rules () ((_ e1 e2) (flmin (fx->fl e1) e2))))

  ;; the fixnums converted exactly to a flonum : |i| <= 2^53
  (define-syntax exact-flonum? (syntax-rules () ((_ i) (and (fx<= -9007199254740992 i) (fx<= i 9007199254740992)))))

  ;; the generic comparison when |i| > 2^53
  ;; Gambit : the definitions written by the macro define-guarded-on-size of Guile , written out (the macro is removed ,
  ;; see define-guarded-on-zero)
  (define-syntax fl</fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (exact-flonum? i) (fl< x (fx->fl i)) (let () (##namespace ("" <)) (< x i)))))))
  (define-syntax fx/fl< (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (exact-flonum? i) (fl< (fx->fl i) x) (let () (##namespace ("" <)) (< i x)))))))
  (define-syntax fl>/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (exact-flonum? i) (fl> x (fx->fl i)) (let () (##namespace ("" >)) (> x i)))))))
  (define-syntax fx/fl> (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (exact-flonum? i) (fl> (fx->fl i) x) (let () (##namespace ("" >)) (> i x)))))))
  (define-syntax fl<=/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (exact-flonum? i) (fl<= x (fx->fl i)) (let () (##namespace ("" <=)) (<= x i)))))))
  (define-syntax fx/fl<= (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (exact-flonum? i) (fl<= (fx->fl i) x) (let () (##namespace ("" <=)) (<= i x)))))))
  (define-syntax fl>=/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (exact-flonum? i) (fl>= x (fx->fl i)) (let () (##namespace ("" >=)) (>= x i)))))))
  (define-syntax fx/fl>= (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (exact-flonum? i) (fl>= (fx->fl i) x) (let () (##namespace ("" >=)) (>= i x)))))))
  (define-syntax fl=/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (exact-flonum? i) (fl= x (fx->fl i)) (let () (##namespace ("" =)) (= x i)))))))
  (define-syntax fx/fl= (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (exact-flonum? i) (fl= (fx->fl i) x) (let () (##namespace ("" =)) (= i x)))))))

  (define-syntax fl≠ (syntax-rules () ((_ x y) (not (fl= x y)))))
  (define-syntax generic-≠ (syntax-rules () ((_ x y) (not (let () (##namespace ("" =)) (= x y))))))

  (define-syntax fl≠/fx (syntax-rules () ((_ e1 e2) (let ((x e1) (i e2))
      (if (exact-flonum? i) (fl≠ x (fx->fl i)) (generic-≠ x i))))))
  (define-syntax fx/fl≠ (syntax-rules () ((_ e1 e2) (let ((i e1) (x e2))
      (if (exact-flonum? i) (fl≠ (fx->fl i) x) (generic-≠ i x))))))

  


 ; end module

  )) ; end define-library
