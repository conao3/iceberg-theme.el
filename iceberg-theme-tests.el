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
(require 'cort)
(require 'package)


(defconst iceberg-theme-test--directory
  (file-name-directory load-file-name)
  "Root of the Iceberg source checkout.")

(defun iceberg-theme-test--load-package ()
  "Load the theme through package autoloads and return its registration state."
  (let* ((package-dir (make-temp-file "iceberg-theme-package-" t))
         (custom-theme-load-path nil)
         (theme 'solarized-iceberg-dark)
         (theme-file "solarized-iceberg-dark-theme.el"))
    (unwind-protect
        (progn
          (dolist (file (list "iceberg-theme.el" theme-file))
            (copy-file (expand-file-name file iceberg-theme-test--directory)
                       (expand-file-name file package-dir)))
          (package-generate-autoloads 'iceberg-theme package-dir)
          (load (expand-file-name "iceberg-theme-autoloads.el" package-dir)
                nil t)
          (list (featurep 'iceberg-theme)
                (custom-available-themes)
                (load-theme 'iceberg t)
                (load-theme theme t)
                (and (custom-theme-enabled-p 'iceberg)
                     (custom-theme-enabled-p theme)
                     t)))
      (disable-theme theme)
      (disable-theme 'iceberg)
      (delete-directory package-dir t))))

(defun iceberg-theme-test--attributes (face)
  "Return the registered Iceberg attributes for FACE."
  (cadar (cadr (assq 'solarized-iceberg-dark (get face 'theme-face)))))

(cort-deftest iceberg-theme-package-autoloads
  '((:equal (iceberg-theme-test--load-package) '(nil (iceberg solarized-iceberg-dark) t t t))))

(cort-deftest iceberg-theme-legacy-setup
  '((:equal (let ((custom-theme-load-path nil))
              (load (expand-file-name "iceberg-theme" iceberg-theme-test--directory)
                    nil t)
              (list (file-readable-p (iceberg-theme-create-theme-file))
                    (memq 'solarized-iceberg-dark (custom-available-themes))))
            '(t (solarized-iceberg-dark)))))

(cort-deftest iceberg-theme-load-without-enabling
  '((:equal
     (let ((custom-theme-load-path (list iceberg-theme-test--directory))
           (foreground (face-foreground 'default))
           (ansi-colors ansi-color-names-vector))
       (load-theme 'iceberg t t)
       (list (custom-theme-enabled-p 'iceberg)
             (equal foreground (face-foreground 'default))
             (equal ansi-colors ansi-color-names-vector)))
     '(nil t t))))

(defun iceberg-theme-test--face-attribute (face attribute)
  "Load the theme and return ATTRIBUTE registered for FACE."
  (let ((custom-theme-load-path (list iceberg-theme-test--directory)))
    (unwind-protect
        (progn
          (load-theme 'solarized-iceberg-dark t)
          (plist-get (iceberg-theme-test--attributes face) attribute))
      (disable-theme 'solarized-iceberg-dark))))

(cort-deftest iceberg-theme-readable-faces
  '((:equal (iceberg-theme-test--face-attribute 'default :background) "#161821")
    (:equal (iceberg-theme-test--face-attribute 'line-number :foreground) "#858ba7")
    (:equal (iceberg-theme-test--face-attribute 'mode-line-inactive :foreground) "#9aa1bb")
    (:eq (iceberg-theme-test--face-attribute 'tab-bar-tab-inactive :inherit) 'tab-bar)
    (:equal (iceberg-theme-test--face-attribute 'shadow :foreground) "#858ba7")
    (:equal (iceberg-theme-test--face-attribute 'completions-annotations :foreground) "#858ba7")
    (:equal (iceberg-theme-test--face-attribute 'org-code :foreground) "#89b8c2")
    (:equal (iceberg-theme-test--face-attribute 'region :background) "#424c68")))

;; Local Variables:
;; indent-tabs-mode: nil
;; End:

;;; iceberg-theme-tests.el ends here
