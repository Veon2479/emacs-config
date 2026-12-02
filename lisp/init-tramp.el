;;; init-modes.el --- Major mode configuration -*- lexical-binding: t; -*-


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



(provide 'init-tramp)
