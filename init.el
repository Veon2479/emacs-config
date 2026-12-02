;;; -*- lexical-binding: t -*-

;; put all customize-related code into separate file instead of init.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

(add-to-list 'load-path "~/.emacs.d/faces/")
(require 'kate-faces)

(add-to-list 'custom-theme-load-path "~/.emacs.d/themes/")
(load-theme 'leaf-dark t)

(setq package-archives '(
			 ("GNU ELPA"     . "https://elpa.gnu.org/packages/")
			 ("MELPA"        . "https://melpa.org/packages/")
			 ("ORG"          . "https://orgmode.org/elpa/")
			 ("MELPA Stable" . "https://stable.melpa.org/packages/")
			 ("nongnu"       . "https://elpa.nongnu.org/nongnu/")
			 )
      package-archive-priorities '(
				   ("GNU ELPA"     . 20)
				   ("MELPA"        . 15)
				   ("ORG"          . 10)
				   ("MELPA Stable" . 5)
				   ("nongnu"       . 0)
				   )
      )
(package-initialize)


;; refresh package contents before any installation
(defun my/package-refresh-before-install (orig-fun &rest args)
  (package-refresh-contents)
  (apply orig-fun args))
(advice-add 'package-install :around #'my/package-refresh-before-install)

(use-package gnu-elpa-keyring-update :ensure t :defer t)

(use-package auto-package-update
  :ensure t

  :custom
  (auto-package-update-interval 7)
  (auto-package-update-prompt-before-update t)
  (auto-package-update-hide-results t)

  :config
  (auto-package-update-at-time "14:00")
  )


(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))


(use-package diminish :ensure t)


(use-package no-littering
  :ensure t
  :defer nil

  :config
  (setq auto-save-file-name-transforms
        `((".*" ,(no-littering-expand-var-file-name "auto-save/") t)))

  )

;; backups: reuse your local backup-directory-alist for remote too
;; (setq tramp-backup-directory-alist backup-directory-alist)
(setq backup-directory-alist '(("." . "~/.emacs.d/tmp")))
(setq tramp-backup-directory-alist nil)

;; when opening files with emacsclient, use existing emacs window
(use-package server
  :ensure nil
  :config
  (unless (server-running-p) (server-start)))

(setq blink-cursor-mode nil)
(setq inhibit-startup-screen t)
(setq column-number-mode t)
(setq display-line-numbers t)
(setq initial-buffer-choice t)
(global-display-line-numbers-mode)
(cua-mode)
(global-auto-revert-mode t)
(global-set-key (kbd "<f5>") #'revert-buffer)
(setq use-short-answers t)  ;; use y/n instead of yes/no when prompted
(tool-bar-mode -1)
(frame-parameter nil 'client) ;; fix KDE window grouping when using emacsclient and pinning
(setq vc-display-status nil)
(setq-default truncate-lines nil
	      word-wrap t);; do not break tokens, wrap lines around whitespaces
(electric-pair-mode 1)
(custom-set-faces '(delete-selection-replacement ((t nil)))) ;; remove weird selection after replacement

(use-package reverse-im
  :ensure t
  :demand t

  :custom
  (reverse-im-input-methods '("belarusian" "russian-computer"))

  :config
  (reverse-im-mode t)
  )

(setq scroll-conservatively 10
      scroll-margin 15)

;; advanced autocompletion
(use-package corfu
  :ensure t)

(use-package emacs

  :custom

  ;; Enable indentation+completion using the TAB key.
  ;; `completion-at-point' is often bound to M-TAB.
  (tab-always-indent 'complete)

  ;; Emacs 30 and newer: Disable Ispell completion function.
  ;; Try `cape-dict' as an alternative.
  (text-mode-ispell-word-completion nil)

  ;; Hide commands in M-x which do not apply to the current mode.  Corfu
  ;; commands are hidden, since they are not used via M-x. This setting is
  ;; useful beyond Corfu.
  (read-extended-command-predicate #'command-completion-default-include-p))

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
	   ("Markdown" (mode . markdown-mode))
	   ("Make" (derived-mode . makefile-gmake-mode))
	   ("Docker" (or (derived-mode . docker-compose-ts-mode)
			 (derived-mode . dockerfile-ts-mode)))
	   ("YAML" (derived-mode . yaml-ts-mode))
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


(with-eval-after-load 'dired
  (define-key dired-mode-map [mouse-2] #'dired-find-file))

;; (setq auto-save-list-file-prefix "~/.emacs.d/autosave/")
;; (setq auto-save-file-name-transforms  '((".*" "~/.emacs.d/autosave/" t)))

;;configure LSP-related things

(use-package dotenv-mode
  :ensure t
  :defer t
  :mode ("\\.env\\..*\\'" "\\.versions\\'")
  )

;; (use-package docker-compose-mode :ensure t :defer t)

(use-package nix-ts-mode :ensure t :defer t :mode "\\.nix\\'")

(define-derived-mode docker-compose-ts-mode yaml-ts-mode "Compose")

(add-to-list 'auto-mode-alist
             '("\\(?:docker-\\)?compose\\(?:\\.[^/]*\\)?\\.ya?ml\\'" . docker-compose-ts-mode))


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


(use-package yaml-ts-mode
  :ensure nil
  :defer t

  :mode "\\.ya?ml\\'"
  )

(use-package markdown-ts-mode
  :ensure nil
  :defer t

  :mode "\\.\\(?:md\\|markdown\\|mdx\\)\\'"
  )


(use-package csv-mode
  :ensure t
  :defer t

  :hook
  (csv-mode . my/csv-highlight)
  )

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

(add-to-list 'major-mode-remap-alist '(js-json-mode . json-ts-mode))

;; in order to upgrade eglot to latest version manually https://www.gnu.org/software/emacs/manual/html_node/eglot/Getting-the-latest-version.html
(use-package eglot
  :ensure t
  :defer t

  :init
  (setq eglot-max-file-watches most-positive-fixnum)

  :hook
  (prog-mode . eglot-ensure)

  :config
  ;; (add-to-list 'eglot-server-programs
  ;; 	       `(python-ts-mode . ,(eglot-alternatives '(("pylsp" "--check-parent-process")))))

  (add-to-list 'eglot-server-programs
               '(python-ts-mode . ("basedpyright-langserver" "--stdio")))

  (add-to-list 'eglot-server-programs
               '(json-ts-mode . ("vscode-json-languageserver" "--stdio"
				 :initializationOptions (:provideFormatter t))))
  (add-to-list 'eglot-server-programs
	       '(docker-compose-ts-mode . ("docker-compose-langserver" "start" "--stdio")))

  ;; https://github.com/owenrumney/make-ls
  (add-to-list 'eglot-server-programs
	       '(makefile-gmake-mode . ("make-ls")))

  (setq-default eglot-workspace-configuration
		'(
		  ;; basedpyright-langserver
		  :basedpyright
		  (
		   :allowedUntypedLibraries ["mercantile" "rasterio" "rmt"] ;; does not work?
		   :typeCheckingMode "recommended"
		   :analysis
		   (
		    :autoImportCompletions :json-false
		    :diagnosticMode "workspace"
		    :diagnosticSeverityOverrides
		    (
		     :reportAny "none"
		     :reportImplicitStringConcatenation "none"
		     :reportImplicitAbstractClass "hint"
		     :reportMissingTypeArgument "hint"
		     :reportUnusedCallResult "none"
		     :reportMissingTypeStubs "hint"
		     )
		    )
		   )

		  ;; vscode-json-language-server
		  :json.format
		  (:enable t
			   :tabSize 2
			   :insertSpaces t
			   :indentSize 2
			   :insertFinalNewline t
			   :keepLines :json-false)

		  :json.validate
		  (:enable t)))
  )
(setq flymake-fringe-indicator-position 'right-fringe)
;; (setq flymake-indicator-type 'margins)


(add-hook 'write-file-hooks 'delete-trailing-whitespace)


(use-package apheleia
  :ensure t
  :defer nil

  :diminish apheleia-mode

  :config

  (setf (alist-get 'isort apheleia-formatters)
        '("isort"
          "--line-length" "120"
          "--no-sections"
          "--order-by-type"
          "--lines-between-types" "1"
          "--lines-after-imports" "2"
          "-"))

  (setf (alist-get 'autopep8 apheleia-formatters)
        '("autopep8"
          "--max-line-length" "160"
          "-"))

  (setf (alist-get 'python-ts-mode apheleia-mode-alist) '(autopep8 isort))

  (setf (alist-get 'prettier apheleia-formatters)
        '("prettier"
	  "--tab-width" "4"
	  "--stdin-filepath" filepath))
  (setf (alist-get 'json-ts-mode apheleia-mode-alist) '(prettier))

  (setf (alist-get 'prettier-yaml apheleia-formatters)
	'("prettier"
	  "--parser" "yaml"
	  "--tab-width" "2"
	  "--use-tabs" "false"))
  ;; (setf (alist-get 'docker-compose-mode apheleia-mode-alist) '(prettier-yaml))

  (setq apheleia-remote-algorithm 'local)
  (apheleia-global-mode t)

  )

(global-set-key (kbd "C-/") #'comment-line)

(use-package symbol-overlay :ensure t :defer t)


(defun my/kio-fuse/sftp->ssh (rest)
  (if (string-match "\\([^/@]+@[^/:]+\\)\\(?::\\([0-9]+\\)\\)?/\\(.*\\)" rest)
      (let ((userhost (match-string 1 rest))
            (port     (match-string 2 rest))
            (fpath    (match-string 3 rest)))
        (format "/ssh:%s%s:/%s"
                userhost
                (if (and port (not (string= port "22"))) (concat "#" port) "")
                fpath))
    nil))

(defun my/kio-fuse->tramp (path)
  "Translate kio-fuse based path to TRAMP-compatible direct path in order to bypass locally mounted remote fs access"
  (if (string-match "/run/user/[0-9]+/kio-fuse[^/]*/\\([^/]+\\)/\\(.*\\)" path)
      (let* ((proto (match-string 1 path))
             (rest  (match-string 2 path))
             (result
              (pcase proto
                ("sftp" (my/kio-fuse/sftp->ssh rest))
                (_ nil))))
        (or result path))
    path))

(defun my/find-file-noselect-kio-redirect (orig-fn filename &rest args)
  (apply orig-fn (my/kio-fuse->tramp filename) args))

(advice-add 'find-file-noselect :around #'my/find-file-noselect-kio-redirect)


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
