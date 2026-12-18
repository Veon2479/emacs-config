;;; init-modes.el --- Major mode configuration -*- lexical-binding: t; -*-

(use-package treesit
  :ensure nil

  :custom
  (treesit-enabled-modes t)
  (treesit-auto-install-grammar 'ask)

  )

(use-package treesit-fold
  :ensure t
  :demand t

  :diminish treesit-fold-mode

  :config
  (global-treesit-fold-indicators-mode t)
  (setq treesit-fold-line-count-show t)

  :hook
  ((python-ts-mode . treesit-fold-close-all))

  )


(use-package reveal
  :diminish reveal-mode
  :hook (prog-mode . reveal-mode)
  )



(use-package dotenv-mode
  :ensure t
  :defer t
  :mode ("\\.env\\..*\\'" "\\.versions\\'")
  )

(use-package nix-ts-mode :ensure t :defer t :mode "\\.nix\\'")


;; (use-package docker-compose-mode :ensure t :defer t)


(use-package yaml-ts-mode
  :ensure nil
  :defer t

  :mode "\\.ya?ml\\'"
  )


(define-derived-mode docker-compose-ts-mode yaml-ts-mode "Compose")

(add-to-list 'auto-mode-alist
             '("\\(?:docker-\\)?compose\\(?:\\.[^/]*\\)?\\.ya?ml\\'" . docker-compose-ts-mode))



(use-package markdown-ts-mode
  :ensure nil
  :defer t

  :mode "\\.\\(?:md\\|markdown\\|mdx\\)\\'"
  )

(use-package json-ts-mode
  :ensure t
  :defer t
  :mode "\\.json\\..*\\'"
  )



(use-package color :defer t)

(defun my/csv-highlight (&optional separator)
  (interactive (list (when current-prefix-arg (read-char "Separator: "))))
  (font-lock-mode 1)
  (let* ((separator (or separator ?\,))
         (n (count-matches (string separator) (pos-bol) (pos-eol)))
         (colors (cl-loop for i from 0 to 1.0 by (/ 2.0 n)
                          collect (apply #'color-rgb-to-hex
                                         (color-hsl-to-rgb i 0.3 0.5)))))
    (cl-loop for i from 2 to n by 2
             for c in colors
             for r = (format "^\\([^%c\n]+%c\\)\\{%d\\}" separator separator i)
             do (font-lock-add-keywords nil `((,r (1 '(face (:foreground ,c)))))))))

(use-package csv-mode
  :ensure t
  :defer t

  :hook
  (csv-mode . my/csv-highlight)
  )

;; (add-to-list 'major-mode-remap-alist '(js-json-mode . json-ts-mode))
;; (use-package json-ts-mode
;;   :ensure nil
;;   :init
;;   (add-to-list 'major-mode-remap-alist '(js-json-mode . json-ts-mode)))

(provide 'init-lang-modes)
