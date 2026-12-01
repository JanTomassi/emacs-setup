;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-
;;; Commentary: this file is my personal init config



(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("18a1d83b4e16993189749494d75e6adb0e15452c80c431aca4a867bcc8890ca9"
     "51fa6edfd6c8a4defc2681e4c438caf24908854c12ea12a1fbfd4d055a9647a3"
     "75b371fce3c9e6b1482ba10c883e2fb813f2cc1c88be0b8a1099773eb78a7176"
     "8363207a952efb78e917230f5a4d3326b2916c63237c1f61d7e5fe07def8d378"
     "a5270d86fac30303c5910be7403467662d7601b821af2ff0c4eb181153ebfc0a"
     "98ef36d4487bf5e816f89b1b1240d45755ec382c7029302f36ca6626faf44bbd"
     "046a2b81d13afddae309930ef85d458c4f5d278a69448e5a5261a5c78598e012"
     "871b064b53235facde040f6bdfa28d03d9f4b966d8ce28fb1725313731a2bcc8"
     "d445c7b530713eac282ecdeea07a8fa59692c83045bf84dd112dd738c7bcad1d"
     "d80952c58cf1b06d936b1392c38230b74ae1a2a6729594770762dc0779ac66b7"
     default))
 '(lsp-enable-file-watchers nil)
 '(lsp-zig-zig-exe-path "/home/jan/.zvm/bin/zig")
 '(package-selected-packages
   '(all-the-icons auctex company company-box company-yasnippet csv-mode
                   eglot emmet-mode flycheck flycheck-eglot glsl-mode
                   gruvbox-theme helm-xref magit meson-mode
                   multiple-cursors nerd-icons org-bullets
                   org-fancy-priorities org-journal org-ref origami
                   prettier pyvenv web-mode yasnippet
                   yasnippet-snippets zig-mode)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
(setq user-full-name "Jan Tomassi")

