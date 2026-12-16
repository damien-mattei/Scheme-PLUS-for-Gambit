;; The procedures of the macros of (Scheme-PLUS bracket-apply) at expansion time (the eval-when blocks of bracket-apply.scm for Guile) : each
;; transformer of the library includes this file (Gambit sees no procedure of a library at expansion time).

(define (typed-indexes arg-brackets)
    (Scheme-PLUS/parse-square-brackets#parse-square-brackets-arguments-lister-syntax arg-brackets
                                                   (list (cons '* #'fx*)
                                                         (cons '- #'fx-)
                                                         (cons '+ #'fx+)
                                                         (cons '/ #'fxquotient))))

