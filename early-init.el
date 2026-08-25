;;; early-init.el --- runs before package init and the first frame  -*- lexical-binding: t; -*-

;; Raise the GC ceiling for startup; `normal-gc-cons-threshold' is restored
;; after init via the hook at the bottom.
(defconst my/normal-gc-cons-threshold (* 32 1024 1024))
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold my/normal-gc-cons-threshold
                  gc-cons-percentage 0.1)))

;; LSP throughput: the 4KB default throttles rust-analyzer and gopls badly.
(setq read-process-output-max (* 4 1024 1024))

;; Don't let the frame resize as fonts/modes load.
(setq frame-inhibit-implied-resize t)

(setq inhibit-startup-screen t
      inhibit-startup-echo-area-message user-login-name
      initial-scratch-message nil)

;;; early-init.el ends here
