;;; init.el --- Single-File Emacs Bedrock (Core + GUI + Base UI + Dev) -*- lexical-binding: t; -*-

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; 1. Startup & GUI Settings (from Bedrock early-init.el & init.el)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setq gc-cons-threshold 10000000)
(setq byte-compile-warnings '(not obsolete))
(setq warning-suppress-log-types '((comp) (bytecomp)))
(setq native-comp-async-report-warnings-errors 'silent)

;; GUI & Frame Cleanup
(setq inhibit-startup-message t)
(setq frame-resize-pixelwise t)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(menu-bar-mode -1) ; Set to 1 if you want the top menu bar

(modify-all-frames-parameters
 '((fullscreen . maximized)
   (vertical-scroll-bars . nil)
   (horizontal-scroll-bars . nil)))

;; Theme (Built-in high-contrast dark theme)
(load-theme 'modus-vivendi t)

;; Package Manager Setup
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; 2. Bedrock Core Defaults (from Bedrock init.el)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(setopt initial-major-mode 'fundamental-mode
        display-time-default-load-average nil
        auto-revert-avoid-polling t
        auto-revert-interval 5
        auto-revert-check-vc-info t
        sentence-end-double-space nil
        enable-recursive-minibuffers t
        completion-cycle-threshold 1
        completions-detailed t
        tab-always-indent 'complete
        completion-styles '(basic initials substring)
        completions-max-height 20
        completions-format 'one-column
        completions-group t
         completions-auto-select 'second-tab
        save-interprogram-paste-before-kill t
        help-window-select t
         visible-bell t
        x-underline-at-descent-line nil
        switch-to-buffer-obey-display-actions t
        show-trailing-whitespace nil
        indicate-buffer-boundaries 'left
        mouse-wheel-tilt-scroll t
        mouse-wheel-flip-direction t
        indent-tabs-mode nil
        tab-width 4)

(global-auto-revert-mode 1)
(savehist-mode 1)
(windmove-default-keybindings 'control) ; Ctrl + Arrow keys to switch windows
(line-number-mode 1)
(column-number-mode 1)
(pixel-scroll-precision-mode 1)
(which-key-mode 1) ; Built-in in Emacs 30/31

;; Keep auto-generated custom-set-variables out of init.el
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file 'noerror 'nomessage))

;; Backups (~) go to one directory
(setq backup-directory-alist `(("." . ,(expand-file-name "backups/" user-emacs-directory))))
(setq backup-by-copying t        ; don't break hard links
      version-control t          ; numbered backups
      kept-new-versions 5
      delete-old-versions t)

;; Auto-saves (#..#) go to one directory
(let ((dir (expand-file-name "auto-save/" user-emacs-directory)))
  (make-directory dir t)
  (setq auto-save-file-name-transforms `((".*" ,dir t))))

;; Lock files (.#) turned off 
(setq create-lockfiles nil)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; 3. UI & Completion Enhancements (from Bedrock extras/base.el)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; Vertico: Vertical minibuffer completion UI
(use-package vertico
  :ensure t
  :init (vertico-mode 1))

;; Marginalia: Rich annotations in the minibuffer
(use-package marginalia
  :ensure t
  :init (marginalia-mode 1))

;; Orderless: Space-separated fuzzy matching
(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;; Consult: Enhanced search and navigation commands
(use-package consult
  :ensure t
  :bind (("C-x b"   . consult-buffer)
         ("M-y"     . consult-yank-pop)
         ("M-s r"   . consult-ripgrep)
         ("M-s l"   . consult-line)
         ("M-g g"   . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-g i"   . consult-imenu))
  :custom
  (xref-show-xrefs-function #'consult-xref)
  (xref-show-definitions-function #'consult-xref))

;; Completion Preview (built-in): ghost-text completion in code buffers.
;; TAB accepts the suggestion; when none is shown, TAB indents as usual.
(use-package completion-preview
  :hook (prog-mode . completion-preview-mode))

;; Avy: Jump to any visible text quickly
(use-package avy
  :ensure t
  :bind ("C-c j" . avy-goto-line))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;; 4. Developer Tools 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(use-package emacs
  :config
  ;; Line numbers & current line highlight in code buffers
  (add-hook 'prog-mode-hook #'display-line-numbers-mode)
  (add-hook 'prog-mode-hook #'hl-line-mode)
  (add-hook 'prog-mode-hook #'electric-pair-mode)

  ;; Tree-sitter syntax highlighting & mode remapping
  (setopt treesit-font-lock-level 4)
  (setopt major-mode-remap-alist
          '((yaml-mode       . yaml-ts-mode)
            (bash-mode       . bash-ts-mode)
            (js2-mode        . js-ts-mode)
            (typescript-mode . typescript-ts-mode)
            (json-mode       . json-ts-mode)
            (css-mode        . css-ts-mode)
            (python-mode     . python-ts-mode)
            (c-mode          . c-ts-mode)
            (c++-mode        . c++-ts-mode))))

;; C/C++ indentation (tree-sitter modes)
(setopt c-ts-mode-indent-style 'k&r
        c-ts-mode-indent-offset 4)

;; Non-LSP completion for C/C++ (Completion Preview shows what these capfs return)
(use-package cape :ensure t)

(defun my/c-capf-setup ()
  "Buffer-local completion sources for C/C++: tags, open buffers, file paths."
  (setq-local completion-at-point-functions
              (list (cape-capf-super
                     #'tags-completion-at-point-function
                     #'cape-dabbrev
                     #'cape-file))))
(add-hook 'c-ts-mode-hook   #'my/c-capf-setup)
(add-hook 'c++-ts-mode-hook #'my/c-capf-setup)


;; Go (built-in tree-sitter mode + eglot/gopls)
(use-package go-ts-mode
  :mode ("\\.go\\'" . go-ts-mode)
  :init
  (add-to-list 'exec-path (expand-file-name "~/go/bin"))
  :hook (go-ts-mode . eglot-ensure)
  :config
  (add-hook 'go-ts-mode-hook
            (lambda ()
         (add-hook 'before-save-hook
                        (lambda ()
                          (when (eglot-managed-p)
                (ignore-errors (call-interactively #'eglot-code-action-organize-imports))
                (eglot-format-buffer)))
                        nil t))))

;; Etags: auto-generate/refresh a TAGS file for the current project.
;; Uses GNU etags by default; for Universal Ctags use:
;;   (setq etags-regen-program "ctags -e")
(use-package etags-regen
  :init (etags-regen-mode 1)
  :custom (etags-regen-create-on-completion t))

;; Magit: Git interface
(use-package magit
  :ensure t
  :bind ("C-c g" . magit-status))

;; Common File Format Modes
(use-package markdown-mode :ensure t)
(use-package yaml-mode :ensure t)
(use-package json-mode :ensure t)

;; Dumb Jump
(use-package dumb-jump
  :ensure t
  :init
  (add-hook 'xref-backend-functions #'dumb-jump-xref-activate)
  :custom
  (dumb-jump-prefer-searcher 'rg))

;; Multiple Cursors
(use-package multiple-cursors
  :ensure t
  :bind (("C-S-c C-S-c" . mc/edit-lines)        ; cursor on every line of the region
         ("C->"         . mc/mark-next-like-this)
         ("C-<"         . mc/mark-previous-like-this)
         ("C-c C-<"     . mc/mark-all-like-this)))

;; Trusted Content
(setopt trusted-content
        (list (expand-file-name "~/Technion/")
              (expand-file-name "~/Projects/")))

;; C/C++: start clangd via eglot only in projects with compile_commands.json
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((c-mode c++-mode c-ts-mode c++-ts-mode)
                 . ("clangd"
                    "--background-index"
                    "--header-insertion=never"
                    "-j=4"))))


(defun my/c-eglot-if-compile-db ()
  (when (locate-dominating-file default-directory "compile_commands.json")
    (eglot-ensure)))

(add-hook 'c-ts-mode-hook #'my/c-eglot-if-compile-db)
(add-hook 'c++-ts-mode-hook #'my/c-eglot-if-compile-db)

;; Copy from Emacs kill-ring to Windows clipboard in WSL
(defun wsl-copy-region-to-clipboard (start end)
  "Copy selected region to Windows clipboard via clip.exe."
  (interactive "r")
  (call-process-region start end "clip.exe" nil 0 nil))

;; Automatically use clip.exe for interprogram-cut in WSL
(when (and (eq system-type 'gnu/linux)
           (executable-find "clip.exe"))
  (setq interprogram-cut-function
        (lambda (text &optional _push)
          (let ((process-connection-type nil))
            (let ((proc (start-process "clip.exe" nil "clip.exe")))
              (process-send-string proc text)
              (process-send-eof proc))))))

