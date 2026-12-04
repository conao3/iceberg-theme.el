;;; solarized-iceberg-dark-theme.el --- Iceberg theme  -*- lexical-binding: t; -*-

;; Copyright (C) 2020  Naoya Yamashita

;; Author: Naoya Yamashita <conao3@gmail.com>
;; Keywords: convenience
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

;; The Iceberg dark theme built on the Solarized palette API.

;;; Code:

(require 'iceberg-theme
         (let ((file (or load-file-name buffer-file-name)))
           (when file (expand-file-name "iceberg-theme" (file-name-directory file)))))

(deftheme solarized-iceberg-dark
  "Iceberg under its original theme name.")

(iceberg-theme--set-faces 'solarized-iceberg-dark)

(provide-theme 'solarized-iceberg-dark)
(provide 'solarized-iceberg-dark-theme)

;;; solarized-iceberg-dark-theme.el ends here
