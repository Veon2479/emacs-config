;;; -*- lexical-binding: t -*-

;; put all customize-related code into separate file instead of init.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)


(add-to-list 'custom-theme-load-path "~/.emacs.d/themes/")
(load-theme 'leaf-dark t)


(add-to-list 'load-path "~/.emacs.d/faces/")
(require 'kate-faces)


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


(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(dolist (feature '(init-common-modes
                   init-lang-modes
                   init-analyzers
                   init-tramp
                   init-sidebar))
  (require feature))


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

(with-eval-after-load 'dired
  (define-key dired-mode-map [mouse-2] #'dired-find-file))

;; (setq auto-save-list-file-prefix "~/.emacs.d/autosave/")
;; (setq auto-save-file-name-transforms  '((".*" "~/.emacs.d/autosave/" t)))



(add-hook 'write-file-hooks 'delete-trailing-whitespace)

(global-set-key (kbd "C-/") #'comment-line)
