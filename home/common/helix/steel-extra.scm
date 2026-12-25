(grove-start! #:icons #f #:guides #t #:side 'left #:width 32 #:visibility 'focused)

;; showkeys-toggle 自身没有文档，包一层让 space 菜单里有说明。
;;@doc
;; Toggle the on-screen key display.
(define (toggle-showkeys) (showkeys-toggle))

(keymap (global)
  (normal
    (space
      (e ":grove-focus!")
      (E ":grove-visibility-toggle!")
      (K ":toggle-showkeys")
      (t
        (o ":open-term")
        (h ":hide-terminal")
        (n ":new-term")
        (s ":switch-term")
        (k ":kill-active-terminal"))
      (o
        (o ":oil")
        (e ":oil-enter")
        (b ":oil-up")
        (g ":oil-root")
        (s ":oil-save")
        (r ":oil-refresh")
        (q ":oil-close")
        (h ":oil-toggle-hidden")
        (i ":oil-toggle-git-ignored")
        (t ":oil-toggle-metadata")
        (m
          (y ":oil-yank")
          (x ":oil-cut")
          (p ":oil-paste")
          (c ":oil-clipboard-clear"))))))
