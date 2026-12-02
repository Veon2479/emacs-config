;;; init-modes.el --- Major mode configuration -*- lexical-binding: t; -*-

(use-package diminish :ensure t)


(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode)
  )


(use-package blamer
  :ensure t
  :defer t

  :bind
  (("C-c g" . blamer-mode))

  )

(use-package breadcrumb
  :ensure t
  :config
  (breadcrumb-mode t)
  )

(use-package symbol-overlay :ensure t :defer t)


(defvar highlight-codetags-keywords
  '(("\\<\\(TODO\\|FIXME\\|BUG\\|XXX\\)\\>" 1 font-lock-warning-face prepend)
    ("\\<\\(NOTE\\|HACK\\)\\>" 1 font-lock-doc-face prepend)))

(define-minor-mode highlight-codetags-mode
  "Highlight codetags like TODO, FIXME..."
  :global nil
  (if highlight-codetags-mode
      (font-lock-add-keywords nil highlight-codetags-keywords)
    (font-lock-remove-keywords nil highlight-codetags-keywords))

  ;; Fontify the current buffer
  (when (bound-and-true-p font-lock-mode)
    (if (fboundp 'font-lock-flush)
        (font-lock-flush)
      (with-no-warnings (font-lock-fontify-buffer)))))

(add-hook 'prog-mode-hook #'highlight-codetags-mode)



(provide 'init-common-modes)
