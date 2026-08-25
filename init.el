(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/"))
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror)

(setq max-lisp-eval-depth 10000)

;; (load-theme 'spacemacs-light t)
(load-theme 'spacemacs-dark t)
;;(load-theme 'solarized t)

;; backup files
;;(setq backup-directory-alist `(("." . "~/.emacs.d/.backup")))
;;(setq backup-by-copying t)

(setq
 backup-by-copying t      ; don't clobber symlinks
 backup-directory-alist
 '(("." . "~/.emacs.d/backups"))    ; don't litter my fs tree
 delete-old-versions t
 kept-new-versions 6
 kept-old-versions 2
 version-control t)

;; disable auto save
(setq auto-save-default nil)

(use-package lsp-mode
  :ensure t
  :commands (lsp lsp-deferred)
  :hook ((go-mode . lsp-deferred)
	 (rust-mode . lsp-deferred)
	 ;; No Python server on PATH; re-enable once one is installed
	 ;; (e.g. `uv tool install basedpyright'). Left on, lsp-mode prompts
	 ;; on every .py buffer.
	 ;; (python-mode . lsp-deferred)
	 (zig-mode . lsp-deferred)
	 (solidity-mode . lsp-deferred)
	 (jtsx-typescript-mode . lsp-deferred)
	 (jtsx-tsx-mode . lsp-deferred)
	 (jtsx-jsx-mode . lsp-deferred)
	 (c++-mode . lsp-deferred)
	 (js-mode . lsp-deferred))
  :config
  (lsp-register-custom-settings
   '(("gopls.completeUnimported" t t)
     ("gopls.usePlaceholders" t t)
     ("gopls.deepCompletion" t t)
     ("gopls.staticcheck" t t)))
  )


;; lsp stuff
(setq lsp-response-timeout 10)  ; Increase timeout to 10 seconds
(setq lsp-signature-auto-activate nil)  ; Disable auto signature help
(setq lsp-idle-delay 0.6)  ; Increase delay before sending requests
(setq lsp-rust-analyzer-cargo-load-out-dirs-from-check t)
(setq lsp-rust-analyzer-experimental-proc-attr-macros t)
;; Bound to `message-log-max': nil / t / integer only.
(setq lsp-log-max 1000)


(with-eval-after-load 'lsp-mode
  (add-to-list 'lsp-language-id-configuration '(solidity-mode . "solidity"))
  (add-to-list 'lsp-language-id-configuration '("\\.sol$" . "solidity"))
  (lsp-register-client
   (make-lsp-client :new-connection (lsp-stdio-connection '("solidity-ls" "--stdio"))
                    :activation-fn (lsp-activate-on "solidity")
                    :notification-handlers
                    (ht ("textDocument/didOpen" #'ignore))
                    :server-id 'solidity)))

;; 54-crate workspaces blow past the default 2000.
(setq lsp-file-watch-threshold 5000)

;; Keep watchers off build output.
(with-eval-after-load 'lsp-mode
  (dolist (d '("[/\\\\]target\\'" "[/\\\\]node_modules\\'"
               "[/\\\\]zig-cache\\'" "[/\\\\]zig-out\\'"
               "[/\\\\]out\\'" "[/\\\\]cache\\'" "[/\\\\]artifacts\\'"))
    (add-to-list 'lsp-file-watch-ignored-directories d)))

;; --- tree-sitter ---
;; Grammars install to ~/.emacs.d/tree-sitter via
;; M-x treesit-install-language-grammar, or all at once with
;; M-x my/treesit-install-all.

;; Emacs 29.4 supports tree-sitter ABI 13-14 only. Grammars whose HEAD has
;; moved to ABI 15 must be pinned to an older tag or they fail to load.
(setq treesit-language-source-alist
      '((toml       "https://github.com/tree-sitter/tree-sitter-toml")
        (yaml       "https://github.com/ikatyang/tree-sitter-yaml")
        (dockerfile "https://github.com/camdencheek/tree-sitter-dockerfile")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "v0.21.4" "src")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (tsx        "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")))

(defun my/treesit-install-all ()
  "Install every grammar in `treesit-language-source-alist' that is missing."
  (interactive)
  (dolist (src treesit-language-source-alist)
    (unless (treesit-language-available-p (car src))
      (treesit-install-language-grammar (car src)))))