(setq frame-resize-pixelwise t)
(defvar my-monofont "monospace 12"
  "Monospace font used everywhere.

If you update this symbol it will automatically run the function to
update the ui font"
)
(defun my-update-ui-font (newval)
  "Set font for standallown Emacs.
NEWVAL is a string with the name of the font and the size
Setting applied on every new frame"
  (set-frame-font newval nil t)
  (modify-all-frames-parameters `((font . ,newval))))

(my-update-ui-font my-monofont)

(add-variable-watcher 'my-monofont
                      (lambda (symbol newval operation where)
                        (my-update-ui-font newval)))

;; (setq scroll-margin 1
;;       scroll-conservatively 0
;;       scroll-up-aggressively 0.01
;;       scroll-down-aggressively 0.01)
;; (setq-default scroll-up-aggressively 0.01
;;       scroll-down-aggressively 0.01)

(tool-bar-mode 0) ;; Disable the tool bar at the top
(menu-bar-mode 0) ;; Disable the menu bat at the top
(scroll-bar-mode 0) ;; Disabel lateral scroll bar for all windows
(global-auto-revert-mode t) ;; Auto update if local file change

;; Setup package repository
(require 'package)
(package-initialize)
(add-to-list 'package-archives '("melpa" . "http://melpa.org/packages/") t)
(add-to-list 'load-path (concat user-emacs-directory "./src"))
(require 'use-package)

;; Auto update packages every time the emacs server is started
;; (use-package auto-package-update :ensure t
;;   :config
;;   (package-refresh-contents :async)
;;   (auto-package-update-now-async))

;; Add Icons support
(use-package all-the-icons :ensure t
  :if (display-graphic-p))
;; Add support for nerd font icons
(use-package nerd-icons :ensure t
  :if (display-graphic-p))

;; Git tools in emacs
(use-package magit :ensure t)

;; Incremental completion for many emacs mode
(use-package helm :ensure t
  :config
  (helm-mode)
  :custom
  (helm-candidate-number-limit 200)
  (helm-locate-project-list '("~/source/"))
  :bind
  (("M-x" . helm-M-x)
   ("M-<f5>" . helm-find-files)
   ([remap project-find-file] . project-find-file)
   ([f10] . helm-buffers-list)
   ([S-f10] . helm-recentf)))

;; Support for emacs xref in helm searching mode
(use-package helm-xref :ensure t
  :config
  ;; (define-key global-map [remap find-file] #'helm-find-files)
  ;; (define-key global-map [remap execute-extended-command] #'helm-M-x)
  ;; (define-key global-map [remap switch-to-buffer] #'helm-mini))
  )

;; Helper for navigating window
(use-package ace-window :ensure t
  :bind
  ("M-o" . ace-window))

;; Org mode stuff
(use-package org :ensure t
  :config
  (setq org-agenda-files
	'("/home/jan/org-agenda/todo.org"
	  "/home/jan/org-agenda/notes.org"
	  "/home/jan/org-agenda/journal.org"
	  "/home/jan/org-agenda/agenda.org")
	org-default-notes-file "/home/jan/org-agenda/notes.org"
	org-priority-highest ?A
	org-priority-default ?C
	org-priority-lowest ?E

	org-latex-prefer-user-labels t
	org-latex-src-block-backend 'listings
	org-latex-listings-options
	'(("backgroundcolor" . "\\color{white}")
	  ("commentstyle" . "\\color{gray}")
	  ("keywordstyle" . "\\color{orange}")
	  ("numberstyle" . "\\tiny\\color{gray}")
	  ("stringstyle" . "\\color{olive}")
	  ("basicstyle" . "\\ttfamily\\footnotesize")
	  ("breakatwhitespace" . "false")
	  ("breaklines" . "true")
	  ("captionpos" . "b")
	  ("keepspaces" . "true")
	  ("numbers" . "left")
	  ("numbersep" . "5pt")
	  ("showspaces" . "false")
	  ("showstringspaces" . "false")
	  ("showtabs" . "false")
	  ("tabsize" . "2")))
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((python . t)))
  (keymap-global-set "C-c a" 'org-agenda)
  :bind
  (:map org-mode-map ("C-c l")))

(use-package org-journal :ensure t
  :config
  (setq org-journal-dir "/home/jan/docs/journal")
  (setq org-journal-file-type "weekly"))

(use-package org-ref :ensure t
  :after org)


;; (use-package org-roam :ensure t
;;   :after org
;;   :init
;;   (org-roam-db-autosync-mode)
;;   :config
;;   (setq org-roam-directory (file-truename "~/org-agenda/roam"))
;;   :bind (("C-c n l" . org-roam-buffer-toggle)
;; 	 ("C-c n f" . org-roam-node-find)
;; 	 ("C-c n i" . org-roam-node-insert)
;; 	 :map org-mode-map
;; 	 ("C-M-i" . completion-at-point)))

(use-package org-bullets :ensure t
  :after
  org
  :hook
  (org-mode . org-bullets-mode))

(use-package org-fancy-priorities :ensure t
  :after org
  :hook
  (org-mode . org-fancy-priorities-mode)
  :config
  (setq org-fancy-priorities-list '("🔴" "🟠" "🟡" "🟢" "🔵")))

;; Suggest possible completion of the currently entered command
(use-package which-key :ensure t
  :config
  (require 'which-key)
  (which-key-mode)
  (which-key-setup-side-window-right-bottom))

;; Enable rich annotations using the Marginalia package
;;(use-package marginalia :ensure t
;;  ;; Bind `marginalia-cycle' locally in the minibuffer.  To make the binding
;;  ;; available in the *Completions* buffer, add it to the
;;  ;; `completion-list-mode-map'.
;;  :bind (:map minibuffer-local-map
;;         ("M-A" . marginalia-cycle))
;;
;;  ;; The :init section is always executed.
;;  :init
;;
;;  ;; Marginalia must be activated in the :init section of use-package such that
;;  ;; the mode gets enabled right away. Note that this forces loading the
;;  ;; package.
;;  (marginalia-mode))

;; Package for theme development
;;(use-package fontify-face :ensure t)

;; My favorite theme
(use-package gruvbox-theme :ensure t
  :config
  (load-theme 'gruvbox-dark-hard))

;; Folding functionality for many language
;; https://github.com/gregsexton/origami.el
(use-package origami :ensure t
  :hook
  (c-mode . origami-mode)
  (c++-mode . origami-mode)
  :bind
  (:map origami-mode-map
	("C-' c" . origami-close-node)
	("C-' o" . origami-open-node)))

;; Commplition suggestion in a small windows under the cursor
(use-package company
  :ensure t
  :init
  (setq company-idle-delay 0.1
        company-minimum-prefix-length 1)
  :hook
  (after-init . global-company-mode)
  :bind
  (:map company-active-map
        ("TAB" . company-complete-selection)
        ("<tab>" . company-complete-selection)))

(use-package company-clang
  :ensure nil
  :after company
  :config
  (setq company-clang-insert-arguments t)

  (defun my-c-company-setup ()
    (setq-local company-backends
                '((company-clang :with company-yasnippet)
                  company-files
                  company-keywords
                  company-dabbrev-code))
    (company-mode 1))

  (add-hook 'c-mode-common-hook #'my-c-company-setup))

;; Add to company default window icons and color
(use-package company-box :ensure t
  :hook
  (company-mode . company-box-mode))

;; (use-package lsp-mode :ensure t
;;   :init
;;   (setq lsp-keymap-prefix "C-S-l")
;;   :config
;;   ;; Shopify template lsp with theme-check
;;   (with-eval-after-load 'lsp-mode
;;     (add-to-list 'lsp-language-id-configuration
;; 		 '(web-mode . "\\.liquid\\'"))

;;     (lsp-register-client
;;      (make-lsp-client :new-connection
;; 		      (lsp-stdio-connection '("shopify" "theme" "language-server" "--verbose"))
;;                       :activation-fn (lsp-activate-on "\\.liquid\\'")
;;                       :server-id 'theme-check)))
;;   :custom
;;   (gc-cons-threshold (* 100 1024 1024))
;;   (read-process-output-max (* 1024 1024))
;;   (treemacs-space-between-root-nodes nil)
;;   ;; (company-idle-delay 0.0)
;;   ;; (company-minimum-prefix-length 1)
;;   (lsp-idle-delay 0.1)
;;   (lsp-on-type-formatting nil)
;;   (lsp-javascript-format-enable nil)
;;   (lsp-typescript-format-enable nil)
;;   :hook
;;   (lsp-mode-hook . lsp-enable-which-key-integration)
;;   (lsp-mode-hook . lsp-enable-xref)
;;   (typescript-ts-mode . lsp-deferred)
;;   (javascript-mode . lsp-deferred)
;;   (rust-mode . lsp-deferred)
;;   ;; (c++-mode . lsp-deferred)
;;   ;; (c-mode . lsp-deferred)
;;   (rust-ts-mode . lsp-deferred)
;;   :commands
;;   (lsp lsp-deferred))

;; ;; Add many usefull ui view for lsp
;; (use-package lsp-ui :ensure t
;;   :commands lsp-ui-mode)
;; (use-package lsp-treemacs :ensure t)
;; (use-package lsp-tailwindcss
;;   :ensure
;;   :after lsp-mode
;;   :init
;;   (setq lsp-tailwindcss-add-on-mode t))

;; ;; Support helm style searching for the lsp funcitonality
;; (use-package helm-lsp :ensure t
;;   :commands
;;   helm-lsp-workspace-symbol)

;;; LSP with built-in Eglot
(use-package eglot
  :ensure nil
  :hook
  ((js-ts-mode typescript-ts-mode tsx-ts-mode json-ts-mode css-ts-mode) . eglot-ensure)
  :custom
  (eglot-autoshutdown t))

;;; Prettier formatting on save
;; (use-package apheleia
;;   :config
;;   (apheleia-global-mode 1))

;;; env/editorconfig
(use-package editorconfig
  :init
  (editorconfig-mode 1))

;;; snippets
(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode 1))

(use-package yasnippet-snippets
  :ensure t
  :after yasnippet)


(use-package pyvenv :ensure t)

(use-package flycheck
  :ensure t
  :init
  (global-flycheck-mode 1)
  :custom
  (flycheck-check-syntax-automatically '(save idle-change mode-enabled))
  (flycheck-idle-change-delay 5)

  :config
  ;; Flycheck's javascript-eslint supports TypeScript, but tree-sitter modes
  ;; may need to be added explicitly depending on your Flycheck version.
  (dolist (mode '(js-ts-mode typescript-ts-mode tsx-ts-mode))
    (flycheck-add-mode 'javascript-eslint mode))

  ;; Avoid old JS checkers competing with ESLint.
  (setq-default flycheck-disabled-checkers
                '(javascript-jshint javascript-jscs)))

;; latex major mode
(use-package tex :ensure auctex)

;; zig mode
(use-package zig-mode :ensure t
  :custom
  (zig-zig-bin "/home/jan/.zvm/bin/zig")
  :hook
  (zig-mode . (lambda () "enable subword-mode for zig" (subword-mode t)))
  )

(use-package glsl-mode :ensure t)

;; Major mode for cmake editing
;; (use-package cmake-mode :ensure t)

;; better ctags
;; (use-package xcscope :ensure t)

;; Fast writing of htlm files
(use-package emmet-mode :ensure t)

(use-package prettier :ensure t)

(use-package web-mode :ensure t)

(add-hook 'python-mode-hook 'eglot-ensure)
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(python-mode . ("pyright-langserver" "--stdio"))))

(use-package flycheck-eglot
  :ensure t
  :after (flycheck eglot)
  :custom
  (flycheck-eglot-exclusive t)
  :config
  (global-flycheck-eglot-mode 1)

  ;; Run ESLint after Eglot's TypeScript diagnostics.
  ;; If flycheck-eglot changes its checker name in the future, this will fail harmlessly.
  ;; (with-eval-after-load 'flycheck
  ;;   (message "running flycheck-eglot body after flycheck")
  ;;   (flycheck-add-next-checker 'eglot-check 'javascript-eslint))
  )

(defun jan/find-local-eslint ()
  "Find project-local eslint."
  (when-let* ((start (or buffer-file-name default-directory))
              (root (locate-dominating-file start "node_modules/.bin/eslint"))
              (eslint (expand-file-name "node_modules/.bin/eslint" root)))
    (when (file-executable-p eslint)
      eslint)))

(defun jan/use-local-eslint ()
  "Force Flycheck to use the project's local eslint when available."
  (when-let ((eslint (jan/find-local-eslint)))
    (setq-local flycheck-javascript-eslint-executable eslint)))

(defun jan/js-ts-setup ()
  (jan/use-local-eslint))

(dolist (hook '(js-ts-mode-hook typescript-ts-mode-hook tsx-ts-mode-hook))
  (add-hook hook #'jan/js-ts-setup))

;; (use-package mixed-pitch :ensure t
;;   :custom
;;   variable-pitch ((t (:family "sans")))
;;   :hook
;;   ;; If you want it in all text modes:
;;   (text-mode . mixed-pitch-mode))

;; multiple-cursors
(use-package multiple-cursors
  :ensure t
  :init
  ;; Must be set before loading multiple-cursors.
  (setq mc/list-file (locate-user-emacs-file "mc-lists.el"))

  :bind
  (("C-S-c C-S-c" . mc/edit-lines)

   ;; Mark next / previous / all matches.
   ("C-c m n" . mc/mark-next-like-this)
   ("C-c m p" . mc/mark-previous-like-this)
   ("C-c m a" . mc/mark-all-like-this)
   ("C-c m d" . mc/mark-all-dwim)

   ;; Skip/remove while selecting matches.
   ("C-c m s" . mc/skip-to-next-like-this)
   ("C-c m S" . mc/skip-to-previous-like-this)
   ("C-c m u" . mc/unmark-next-like-this)
   ("C-c m U" . mc/unmark-previous-like-this)

   ;; Lines / rectangle / extras.
   ("C-c m l" . mc/edit-lines)
   ("C-c m b" . mc/edit-beginnings-of-lines)
   ("C-c m e" . mc/edit-ends-of-lines)
   ("C-c m r" . set-rectangular-region-anchor)

   ;; Insert sequences.
   ("C-c m i" . mc/insert-numbers)
   ("C-c m L" . mc/insert-letters)

   ;; Mouse cursor placement.
   ("C-S-<mouse-1>" . mc/add-cursor-on-click))

  :config
  ;; Let RET insert newlines while multiple cursors are active.
  ;; Use C-g to exit multiple-cursors-mode.
  (define-key mc/keymap (kbd "<return>") nil))

;; (setq make-backup-files nil) ; stop creating backup~ files
;; (setq auto-save-default nil) ; stop creating #autosave# files

;; Select tab width
(setq tab-width 8)
(setq-default indent-tabs-mode nil)

;; Save the backup~ files in a directory in /tmp
(setq backup-directory-alist
      `((".*" . ,temporary-file-directory)))
;; Save the #autosave# files in a directory in /tmp
(setq auto-save-file-name-transforms
      `((".*" ,temporary-file-directory)))

;; Don't show the default emacs splash screen
(setq inhibit-splash-screen t)
;; Row numbers are shown as absolute
(setq display-line-numbers 'absolute)

;; always live some line at the bottom and at the top
(setq scroll-margin 0)
;; don't accelerate scrolling
(setq mouse-wheel-progressive-speed nil)
;; scroll window under mouse
(setq mouse-wheel-follow-mouse 't)
;; keyboard scroll one line at a time
(setq scroll-conservatively 10)
;; subline movement with mouse wheel
(pixel-scroll-precision-mode 1)

;; Treesitter
(setq treesit-language-source-alist
      '((bash "https://github.com/tree-sitter/tree-sitter-bash")
	(c "https://github.com/tree-sitter/tree-sitter-c")
	(cpp "https://github.com/tree-sitter/tree-sitter-cpp")
	(cmake "https://github.com/uyha/tree-sitter-cmake")
	(elisp "https://github.com/Wilfred/tree-sitter-elisp")
	(make "https://github.com/alemuller/tree-sitter-make")
	(markdown "https://github.com/ikatyang/tree-sitter-markdown")
	(python "https://github.com/tree-sitter/tree-sitter-python")
	(toml "https://github.com/tree-sitter/tree-sitter-toml")
	(yaml "https://github.com/ikatyang/tree-sitter-yaml")
	(rust "https://github.com/tree-sitter/tree-sitter-rust")
	(dockerfile "https://github.com/camdencheek/tree-sitter-dockerfile.git")
	(haskell "source/personal/aoc_2025/src/AdventOfCode/")
        ;; Web
        (svelte "https://github.com/Himujjal/tree-sitter-svelte.git")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "master" "src")
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
        (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
        (json "https://github.com/tree-sitter/tree-sitter-json")
        (css "https://github.com/tree-sitter/tree-sitter-css")
        (html "https://github.com/tree-sitter/tree-sitter-html")
        (go "https://github.com/tree-sitter/tree-sitter-go"))
      c-ts-mode-indent-offset 8)

(setq completions-format 'one-column
      completions-header-format nil
      completions-max-height 20
      completion-auto-select nil
      column-number-mode t
      show-trailing-whitespace t)

(setq major-mode-remap-alist
      '((yaml-mode . yaml-ts-mode)
	(bash-mode . bash-ts-mode)
	(js2-mode . js-ts-mode)
	(typescript-mode . typescript-ts-mode)
	(json-mode . json-ts-mode)
	(css-mode . css-ts-mode)
	(python-mode . python-ts-mode)
	;; (c-mode . c-ts-mode)
	;; (c++-mode . c++-ts-mode)
	))

;; Common Lisp
;; (load (expand-file-name "~/quicklisp/slime-helper.el"))
;; ;; Replace "sbcl" with the path to your implementation
;; (setq inferior-lisp-program "sbcl")

(defun prev-window ()
  (interactive)
  (other-window -1))

;; Start keybinding sections
(keymap-global-set "C-v" (lambda () (interactive) (scroll-up-line 16)))
(keymap-global-set "M-v" (lambda () (interactive) (scroll-down-line 16)))
(keymap-global-set "C-z" (lambda () (interactive) (ansi-term "/bin/zsh")))
(keymap-global-set "C-." #'other-window)
(keymap-global-set "C-," #'prev-window)
(keymap-set prog-mode-map "M-t" 'treemacs-select-window)

;; Zero margin for terminal
(add-hook 'term-mode-hook (lambda () (setq-local scroll-margin 0)))

;; No offset for class and namespace
(add-hook 'c-mode-common-hook (lambda () (c-set-offset 'inextern-lang 0)
				(c-set-offset 'innamespace 0)))

;; Subword for C++
(add-hook 'c++-mode-hook 'subword-mode)

;; Hook on the proggramming hook that run on every mode that defived from it
;; this enable the left column to show the row number
;; (add-hook 'prog-mode-hook 'display-line-numbers-mode)
(add-hook 'prog-mode-hook
	  (lambda ()
	    (display-line-numbers-mode)
	    (setq display-line-numbers 'relative
		  show-trailing-whitespace t)))

(put 'set-goal-column 'disabled nil)

(provide 'init)
;;; init.el ends here
