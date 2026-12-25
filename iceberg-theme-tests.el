;;; iceberg-theme-tests.el --- Test definitions for iceberg-theme  -*- lexical-binding: t; -*-

;; Copyright (C) 2019  Naoya Yamashita

;; Author: Naoya Yamashita <conao3@gmail.com>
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

;; Test definitions for `iceberg-theme'.


;;; Code:

(require 'ansi-color)
(require 'cl-lib)
(require 'ert)
(require 'package)

(declare-function iceberg-theme-create-theme-file "iceberg-theme")

(defconst iceberg-theme-test--directory
  (file-name-directory load-file-name)
  "Root of the Iceberg source checkout.")

(defconst iceberg-theme-test--themes '(iceberg solarized-iceberg-dark)
  "Both supported names of the Iceberg theme.")

(defmacro iceberg-theme-test--with-enabled-theme (theme &rest body)
  "Load and enable THEME while running BODY, then disable it."
  (declare (indent 1))
  `(unwind-protect
       (progn (should (load-theme ,theme t)) ,@body)
     (disable-theme ,theme)))

(defun iceberg-theme-test--attributes (theme face)
  "Return the first registered face attributes for FACE in THEME."
  (let ((spec (cadr (assq theme (get face 'theme-face)))))
    (should spec)
    (cadar spec)))

(defun iceberg-theme-test--luminance (hex)
  "Return the WCAG relative luminance of the HEX color."
  (let ((components
         (mapcar (lambda (channel)
                   (if (<= channel 0.04045)
                       (/ channel 12.92)
                     (expt (/ (+ channel 0.055) 1.055) 2.4)))
                 ;; Parse the RGB components without TTY color approximation.
                 (mapcar (lambda (offset)
                           (/ (string-to-number
                               (substring hex offset (+ offset 2)) 16)
                              255.0))
                         '(1 3 5)))))
    (cl-reduce #'+ (cl-mapcar #'* components '(0.2126 0.7152 0.0722)))))

(defun iceberg-theme-test--contrast (first second)
  "Return the contrast ratio between FIRST and SECOND hex colors."
  (let ((a (iceberg-theme-test--luminance first))
        (b (iceberg-theme-test--luminance second)))
    (/ (+ (max a b) 0.05) (+ (min a b) 0.05))))

(ert-deftest iceberg-theme-test-package-autoloads ()
  (let ((package-dir (make-temp-file "iceberg-theme-package-" t))
        (custom-theme-load-path nil)
        (already-loaded (featurep 'iceberg-theme)))
    (unwind-protect
        (progn
          (dolist (file '("iceberg-theme.el" "solarized-iceberg-dark-theme.el"))
            (copy-file (expand-file-name file iceberg-theme-test--directory)
                       (expand-file-name file package-dir)))
          (package-generate-autoloads 'iceberg-theme package-dir)
          (load (expand-file-name "iceberg-theme-autoloads.el" package-dir)
                nil t)
          (should (eq already-loaded (featurep 'iceberg-theme)))
          (should (equal (sort (custom-available-themes) #'string-lessp)
                         iceberg-theme-test--themes))
          (dolist (theme iceberg-theme-test--themes)
            (should (load-theme theme t))
            (should (custom-theme-enabled-p theme))))
      (dolist (theme iceberg-theme-test--themes)
        (disable-theme theme))
      (delete-directory package-dir t))))

(ert-deftest iceberg-theme-test-byte-compile-while-loading-init ()
  (let* ((package-dir (make-temp-file "iceberg-theme-compile-" t))
         (init-dir (make-temp-file "iceberg-theme-init-" t))
         (theme-file (expand-file-name "solarized-iceberg-dark-theme.el"
                                       package-dir))
         (custom-theme-load-path nil)
         (load-path (cons package-dir load-path))
         (features (remq 'iceberg-theme features))
         (init-file (expand-file-name "init.el" init-dir)))
    (unwind-protect
        (progn
          (dolist (file '("iceberg-theme.el" "solarized-iceberg-dark-theme.el"))
            (copy-file (expand-file-name file iceberg-theme-test--directory)
                       (expand-file-name file package-dir)))
          (with-temp-file init-file
            (insert ";;; init.el  -*- lexical-binding: t; -*-\n")
            (prin1 `(byte-compile-file ,theme-file) (current-buffer)))
          (load init-file nil t)
          (should (file-exists-p (concat theme-file "c"))))
      (delete-directory package-dir t)
      (delete-directory init-dir t))))

(ert-deftest iceberg-theme-test-legacy-setup ()
  (let ((custom-theme-load-path (list iceberg-theme-test--directory)))
    ;; Reload from the checkout in case the autoload test used a copy.
    (load (expand-file-name "iceberg-theme" iceberg-theme-test--directory) nil t)
    (setq custom-theme-load-path nil)
    (should (equal (iceberg-theme-create-theme-file)
                   (expand-file-name "solarized-iceberg-dark-theme.el"
                                     iceberg-theme-test--directory)))
    (should (file-readable-p (iceberg-theme-create-theme-file)))
    (should (eq (indirect-function 'iceberg-theme-create-theme)
                (indirect-function 'iceberg-theme-create-theme-file)))
    (should (memq 'solarized-iceberg-dark (custom-available-themes)))
    (unwind-protect
        (progn
          (should (load-theme 'solarized-iceberg-dark t))
          (should (custom-theme-enabled-p 'solarized-iceberg-dark)))
      (disable-theme 'solarized-iceberg-dark))))

(ert-deftest iceberg-theme-test-load-without-enabling ()
  (let ((custom-theme-load-path (list iceberg-theme-test--directory t)))
    (unwind-protect
        (progn
          (load-theme 'wombat t)
          (let ((active-themes (copy-sequence custom-enabled-themes))
                (foreground (face-foreground 'default))
                (background (face-background 'default))
                (ansi-colors (copy-sequence ansi-color-names-vector))
                (optional-features
                 (mapcar #'featurep '(eglot treesit completion-preview))))
            (dolist (theme iceberg-theme-test--themes)
              (should (load-theme theme t t))
              (should-not (custom-theme-enabled-p theme))
              (should (equal custom-enabled-themes active-themes))
              (should (equal foreground (face-foreground 'default)))
              (should (equal background (face-background 'default)))
              (should (equal ansi-colors ansi-color-names-vector))
              (should (equal optional-features
                             (mapcar #'featurep
                                     '(eglot treesit completion-preview)))))))
      (disable-theme 'wombat)
      (dolist (theme iceberg-theme-test--themes)
        (disable-theme theme)))))

(ert-deftest iceberg-theme-test-palette ()
  (let ((custom-theme-load-path (list iceberg-theme-test--directory)))
    (dolist (theme iceberg-theme-test--themes)
      (iceberg-theme-test--with-enabled-theme theme
        (let ((attributes (iceberg-theme-test--attributes theme 'default)))
          (should (equal (plist-get attributes :background) "#161821"))
          (should (equal (plist-get attributes :foreground) "#c6c8d1")))
        (dolist (pair '((region "#c6c8d1" "#424c68")
                        (line-number "#858ba7" "#161821")
                        (mode-line-inactive "#9aa1bb" "#20232f")))
          (let ((attributes (iceberg-theme-test--attributes theme (car pair))))
            (should (equal (plist-get attributes :foreground) (nth 1 pair)))
            (should (equal (plist-get attributes :background) (nth 2 pair)))
            (should (>= (iceberg-theme-test--contrast (nth 1 pair) (nth 2 pair))
                        4.5))))
        (should (equal (plist-get (iceberg-theme-test--attributes theme 'org-code)
                                  :foreground)
                       "#89b8c2"))))))

(ert-deftest iceberg-theme-test-modern-faces ()
  (let ((custom-theme-load-path (list iceberg-theme-test--directory)))
    (dolist (theme iceberg-theme-test--themes)
      (iceberg-theme-test--with-enabled-theme theme
        (dolist (face '((tab-bar-tab-inactive :inherit tab-bar)
                        (tab-bar-tab-group-current :inherit tab-bar-tab)
                        (tab-bar-tab-group-inactive :inherit tab-bar-tab-inactive)
                        (tab-bar-tab-ungrouped :inherit tab-bar-tab-inactive)
                        (completion-preview :inherit shadow)
                        (completion-preview-exact :underline "#b4be82")
                        (completion-preview-highlight :inherit region)
                        (completions-group-title :inherit shadow)
                        (completions-annotations :foreground "#858ba7")
                        (eglot-inlay-hint-face :inherit shadow)
                        (eglot-code-action-indicator-face :foreground "#e2a478")
                        (font-lock-escape-face :foreground "#a093c7")
                        (font-lock-operator-face :foreground "#84a0c6")
                        (font-lock-property-name-face :foreground "#89b8c2")))
          (should (equal (plist-get (iceberg-theme-test--attributes theme (car face))
                                    (nth 1 face))
                         (nth 2 face))))))))

(ert-deftest iceberg-theme-test-diff-colors ()
  (let ((custom-theme-load-path (list iceberg-theme-test--directory)))
    (dolist (theme iceberg-theme-test--themes)
      (iceberg-theme-test--with-enabled-theme theme
        (dolist (faces '((diff-added diff-refine-added diff-indicator-added "#b4be82")
                         (diff-removed diff-refine-removed diff-indicator-removed "#e27878")
                         (diff-changed diff-refine-changed diff-indicator-changed "#84a0c6")))
          (let* ((line (iceberg-theme-test--attributes theme (nth 0 faces)))
                 (refined (iceberg-theme-test--attributes theme (nth 1 faces)))
                 (indicator (iceberg-theme-test--attributes theme (nth 2 faces)))
                 (color (nth 3 faces))
                 (line-background (plist-get line :background))
                 (refined-background (plist-get refined :background)))
            (should (equal (plist-get line :foreground) color))
            (should (equal (plist-get indicator :foreground) color))
            (should (eq (plist-get refined :inherit) (nth 0 faces)))
            (should-not (equal line-background refined-background))
            (should (>= (iceberg-theme-test--contrast color line-background) 4.5))
            (should (>= (iceberg-theme-test--contrast
                         (or (plist-get refined :foreground) color)
                         refined-background)
                        4.5))))))))

;;; iceberg-theme-tests.el ends here
