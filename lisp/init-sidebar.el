;;; init-modes.el --- Major mode configuration -*- lexical-binding: t; -*-


(use-package ibuffer
  :ensure nil

  :preface
  (defun my/ibuffer-mouse-visit (event)
    (interactive "e")
    (mouse-set-point event)
    (call-interactively (key-binding (kbd "RET"))))

  :bind
  (:map ibuffer-name-map ("<mouse-1>" . my/ibuffer-mouse-visit))

  :custom
  (ibuffer-never-show-predicates '("^\\*"))
  (ibuffer-show-empty-filter-groups nil)

  :hook
  (ibuffer-mode . ibuffer-auto-mode)

  :config
  (setq ibuffer-saved-filter-groups
        '(("default"
	   ("Dired" (mode . dired-mode))
           ("Org" (mode . org-mode))
 	   ("JSON" (derived-mode . json-mode))
	   ("Markdown" (derived-mode . markdown-mode))
	   ("TOML" (derived-mode . toml-mode))
	   ("Make" (derived-mode . makefile-gmake-mode))
	   ("Docker" (or (derived-mode . docker-compose-ts-mode)
			 (derived-mode . dockerfile-ts-mode)))
	   ("YAML" (derived-mode . yaml-ts-mode))
	   ("Python" (derived-mode . python-mode))
           ("Code" (derived-mode . prog-mode))
	   )))
  (add-hook 'ibuffer-mode-hook
            (lambda ()
              (ibuffer-switch-to-saved-filter-groups "default")))
  )

(use-package ibuffer-sidebar
  :ensure t
  :demand t

  :preface
  (defun my/ibuffer-sidebar-resize (delta)
    (setq ibuffer-sidebar-width (max 10 (+ ibuffer-sidebar-width delta)))
    (ibuffer-sidebar-hide-sidebar)
    (ibuffer-sidebar-show-sidebar))

  (defun my/ibuffer-sidebar-increase-width ()
    (interactive)
    (my/ibuffer-sidebar-resize 1))

  (defun my/ibuffer-sidebar-decrease-width ()
    (interactive)
    (my/ibuffer-sidebar-resize -1))

  :bind
  (
   ("C-c b" . ibuffer-sidebar-toggle-sidebar)
   ("C-=" . my/ibuffer-sidebar-increase-width)
   ("C--" . my/ibuffer-sidebar-decrease-width)
   )

  :config
  (setq ibuffer-sidebar-width 16)
  (ibuffer-sidebar-show-sidebar)
  (add-hook 'server-after-make-frame-hook #'ibuffer-sidebar-show-sidebar)

  )


(provide 'init-sidebar)
