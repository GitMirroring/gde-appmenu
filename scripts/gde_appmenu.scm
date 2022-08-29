#! /bin/sh
# -*- mode: scheme; coding: utf-8 -*-
export export GUILE_LOAD_PATH=`pkg-config g-golf-1.0 --variable=sitedir`:${GUILE_LOAD_PATH}
export GUILE_LOAD_COMPILED_PATH=`pkg-config g-golf-1.0 --variable=siteccachedir`:${GUILE_LOAD_COMPILED_PATH}
export LD_LIBRARY_PATH=`pkg-config g-golf-1.0 --variable=libdir`:${LD_LIBRARY_PATH}
exec guile -e main -s "$0" "$@"
!#

;;;     Copyright 2011, 2013, 2022 Li-Cheng (Andy) Tai
;;;                      atai@atai.org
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


(use-modules (ice-9 hash-table)
             (ice-9 receive)
             (ice-9 format)
             ((rnrs) :version (6) #:prefix r6rs:)
             (system vm trace)
             (sxml simple)
             (scripts utils)
             )
; constant strings
(define str_applications "applications")
(define str_xdg_data_dirs "XDG_DATA_DIRS")

; end constant strings

(define (find_files_in_dirs dirs pattern) ; dirs is list of directories, pattern is a regex
  (append-map (lambda (dir) (find-files dir pattern)) dirs))

(define (find_desktop_files)
  (let ((data_dirs  (search-path-as-string->list (getenv str_xdg_data_dirs))))
     (if (null? data_dirs)
         (#f)
         (find_files_in_dirs data_dirs ".*\\.desktop$")
     )))


(define (find_menu_files)
  (let ((data_dirs  (search-path-as-string->list (getenv str_xdg_data_dirs))))
     (if (null? data_dirs)
         (#f)
         (find_files_in_dirs data_dirs ".*\\.menu$")
     )))


(eval-when (expand load eval)
           (use-modules (oop goops))

           (default-duplicate-binding-handler
             '(merge-generics replace warn-override-core warn last))

           (use-modules (g-golf))
           (use-modules (g-golf glib))
           (g-irepository-require "GLib")
           (for-each (lambda (name)
                       (gi-import-by-name "GLib" name))
                     '("markup_escape_text"
                       "Source"))
           (g-irepository-require "Gdk" #:version "3.0")
           (for-each (lambda (name)
                       (gi-import-by-name "Gdk" name))
                     '("Display"
                       "EventOwnerChange"
                       "Atom"))
           (g-irepository-require "Gtk" #:version "3.0")
           (for-each (lambda (name)
                       (gi-import-by-name "Gtk" name))
                     '("Application"
                       "ApplicationWindow"
                       "Box"
                       "Button"
                       "CellRendererText"
                       "Clipboard"
                       "Label"
                       "ListStore"
                       "ScrolledWindow"
                       "TreeIter"
                       "TreeModel"
                       "TreeView"
                       "TreeViewColumn"
                       "TreeSelection"
                       "main_quit"
                       ))

           (g-irepository-require "Pango")
           (for-each (lambda (name)
                       (gi-import-by-name "Pango" name))
                     '("EllipsizeMode"))
           )

(define (read_as_xml file_path)
   (let* ((port (open-input-file file_path)))
          (xml->sxml port)))

(define (activate-callback app)
  (let* ((menu_files (find_menu_files))
         (desktop_files (find_desktop_files))
        (menu_file (list-ref menu_files 0))
        (menu (read_as_xml menu_file))

         (window (make <gtk-application-window>
                   #:application app
                   #:default-height 50
                   #:default-width 200)))
    (connect window
             'delete-event
             (lambda (window event)
               (gtk-widget-destroy window)
               #f)) ;; do not stop the event propagation
    (connect window 'destroy
             (lambda (object)
               (gtk-main-quit)
               #f))

    (display menu_file)
    (display menu)
    (show-all window)
    ))



(define (main args)
  (let ((prog_name "gde_appmenu")
        (version_string "0.1")
        (app (make <gtk-application>
               #:application-id "org.atai.gde_appmenu")))
    (format #t "~:a ~:a Copyright 2022 Li-Cheng (Andy) Tai ~%" prog_name  version_string)
    (format #t "License: GNU GPL3+ ~%")
    (connect app 'activate activate-callback)
    (let ((status (g-application-run app (length args) args)))
      (exit status))))

