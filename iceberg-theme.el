;;; iceberg-theme.el --- Dark blue color theme  -*- lexical-binding: t; -*-

;; Copyright (C) 2020  Naoya Yamashita

;; Author: Naoya Yamashita <conao3@gmail.com>
;; Version: 1.0.1
;; Keywords: convenience
;; Package-Requires: ((emacs "28.1") (solarized-theme "2.1.0"))
;; URL: https://github.com/conao3/iceberg-theme.el

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <http://www.gnu.org/licenses/>.

;;; Commentary:

;; Load the theme with (load-theme 'iceberg t).
;; For a manual installation, add this directory to `custom-theme-load-path'.

;;; Code:

;;;###autoload
(add-to-list 'custom-theme-load-path
             (file-name-directory (or load-file-name buffer-file-name)))

(defconst iceberg-theme--directory
  (file-name-directory (or load-file-name buffer-file-name))
  "Directory containing the bundled Iceberg theme.")


(defgroup iceberg-theme nil
  "Iceberg dark blue color theme."
  :prefix "iceberg-theme-"
  :group 'faces
  :link '(url-link :tag "GitHub" "https://github.com/conao3/iceberg-theme.el"))

;;;###autoload
(defun iceberg-theme-create-theme-file ()
  "Register the bundled Iceberg theme directory and return its theme file.
This compatibility entry point allows existing configurations to continue
calling `load-theme' with `solarized-iceberg-dark' afterwards."
  (add-to-list 'custom-theme-load-path iceberg-theme--directory)
  (expand-file-name "solarized-iceberg-dark-theme.el" iceberg-theme--directory))

;;;###autoload
(define-obsolete-function-alias 'iceberg-theme-create-theme #'iceberg-theme-create-theme-file "28")

(require 'solarized)

(defun iceberg-theme--set-faces (theme)
  "Register the Iceberg palette and faces for THEME."
  ;; Solarized 2.1 computes its palette using the current display.  Expand
  ;; the macro when the theme loads so a batch build cannot bake in TTY colors.
  ;; Register both sets of faces without enabling the theme, including
  ;; with Solarized 2.1, which otherwise applies its faces while loading.
  (let ((base-definition solarized-definition)
        (solarized-definition nil))
    (eval
     `(solarized-with-color-variables-with-palette 'dark ',theme
        '("#161821" "#c6c8d1"           ; darkest and lightest base colors
          "#e2a478" "#e27878"           ; yellow and orange
          "#e27878" "#a093c7"           ; red and magenta
          "#b4be82" "#84a0c6"           ; violet and blue
          "#89b8c2" "#84a0c6")          ; cyan and green
        '((let ((custom--inhibit-theme-enable t))
            (custom-theme-set-faces
             theme-name
             `(default ((,class (:foreground "#c6c8d1" :background "#161821"))))
             `(vertical-border ((,class (:foreground "#424c68"))))
             `(mode-line ((,class (:foreground "#c6c8d1" :background "#30364a"))))
             `(mode-line-active ((,class (:inherit mode-line))))
             `(mode-line-inactive ((,class (:foreground "#9aa1bb" :background "#20232f"))))
             `(mode-line-buffer-id ((,class (:weight bold))))
             `(line-number ((,class (:foreground "#858ba7" :background "#161821"))))
             `(line-number-current-line
              ((,class (:inherit line-number :foreground "#c6c8d1" :weight bold))))
             `(tab-bar ((,class (:background "#20232f" :foreground "#9aa1bb"))))
             `(tab-bar-tab ((,class (:background "#30364a" :foreground "#c6c8d1" :weight bold))))
             `(tab-bar-tab-inactive ((,class (:inherit tab-bar))))
             `(tab-bar-tab-highlight ((,class (:background "#424c68" :foreground "#c6c8d1"))))
             `(tab-bar-tab-group-current ((,class (:inherit tab-bar-tab :box nil))))
             `(tab-bar-tab-group-inactive ((,class (:inherit tab-bar-tab-inactive))))
             `(tab-bar-tab-ungrouped ((,class (:inherit tab-bar-tab-inactive))))
             `(region ((,class (:foreground "#c6c8d1" :background "#424c68" :extend t))))
             `(shadow ((,class (:foreground "#858ba7"))))
             `(completions-annotations ((,class (:foreground "#858ba7"))))
             `(completions-highlight ((,class (:inherit region))))
             `(completions-group-title ((,class (:inherit shadow :weight bold))))
             `(completion-preview ((,class (:inherit shadow))))
             `(completion-preview-exact
               ((,class (:inherit completion-preview-common :underline ,violet))
                (t (:inherit completion-preview-common :underline t))))
             `(completion-preview-highlight ((,class (:inherit region))))

             `(eglot-highlight-symbol-face ((,class (:background "#30364a" :weight bold))))
             `(eglot-inlay-hint-face ((,class (:inherit shadow :height 0.9))))
             `(eglot-code-action-indicator-face ((,class (:foreground ,yellow :weight bold))))

             `(font-lock-comment-delimiter-face ((,class (:inherit font-lock-comment-face))))
             `(font-lock-comment-face ((,class (:foreground "#858ba7"))))
             `(font-lock-preprocessor-face ((,class (:foreground ,green))))
             `(font-lock-type-face ((,class (:foreground ,cyan))))
             `(font-lock-builtin-face ((,class (:foreground ,green))))
             `(font-lock-escape-face ((,class (:foreground ,magenta))))
             `(font-lock-operator-face ((,class (:foreground ,blue))))
             `(font-lock-property-name-face ((,class (:foreground ,cyan))))

             ;; Match each line, indicator, and refined span by hue.
             ;; Iceberg's green accent is bound to Solarized's violet.
             `(diff-context ((,class (:foreground "#9aa1bb"))))
             `(diff-function ((,class (:foreground ,violet-1fg))))
             `(diff-header ((,class (:foreground ,green))))
             `(diff-hunk-header ((,class (:foreground ,green))))
             `(diff-file-header ((,class (:background "#161821" :foreground ,green))))
             `(diff-added ((,class (:background "#283735" :foreground ,violet))))
             `(diff-removed ((,class (:background "#3c2933" :foreground ,red))))
             `(diff-changed ((,class (:background "#273449" :foreground ,blue))))
             `(diff-refine-added
               ((,class (:inherit diff-added :background "#374944"))
                (t (:inherit diff-added :weight bold))))
             `(diff-refine-removed
               ((,class (:inherit diff-removed :background "#52353e"
                         :foreground "#ed9e9e"))
                (t (:inherit diff-removed :weight bold))))
             `(diff-refine-changed
               ((,class (:inherit diff-changed :background "#354767"
                         :foreground "#a6bae0"))
                (t (:inherit diff-changed :weight bold))))
             `(diff-indicator-added ((t (:foreground ,violet))))
             `(diff-indicator-removed ((t (:foreground ,red))))
             `(diff-indicator-changed ((t (:foreground ,blue))))
             `(markdown-header-face ((,class (:foreground ,yellow))))
             `(markdown-header-rule-face ((,class (:foreground ,green))))
             `(markdown-markup-face ((,class (:inherit default))))
             `(markdown-url-face ((,class (:foreground ,magenta))))
             `(markdown-link-face ((,class (:foreground ,green :underline t))))
             `(markdown-inline-code-face ((,class (:foreground ,cyan))))
             `(markdown-pre-face ((,class (:foreground ,cyan))))
             `(sh-quoted-exec ((,class (:foreground ,violet))))
             `(haskell-type-face ((,class (:inherit default))))
             `(haskell-constructor-face ((,class (:inherit default))))
             `(haskell-operator-face ((,class (:foreground ,green))))
             `(haskell-definition-face ((,class (:inherit default))))
             `(web-mode-block-delimiter-face ((,class (:inherit default))))
             `(web-mode-html-attr-value-face ((,class (:foreground ,cyan))))
             `(web-mode-mode-type-face ((,class (:inherit default))))
             `(web-mode-function-call-face ((,class (:inherit default))))
             `(web-mode-keyword-face ((,class (:foreground ,green))))
             `(web-mode-constant-face ((,class (:foreground ,cyan))))
             `(web-mode-variable-name-face ((,class (:foreground ,cyan))))
             `(web-mode-html-tag-bracket-face ((,class (:foreground ,green))))
             `(org-document-info-keyword ((,class (:foreground "#858ba7"))))
             `(org-meta-line ((,class (:foreground "#858ba7"))))
             `(org-document-title ((,class (:foreground "#c6c8d1" :weight bold))))
             `(org-code ((,class (:foreground ,cyan))))
             `(org-verbatim ((,class (:foreground ,cyan))))
             `(php-php-tag ((,class (:inherit default))))
             `(php-constant ((,class (:inherit default))))
             `(php-paamayim-nekudotayim ((,class (:foreground ,green))))
             `(php-object-op ((,class (:foreground ,cyan))))
             `(php-variable-name ((,class (:foreground ,cyan))))
             `(php-variable-sigil ((,class (:foreground ,cyan)))))
            ,@base-definition)))
     t)))

(deftheme iceberg
  "Iceberg, a dark blue color theme based on iceberg.vim.")

(iceberg-theme--set-faces 'iceberg)

(provide-theme 'iceberg)
(provide 'iceberg-theme)

;;; iceberg-theme.el ends here
