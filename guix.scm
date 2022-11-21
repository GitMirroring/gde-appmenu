;;;     Copyright 2022 Li-Cheng (Andy) Tai
;;;                      atai@atai.org

;;;     based on guix.scm of guile-gi,
;;;     Copyright (C) 2019 Jan Nieuwenhuizen <janneke@gnu.org>
;;;
;;;     gde_appmenu is free software: you can redistribute it and/or modify it
;;;     under the terms of the GNU General Public License as published by the Free
;;;     Software Foundation, either version 3 of the License, or (at your option)
;;;     any later version.
;;;
;;;     gde_appmenu is distributed in the hope that it will be useful, but WITHOUT
;;;     ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
;;;     FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for
;;;     more details.
;;;
;;;     You should have received a copy of the GNU General Public License along with
;;;     gde_appmenu. If not, see http://www.gnu.org/licenses/.
;;; Commentary:
;;
;; GNU Guix development package.  To build and play, run:
;;
;;   guix environment --ad-hoc -l guix.scm guile
;;
;; To build and install, run:
;;
;;   guix package -f guix.scm
;;
;; To build it, but not install it, run:
;;
;;   guix build -f guix.scm
;;
;; To use as the basis for a development environment, run:
;;
;;   guix environment -l guix.scm
;;
;;; Code:
(use-modules (guix packages)
             ((guix licenses) #:prefix license:)
             (guix git-download)
             (guix gexp)
             (guix build-system gnu)
             (guix build-system glib-or-gtk)
             (guix utils)
             (gnu packages)
             (gnu packages autotools)
             (gnu packages gettext)
             (gnu packages glib)
             (gnu packages gnome)
             (gnu packages guile)
             (gnu packages guile-xyz)
             (gnu packages libffi)
             (gnu packages pkg-config)
             (gnu packages texinfo)
             (ice-9 match))

(define %source-dir (dirname (current-filename)))


(define-public guile-g-golf-git
  (let ((commit   "6df7dac25cef0b7b94b354ee945448ad202fb1cc")
        (revision "0"))
	(package
      (inherit guile-g-golf)
      (name "guile-g-golf")
      (version (git-version "0.1.0" revision commit))
      (source
       (origin
         (method git-fetch)
         (uri (git-reference
               (url "https://git.savannah.gnu.org/git/g-golf.git")
               (commit commit)))
         (file-name (git-file-name name version))
         (sha256
          (base32 "01d71xi67sqc2vr3rfyl9ijxg3sp87qxvmfq2v3198prvn6qslwq"))))
      (propagated-inputs
       (list gobject-introspection-next))

      )))



(package
  (name "gde_appmenu")
  (version "0.1.1")
  (source (local-file %source-dir
                        #:recursive? #t
                        #:select? (git-predicate %source-dir)))
  (build-system gnu-build-system)
  (arguments `())
  (native-inputs
    (list autoconf
      automake
      pkg-config))
  (inputs (list
  		  guile-3.0
  		  guile-lib
  		  guile-g-golf-git))
  (synopsis "")
  (description "")
  (home-page "")
  (license license:gpl3+))

