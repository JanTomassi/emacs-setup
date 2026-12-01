;;; init.el --- Lean Emacs setup for Rust, Leptos and web development -*- lexical-binding: t; -*-

;; Requires Emacs 30+ (preferably built with native compilation and Tree-sitter).
;; This is a standalone replacement, not a supplement to the old init.el.
;; Start once with network access so package.el can install missing packages.
;; External tools are NOT installed by this file. See the notes at the end.

;;; 1. Bootstrap and general performance

(require 'package)
(require 'cl-lib)
(require 'subr-x)

(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))
;; Normal Emacs startup already activates installed packages.  Also support
;; loading this file with emacs -Q -l /path/to/init.el.
(unless package--initialized
  (package-initialize))
(require 'use-package)
(add-to-list 'load-path (expand-file-name "src" user-emacs-directory))

;; Keep Customize's generated code out of the hand-written init file.
(setq custom-file (locate-user-emacs-file "custom.el"))
(when (file-readable-p custom-file)
  (load custom-file 'noerror 'nomessage))

;; Moderate GC threshold and larger chunks for language-server output.
;; Avoid setting a huge GC threshold permanently or disabling GC.
(setq gc-cons-threshold (* 32 1024 1024)
      read-process-output-max (* 1024 1024)
      inhibit-startup-screen t
      frame-resize-pixelwise t)

;;; 2. UI, fonts and navigation

(defvar my-monofont "monospace 12"
  "Monospace font used for graphical Emacs frames.")

(defun my-update-ui-font (font)
  "Apply FONT to current and future graphical frames."
  (setf (alist-get 'font default-frame-alist) font)
  (dolist (frame (frame-list))
    (when (display-graphic-p frame)
      (set-frame-font font nil (list frame)))))

(defun my/font-watcher (_symbol newval operation where)
  "Apply global changes to `my-monofont'."
  (when (and (eq operation 'set) (null where) (stringp newval))
    (my-update-ui-font newval)))

(my-update-ui-font my-monofont)
(remove-variable-watcher 'my-monofont #'my/font-watcher)
(add-variable-watcher 'my-monofont #'my/font-watcher)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))
(column-number-mode 1)
(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode 1))

(setq scroll-margin 0
      scroll-conservatively 10
      mouse-wheel-progressive-speed nil
      mouse-wheel-follow-mouse t
      global-auto-revert-non-file-buffers nil
      auto-revert-remote-files nil)
(setq-default tab-width 8
              indent-tabs-mode nil)
(global-auto-revert-mode 1)

(defun my/prog-ui ()
  "Show relative line numbers and trailing whitespace in source buffers."
  (display-line-numbers-mode 1)
  (setq-local display-line-numbers 'relative
              show-trailing-whitespace t))
(add-hook 'prog-mode-hook #'my/prog-ui)

(use-package gruvbox-theme
  :ensure t
  :config
  (load-theme 'gruvbox-dark-hard t))

(use-package which-key
  :ensure nil
  :config
  (which-key-mode 1)
  (which-key-setup-side-window-right-bottom))

(use-package ace-window
  :ensure t
  :bind ("M-o" . ace-window))

(defun prev-window ()
  "Select the previous window."
  (interactive)
  (other-window -1))
(defun my/scroll-up-16 () (interactive) (scroll-up-line 16))
(defun my/scroll-down-16 () (interactive) (scroll-down-line 16))
(keymap-global-set "C-v" #'my/scroll-up-16)
(keymap-global-set "M-v" #'my/scroll-down-16)
(keymap-global-set "C-." #'other-window)
(keymap-global-set "C-," #'prev-window)
;; Replace the old dangling Treemacs binding with a useful symbol navigator.
(keymap-set prog-mode-map "M-t" #'consult-imenu)
(put 'set-goal-column 'disabled nil)

;;; 3. Persistent state and file safety

;; Private persistent storage rather than shared /tmp backup filenames.
(let ((backup-dir (locate-user-emacs-file "backups/"))
      (autosave-dir (locate-user-emacs-file "autosave/")))
  (dolist (dir (list backup-dir autosave-dir))
    (make-directory dir t)
    (set-file-modes dir #o700))
  (setq backup-directory-alist `(("." . ,backup-dir))
        auto-save-file-name-transforms `((".*" ,autosave-dir t))))
(setq backup-by-copying t
      version-control t
      kept-new-versions 3
      kept-old-versions 2
      delete-old-versions t)

(use-package savehist
  :ensure nil
  :init (savehist-mode 1))
(use-package recentf
  :ensure nil
  :custom (recentf-max-saved-items 100)
  :init (recentf-mode 1))
(use-package saveplace
  :ensure nil
  :init (save-place-mode 1))

;;; 4. Minibuffer: Vertico, Orderless, Consult and Marginalia

(use-package vertico
  :ensure t
  :init (vertico-mode 1)
  :custom (vertico-count 15))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles partial-completion basic)))))

(use-package marginalia
  :ensure t
  :init (marginalia-mode 1))

(use-package consult
  :ensure t
  :bind (("M-<f5>" . find-file)
         ("<f10>" . consult-buffer)
         ("<S-f10>" . consult-recent-file)
         ("C-x b" . consult-buffer)
         ("C-c s" . consult-ripgrep)
         ("C-c i" . consult-imenu)
         ("M-g i" . consult-imenu)
         ("M-g f" . consult-flymake))
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))
;; Keep native M-x and C-s (incremental search). Vertico enhances M-x itself.

(use-package embark
  :ensure t
  :bind (("C-;" . embark-act)
         ("C-h B" . embark-bindings)))
(use-package embark-consult
  :ensure t
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;;; 5. In-buffer completion: Corfu + Cape

(defun my/code-completion ()
  "Enable popup completion only where it is supported and useful."
  ;; Emacs 30 terminal frames cannot display Corfu's child frames without
  ;; an extra package. Native completion remains available via C-M-i.
  (if (or (display-graphic-p) (>= emacs-major-version 31))
      (corfu-mode 1)
    (when (fboundp 'completion-preview-mode)
      (completion-preview-mode 1))))

(use-package corfu
  :ensure t
  :commands corfu-mode
  :hook ((prog-mode text-mode) . my/code-completion)
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.25)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  (corfu-preselect 'prompt)
  :bind (:map corfu-map
              ("TAB" . corfu-insert)
              ("<tab>" . corfu-insert))
  :config
  (corfu-popupinfo-mode 1)
  (setq corfu-popupinfo-delay '(0.5 . 0.2)))
;; Text buffers retain manual completion (and snippets where applicable), but
;; do not issue automatic completion requests.
(defun my/text-completion-settings ()
  "Do not automatically complete prose."
  (setq-local corfu-auto nil))
(add-hook 'text-mode-hook #'my/text-completion-settings)

(use-package cape
  :ensure t
  :commands (cape-file cape-dabbrev)
  :init
  (defun my/add-completion-fallbacks ()
    "Add fallback CAPFs, preserving major-mode and LSP completion priority."
    (add-hook 'completion-at-point-functions #'cape-file t t)
    (add-hook 'completion-at-point-functions #'cape-dabbrev t t))
  (add-hook 'prog-mode-hook #'my/add-completion-fallbacks)
  (add-hook 'eglot-managed-mode-hook #'my/add-completion-fallbacks))

(use-package yasnippet
  :ensure t
  :hook ((prog-mode org-mode LaTeX-mode) . yas-minor-mode)
  :config (yas-reload-all))
(use-package yasnippet-snippets
  :ensure t
  :after yasnippet
  :demand t)

;;; 6. Syntax modes and Tree-sitter

;; rust-mode is the fallback when the native Rust grammar is unavailable.
(use-package rust-mode
  :ensure t
  :mode ("\\.rs\\'" . rust-mode)
  :custom (rust-format-on-save nil))
(use-package typescript-mode
  :ensure t
  :mode ("\\.ts\\'" . typescript-mode))
(use-package yaml-mode :ensure t :mode "\\.ya?ml\\'")
(use-package markdown-mode :ensure t :mode "\\.md\\'")
(use-package dockerfile-mode
  :ensure t
  :mode ("\\(?:\\`\\|/\\)Dockerfile\\(?:\\..*\\)?\\'" . dockerfile-mode))
(use-package toml-mode :ensure t :mode "\\.toml\\'")

(use-package treesit-auto
  :ensure t
  :if (and (fboundp 'treesit-available-p) (treesit-available-p))
  :custom (treesit-auto-install 'prompt)
  :config
  ;; Leave C/C++ on classic modes to preserve your existing CC-mode offsets.
  ;; Leave Svelte and mixed-language templates to their dedicated modes.
  (setq treesit-auto-langs
        '(bash css dockerfile go html javascript json markdown python rust
          toml tsx typescript yaml))
  (treesit-auto-add-to-auto-mode-alist treesit-auto-langs)
  (global-treesit-auto-mode 1))

;; Use the dedicated TSX mode if its parsers exist; otherwise use web-mode.
(defun my/tsx-mode ()
  "Select a TSX major mode with a safe fallback."
  (interactive)
  (if (and (fboundp 'tsx-ts-mode)
           (fboundp 'treesit-ready-p)
           (treesit-ready-p 'tsx t)
           (treesit-ready-p 'typescript t))
      (tsx-ts-mode)
    (web-mode)))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . my/tsx-mode))

;;; 7. Eglot and native diagnostics

(defun my/eglot-if-available (executable)
  "Start Eglot only when EXECUTABLE is available on the local PATH."
  (when (and (not (file-remote-p default-directory))
             (executable-find executable))
    (eglot-ensure)))

(defun my/rust-lsp () (my/eglot-if-available "rust-analyzer"))
(defun my/python-lsp () (my/eglot-if-available "pyright-langserver"))
(defun my/js-lsp () (my/eglot-if-available "typescript-language-server"))
(defun my/css-lsp () (my/eglot-if-available "vscode-css-language-server"))
(defun my/html-lsp () (my/eglot-if-available "vscode-html-language-server"))
(defun my/json-lsp () (my/eglot-if-available "vscode-json-language-server"))
(defun my/svelte-lsp () (my/eglot-if-available "svelteserver"))
(defun my/clang-lsp () (my/eglot-if-available "clangd"))
(defun my/go-lsp () (my/eglot-if-available "gopls"))

(use-package eglot
  :ensure nil
  :commands (eglot eglot-ensure eglot-format-buffer)
  :hook (((rust-mode rust-ts-mode) . my/rust-lsp)
         ((python-mode python-ts-mode) . my/python-lsp)
         ((js-mode js-ts-mode typescript-mode typescript-ts-mode tsx-ts-mode) . my/js-lsp)
         ((css-mode css-ts-mode) . my/css-lsp)
         ((html-mode html-ts-mode) . my/html-lsp)
         ((json-mode json-ts-mode) . my/json-lsp)
         (svelte-mode . my/svelte-lsp)
         ((c-mode c++-mode c-ts-mode c++-ts-mode) . my/clang-lsp)
         ((go-mode go-ts-mode) . my/go-lsp))
  :custom
  (eglot-autoshutdown t)
  (eglot-sync-connect 0)
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c L a" . eglot-code-actions)
              ("C-c L f" . eglot-format-buffer))
  :config
  ;; New Eglot versions use a plist; retain compatibility with older releases.
  (cond ((boundp 'eglot-events-buffer-config)
         (setq eglot-events-buffer-config '(:size 0)))
        ((boundp 'eglot-events-buffer-size)
         (setq eglot-events-buffer-size 0)))
  (dolist (entry '(((rust-mode rust-ts-mode) . ("rust-analyzer"))
                   ((python-mode python-ts-mode) . ("pyright-langserver" "--stdio"))
                   ((js-mode js-ts-mode typescript-mode typescript-ts-mode tsx-ts-mode)
                    . ("typescript-language-server" "--stdio"))
                   ((css-mode css-ts-mode) . ("vscode-css-language-server" "--stdio"))
                   ((html-mode html-ts-mode) . ("vscode-html-language-server" "--stdio"))
                   ((json-mode json-ts-mode) . ("vscode-json-language-server" "--stdio"))
                   (svelte-mode . ("svelteserver" "--stdio"))))
    (add-to-list 'eglot-server-programs entry)))
;; Eglot supplies its diagnostics through Flymake. No global external checkers.
(use-package flymake
  :ensure nil
  :bind (("M-g d" . flymake-show-buffer-diagnostics)
         ("C-c L n" . flymake-goto-next-error)
         ("C-c L p" . flymake-goto-prev-error)))
(use-package eldoc
  :ensure nil
  :custom (eldoc-idle-delay 0.5))

;;; 8. Rust, Cargo and Leptos workflows

;; Keep rust-analyzer's normal diagnostics, build scripts and proc macros.
;; Put project-specific features, targets and Leptos formatting settings in
;; .dir-locals.el; never force all-features or a WASM target for all projects.
;; Example for a Leptos project (a separate .dir-locals.el, not this init):
;; ((nil . ((eglot-workspace-configuration .
;;           (:rust-analyzer
;;            (:numThreads 4 :cachePriming (:numThreads 2)
;;             :rustfmt (:overrideCommand ["leptosfmt" "--stdin" "--rustfmt"])))))))
;; Set :checkOnSave :json-false in that plist only if your build watcher
;; already provides compiler diagnostics and you accept losing on-save LSP checks.
;; Set edition in the project's rustfmt.toml, e.g. edition = "2024".

(require 'project)
(defun my/cargo-directory ()
  "Find a Cargo directory, preferring the Emacs project root if applicable."
  (let* ((project (project-current nil))
         (root (and project (project-root project))))
    (or (and root (file-exists-p (expand-file-name "Cargo.toml" root)) root)
        (locate-dominating-file default-directory "Cargo.toml")
        (user-error "No Cargo.toml found in this project"))))

(defun my/cargo-run (command)
  "Run COMMAND in a Cargo project with its own compilation buffer."
  (require 'compile)
  (let* ((default-directory (my/cargo-directory))
         (project-name (file-name-nondirectory
                        (directory-file-name default-directory))))
    (compilation-start command 'compilation-mode
                       (lambda (_mode) (format "*%s: %s*" project-name command)))))
(defun my/cargo-check () (interactive) (my/cargo-run "cargo check"))
(defun my/cargo-test () (interactive) (my/cargo-run "cargo test"))
(defun my/cargo-clippy () (interactive) (my/cargo-run "cargo clippy"))
(defun my/cargo-build () (interactive) (my/cargo-run "cargo build"))
(defun my/leptos-watch () (interactive) (my/cargo-run "cargo leptos watch"))
(defun my/cargo-command (command)
  "Run a custom Cargo COMMAND in the project."
  (interactive (list (read-shell-command "Cargo command: " "cargo ")))
  (my/cargo-run command))
(defvar-keymap my/rust-command-map
  :doc "Rust and Leptos commands."
  "c" #'my/cargo-check "t" #'my/cargo-test "l" #'my/cargo-clippy
  "b" #'my/cargo-build "w" #'my/leptos-watch "x" #'my/cargo-command)
(keymap-global-set "C-c R" my/rust-command-map)

;; Cargo's `file:line:column` diagnostic is preceded by an arrow.
;; Make the location navigable on Emacs versions lacking a Rust-specific rule.
(with-eval-after-load 'compile
  (add-to-list 'compilation-error-regexp-alist-alist
               '(my/rust-location "^[ \t]*-->[ \t]+\\(.+?\\):\\([0-9]+\\):\\([0-9]+\\)[ \t]*$" 1 2 3))
  (add-to-list 'compilation-error-regexp-alist 'my/rust-location t))

(use-package dape
  :ensure t
  :commands dape)
;; Configure CodeLLDB's executable/adapter in Dape when installed; no bundled
;; debugger download or automatic launch. Use M-x dape to select a configuration.

;;; 9. Web, formatting and project-local ESLint

(use-package web-mode
  :ensure t
  :mode ("\\.\\(?:liquid\\|jsx\\|jinja2?\\|j2\\|vue\\)\\'" . web-mode))
(use-package svelte-mode
  :ensure t
  :mode ("\\.svelte\\'" . svelte-mode))
(use-package emmet-mode
  :ensure t
  :hook ((html-mode html-ts-mode web-mode css-mode css-ts-mode) . emmet-mode))

(use-package apheleia
  :ensure t
  :commands (apheleia-format-buffer apheleia-mode))
;; No global format-on-save: Eglot and Apheleia should not both format a file.
;; For Rust/Leptos use Eglot with the appropriate project rustfmt override.
;; For CSS/JS/etc. use M-x apheleia-format-buffer or opt in to apheleia-mode.
(defun my/format-buffer ()
  "Format through the active language server, or Apheleia otherwise."
  (interactive)
  (if (and (fboundp 'eglot-managed-p) (eglot-managed-p))
      (eglot-format-buffer)
    (call-interactively #'apheleia-format-buffer)))
(keymap-global-set "C-c f" #'my/format-buffer)

(defun jan/find-local-eslint ()
  "Find the nearest project-local executable ESLint."
  (when-let* ((root (locate-dominating-file
                     default-directory "node_modules/.bin/eslint"))
              (eslint (expand-file-name "node_modules/.bin/eslint" root)))
    (when (file-executable-p eslint) eslint)))
(defun jan/eslint-buffer ()
  "Run project-local ESLint on the current saved file, on demand."
  (interactive)
  (unless buffer-file-name (user-error "This buffer is not visiting a file"))
  (when (buffer-modified-p) (user-error "Save the buffer before running ESLint"))
  (let* ((eslint (or (jan/find-local-eslint) (user-error "No project-local ESLint found")))
         (default-directory (locate-dominating-file default-directory "node_modules/.bin/eslint")))
    (compile (concat (shell-quote-argument eslint) " "
                     (shell-quote-argument buffer-file-name)))))
(keymap-global-set "C-c L e" #'jan/eslint-buffer)
;; ESLint is intentionally on-demand instead of running a second global checker.

;;; 10. Other languages and project conventions

(use-package editorconfig
  :ensure nil
  :init (editorconfig-mode 1))
(use-package pyvenv :ensure t :commands (pyvenv-activate pyvenv-workon pyvenv-deactivate))
(use-package tex :ensure auctex :defer t)
(use-package zig-mode
  :ensure t
  :mode "\\.zig\\'"
  :custom (zig-zig-bin (expand-file-name "~/.zvm/bin/zig"))
  :hook (zig-mode . subword-mode))
(use-package glsl-mode
  :ensure t
  :mode "\\.\\(?:glsl\\|vert\\|frag\\|geom\\|comp\\)\\'")

(defun my/cc-style ()
  "Preserve the previous CC-mode indentation offsets."
  (c-set-offset 'inextern-lang 0)
  (c-set-offset 'innamespace 0))
(add-hook 'c-mode-common-hook #'my/cc-style)
(add-hook 'c++-mode-hook #'subword-mode)

;; Preserve folding shortcuts in the C/C++ modes where you used them.
(use-package hideshow
  :ensure nil
  :hook ((c-mode c++-mode) . hs-minor-mode)
  :bind (:map hs-minor-mode-map
              ("C-' c" . hs-hide-block)
              ("C-' o" . hs-show-block)))
;; Tree-sitter folding is available separately and is enabled manually.
(use-package treesit-fold
  :ensure t
  :commands treesit-fold-mode)

;;; 11. Git, terminals and editing

(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))
(use-package diff-hl
  :ensure t
  :hook ((prog-mode . diff-hl-mode)
         (magit-post-refresh . diff-hl-magit-post-refresh)))
;; Keep an external terminal/tmux for heavy builds and OpenCode if desired.
(use-package eat
  :ensure t
  :commands eat
  :bind ("C-z" . eat)
  :custom (eat-shell "/bin/zsh"))

(use-package multiple-cursors
  :ensure t
  :init (setq mc/list-file (locate-user-emacs-file "mc-lists.el"))
  :bind (("C-S-c C-S-c" . mc/edit-lines)
         ("C-c m n" . mc/mark-next-like-this)
         ("C-c m p" . mc/mark-previous-like-this)
         ("C-c m a" . mc/mark-all-like-this)
         ("C-c m d" . mc/mark-all-dwim)
         ("C-c m s" . mc/skip-to-next-like-this)
         ("C-c m S" . mc/skip-to-previous-like-this)
         ("C-c m u" . mc/unmark-next-like-this)
         ("C-c m U" . mc/unmark-previous-like-this)
         ("C-c m l" . mc/edit-lines)
         ("C-c m b" . mc/edit-beginnings-of-lines)
         ("C-c m e" . mc/edit-ends-of-lines)
         ("C-c m r" . set-rectangular-region-anchor)
         ("C-c m i" . mc/insert-numbers)
         ("C-c m L" . mc/insert-letters)
         ("C-S-<mouse-1>" . mc/add-cursor-on-click))
  :config (define-key mc/keymap (kbd "<return>") nil))

;;; 12. Org mode -- preserve existing agenda, journal and export settings

(use-package org
  :ensure nil
  :bind (("C-c a" . org-agenda)
         ("C-c l" . org-store-link))
  :custom
  (org-agenda-files (mapcar (lambda (file) (expand-file-name file "~/org-agenda/"))
                           '("todo.org" "notes.org" "journal.org" "agenda.org")))
  (org-default-notes-file (expand-file-name "~/org-agenda/notes.org"))
  (org-priority-highest ?A)
  (org-priority-default ?C)
  (org-priority-lowest ?E)
  (org-latex-prefer-user-labels t)
  (org-latex-src-block-backend 'listings)
  (org-latex-listings-options
   '(("backgroundcolor" . "\\color{white}")
     ("commentstyle" . "\\color{gray}")
     ("keywordstyle" . "\\color{orange}")
     ("numberstyle" . "\\tiny\\color{gray}")
     ("stringstyle" . "\\color{olive}")
     ("basicstyle" . "\\ttfamily\\footnotesize")
     ("breakatwhitespace" . "false") ("breaklines" . "true")
     ("captionpos" . "b") ("keepspaces" . "true")
     ("numbers" . "left") ("numbersep" . "5pt")
     ("showspaces" . "false") ("showstringspaces" . "false")
     ("showtabs" . "false") ("tabsize" . "2")))
  :config
  (org-babel-do-load-languages 'org-babel-load-languages '((python . t))))

(use-package org-journal
  :ensure t
  :commands (org-journal-new-entry org-journal-open-current-journal-file)
  :custom (org-journal-dir (expand-file-name "~/docs/journal/"))
  (org-journal-file-type 'weekly))
(use-package org-ref :ensure t :after org :defer t)
(use-package org-bullets :ensure t :hook (org-mode . org-bullets-mode))
(use-package org-fancy-priorities
  :ensure t
  :hook (org-mode . org-fancy-priorities-mode)
  :custom (org-fancy-priorities-list '("🔴" "🟠" "🟡" "🟢" "🔵")))

;;; 13. External dependencies (install only the ones you use)
;; Rust: rustup component add rust-analyzer rustfmt clippy
;; Leptos: cargo install --locked leptosfmt; cargo install --locked cargo-leptos
;; Search: sudo pacman -S ripgrep
;; Tree-sitter grammar installation: git and a C/C++ compiler (base-devel).
;; Python: npm install -g pyright
;; Web: npm install -g typescript typescript-language-server vscode-langservers-extracted svelte-language-server
;; Prettier/ESLint: install in the relevant frontend project, not globally.
;; C/C++: sudo pacman -S clang
;; Go: install gopls if needed.
;; Debugging: install CodeLLDB separately and configure Dape.
;; Experimental RSX highlighting (rstml-ts-mode) deliberately not installed:
;; ordinary rust-ts-mode remains the stable default. Leptos macro formatting is
;; handled by the project-local leptosfmt override described in section 8.

(provide 'init)
;;; init.el ends here
