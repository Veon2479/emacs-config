;;; init-modes.el --- Major mode configuration -*- lexical-binding: t; -*-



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



(provide 'init-analyzers)