(dolist (m '((conf-toml-mode  . toml-ts-mode)
             (yaml-mode       . yaml-ts-mode)
             (dockerfile-mode . dockerfile-ts-mode)))
  (add-to-list 'major-mode-remap-alist m))

;; jtsx leaves `auto-mode-alist' to the user.
(use-package jtsx
  :ensure t
  :mode (("\\.jsx?\\'" . jtsx-jsx-mode)
         ("\\.tsx\\'"  . jtsx-tsx-mode)
         ("\\.ts\\'"   . jtsx-typescript-mode)))

(with-eval-after-load 'lsp-mode
  (dolist (m '((jtsx-tsx-mode        . "typescriptreact")
               (jtsx-typescript-mode . "typescript")
               (jtsx-jsx-mode        . "javascriptreact")))
    (add-to-list 'lsp-language-id-configuration m)))

(defun lsp-go-install-save-hooks ()
  (add-hook 'before-save-hook #'lsp-format-buffer t t)
  (add-hook 'before-save-hook #'lsp-organize-imports t t)
  )
(add-hook 'go-mode-hook #'lsp-go-install-save-hooks)

(use-package lsp-ui
  :ensure t
  :commands lsp-ui-mode)

(use-package company
  :ensure t
  :config
  ;; Optionally enable completion-as-you-type behavior.
  (setq company-idle-delay 0)
  (setq company-minimum-prefix-length 1))

;; Required for LSP snippet completions to expand. Without it lsp-mode still
;; advertises snippetSupport (yasnippet's autoloads make `yas-minor-mode'
;; fbound) and servers send `$0' placeholders that never get expanded.
(use-package yasnippet
  :ensure t
  :init (yas-global-mode 1))

;; --- git ---

(use-package magit
  :ensure t
  :bind (("C-x g" . magit-status)
         ("C-x M-g" . magit-dispatch))
  :config
  ;; Worktrees are the common case here; show them in the status buffer.
  (setq magit-diff-refine-hunk 'all))

;; --- minibuffer completion / navigation ---

(use-package vertico
  :ensure t
  :init (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :ensure t
  :init (marginalia-mode))

(use-package consult
  :ensure t
  :bind (("C-x b"   . consult-buffer)
         ("M-g g"   . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("C-c l"   . consult-line)
         ("C-c s"   . consult-ripgrep)
         ("C-c i"   . consult-imenu)))

(savehist-mode 1)
(save-place-mode 1)
(recentf-mode 1)
(setq recentf-max-saved-items 500)

;; Branch and worktree switching leaves stale buffers otherwise.
(global-auto-revert-mode 1)
(setq global-auto-revert-non-file-buffers t)

(use-package gotest
  :ensure t
  :after go-mode
  :bind (:map go-mode-map
              ("C-x C-t" . go-test-current-test)
              ("C-x C-b" . go-test-current-file)))

(defun gomode-on-save-hook ()
  ;; goimports as gofmt
  (setq tab-width 4 indent-tabs-mode t)
  (setq gofmt-command "goimports")
  (add-hook 'before-save-hook 'gofmt-before-save)
  ;; custom compile
  (if (not (string-match "go" compile-command))
      (set (make-local-variable 'compile-command)
	   "go build -v && go test -v && go vet"))
  (local-set-key (kbd "M-n") 'compile)
  )

(add-hook 'go-mode-hook 'gomode-on-save-hook)

;; end Go setup ;;

;; rust setup

(add-hook 'rust-mode-hook
          (lambda () (setq indent-tabs-mode nil)))

(setq rust-format-on-save t)
(setq lsp-rust-server 'rust-analyzer)

;; Give rust-analyzer its own target dir so its `cargo check' never contends
;; with a terminal `cargo build' for the target/ lock.
(setq lsp-rust-analyzer-cargo-target-dir "target/rust-analyzer")

;; Inlay hints. `lsp-inlay-hint-enable' is the master switch and also drives
;; rust-analyzer's typeHints.enable.
(setq lsp-inlay-hint-enable t
      lsp-rust-analyzer-display-chaining-hints t
      lsp-rust-analyzer-display-parameter-hints t
      lsp-rust-analyzer-closure-return-type-hints "with_block"
      lsp-rust-analyzer-hide-named-constructor t
      lsp-rust-analyzer-max-inlay-hint-length 30)

;; end rust setup

;; line numbers
(setq display-line-numbers-width-start t   ; size margin from the buffer's line count
      display-line-numbers-grow-only t)    ; never shrink it mid-session

(defvar my/line-numbers-exempt-modes
  '(eshell-mode shell-mode term-mode vterm-mode wl-summary-mode
    compilation-mode org-mode text-mode dired-mode pdf-view-mode
    image-mode doc-view-mode)
  "Major modes that should not display line numbers.")

(defun my/line-numbers-maybe-enable ()
  (unless (or (minibufferp)
              (memq major-mode my/line-numbers-exempt-modes)
              (string-prefix-p "*" (buffer-name)))
    (display-line-numbers-mode 1)))

(define-globalized-minor-mode my/global-line-numbers-mode
  display-line-numbers-mode my/line-numbers-maybe-enable)

(my/global-line-numbers-mode 1)

;; Set after `load-theme' so it wins over the theme's own spec.
(set-face-attribute 'line-number-current-line nil
                    :foreground "goldenrod" :weight 'bold)

(global-visual-line-mode t)
;; enable column number mode display
(column-number-mode t)

;; remove whitespace before save
(add-hook 'before-save-hook 'delete-trailing-whitespace)

;; move lines faster
(global-set-key (kbd "C-n")
		(lambda () (interactive) (forward-line 10)))
(global-set-key (kbd "C-p")
		(lambda () (interactive) (forward-line -10)))

(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)


;; ZIG

;; zls is on PATH; set lsp-zig-zls-executable here if that ever changes.
