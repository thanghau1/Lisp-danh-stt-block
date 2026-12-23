;;; ======================================================================
;;; DSTTTBL.LSP - Danh so thu tu (text) theo block
;;; Lenh: DSTTTBL  hoac  DANHSOTHUTUTHEOBLOCK
;;; - Chon/nhap text mau (A1, B1, 5, K-01...) -> tu tang theo buoc nhay
;;; - Kieu danh: theo thu tu dat block / theo hang / theo cot
;;; - Huong X (Trai-Phai / Phai-Trai), Huong Y (Duoi-Tren / Tren-Duoi)
;;; - Zic zac, xoay chu theo block (chu luon doc duoc), lech vi tri
;;; ======================================================================
(vl-load-com)

;; ---------- DCL (ghi ra file tam) ----------
(defun dst:dcl (/ f fn)
  (setq fn (vl-filename-mktemp "dst" nil ".dcl"))
  (setq f (open fn "w"))
  (foreach l
    '("dstttbl : dialog {"
      "  label = \"DSTTTBL - Danh so thu tu theo block\";"
      "  : boxed_column {"
      "    label = \"Text mau / so bat dau\";"
      "    : row {"
      "      : edit_box { key = \"txt\"; label = \"Text mau:\"; edit_width = 14; }"
      "      : button { key = \"pick\"; label = \"Chon text <\"; width = 12; fixed_width = true; }"
      "      : button { key = \"pickb\"; label = \"Chon block <\"; width = 12; fixed_width = true; }"
      "    }"
      "    : row {"
      "      : edit_box { key = \"step\"; label = \"Buoc nhay:\"; edit_width = 5; }"
      "      : edit_box { key = \"hgt\"; label = \"Cao chu:\"; edit_width = 7; }"
      "    }"
      "    : text { key = \"refinfo\"; width = 50; }"
      "    : toggle { key = \"rel\"; label = \"Theo vi tri text mau so voi block mau (cac so tiep theo cach block y nhu vay)\"; }"
      "    : toggle { key = \"del\"; label = \"Xoa text mau sau khi rai so\"; }"
      "  }"
      "  : boxed_radio_column {"
      "    key = \"mode\"; label = \"Kieu danh so\";"
      "    : radio_button { key = \"m0\"; label = \"Theo thu tu dat block (thu tu ve)\"; }"
      "    : radio_button { key = \"m1\"; label = \"Theo hang (chay ngang, het hang sang hang ke)\"; }"
      "    : radio_button { key = \"m2\"; label = \"Theo cot (chay doc, het cot sang cot ke)\"; }"
      "  }"
      "  : row {"
      "    : boxed_radio_row { key = \"xd\"; label = \"Huong X\";"
      "      : radio_button { key = \"x0\"; label = \"Trai -> Phai\"; }"
      "      : radio_button { key = \"x1\"; label = \"Phai -> Trai\"; }"
      "    }"
      "    : boxed_radio_row { key = \"yd\"; label = \"Huong Y\";"
      "      : radio_button { key = \"y0\"; label = \"Duoi -> Tren\"; }"
      "      : radio_button { key = \"y1\"; label = \"Tren -> Duoi\"; }"
      "    }"
      "  }"
      "  : row {"
      "    : toggle { key = \"zz\"; label = \"Zic zac (dao chieu hang/cot le)\"; }"
      "    : edit_box { key = \"tol\"; label = \"Dung sai hang/cot (0=tu dong):\"; edit_width = 7; }"
      "  }"
      "  : boxed_column {"
      "    label = \"Text dat tai block\";"
      "    : toggle { key = \"rot\"; label = \"Xoay chu theo goc block (chu luon doc duoc, khong bi nguoc)\"; }"
      "    : toggle { key = \"ctr\"; label = \"Chu can giua (Middle Center) tai diem dat\"; }"
      "    : boxed_radio_row { key = \"pos\"; label = \"Vi tri dat\";"
      "      : radio_button { key = \"p0\"; label = \"Tam block\"; }"
      "      : radio_button { key = \"p1\"; label = \"Diem chen block\"; }"
      "    }"
      "    : row {"
      "      : edit_box { key = \"dx\"; label = \"Lech X:\"; edit_width = 7; }"
      "      : edit_box { key = \"dy\"; label = \"Lech Y:\"; edit_width = 7; }"
      "    }"
      "    : edit_box { key = \"flt\"; label = \"Loc ten block (trong = tat ca):\"; edit_width = 16; }"
      "  }"
      "  ok_cancel;"
      "}")
    (write-line l f))
  (close f)
  fn)

;; ---------- gia tri mac dinh (nho giua cac lan chay) ----------
(defun dst:init ()
  (if (not *dst:txt*)  (setq *dst:txt* "A1"))
  (if (not *dst:step*) (setq *dst:step* "1"))
  (if (not *dst:hgt*)
    (setq *dst:hgt* (dst:n2s (if (> (getvar "TEXTSIZE") 0) (getvar "TEXTSIZE") 2.5))))
  (if (not *dst:mode*) (setq *dst:mode* "m1"))
  (if (not *dst:xd*)   (setq *dst:xd* "x0"))
  (if (not *dst:yd*)   (setq *dst:yd* "y0"))
  (if (not *dst:zz*)   (setq *dst:zz* "0"))
  (if (not *dst:tol*)  (setq *dst:tol* "0"))
  (if (not *dst:rot*)  (setq *dst:rot* "1"))
  (if (not *dst:ctr*)  (setq *dst:ctr* "1"))
  (if (not *dst:pos*)  (setq *dst:pos* "p0"))
  (if (not *dst:dx*)   (setq *dst:dx* "0"))
  (if (not *dst:dy*)   (setq *dst:dy* "0"))
  (if (not *dst:flt*)  (setq *dst:flt* ""))
  (if (not *dst:rel*)  (setq *dst:rel* "0"))
  (if (not *dst:del*)  (setq *dst:del* "0"))
)

(defun dst:n2s (v / s)
  (setq s (rtos v 2 4))
  (if (vl-string-search "." s)
    (setq s (vl-string-right-trim "." (vl-string-right-trim "0" s))))
  s)

(defun dst:settiles ()
  (set_tile "txt" *dst:txt*)   (set_tile "step" *dst:step*) (set_tile "hgt" *dst:hgt*)
  (set_tile "mode" *dst:mode*) (set_tile "xd" *dst:xd*)     (set_tile "yd" *dst:yd*)
  (set_tile "zz" *dst:zz*)     (set_tile "tol" *dst:tol*)   (set_tile "rot" *dst:rot*)
  (set_tile "ctr" *dst:ctr*)   (set_tile "pos" *dst:pos*)
  (set_tile "dx" *dst:dx*)     (set_tile "dy" *dst:dy*)     (set_tile "flt" *dst:flt*)
  (set_tile "rel" *dst:rel*)   (set_tile "del" *dst:del*)
  (dst:modes))

(defun dst:getvals ()
  (setq *dst:txt*  (get_tile "txt")  *dst:step* (get_tile "step") *dst:hgt* (get_tile "hgt")
        *dst:mode* (get_tile "mode") *dst:xd*   (get_tile "xd")   *dst:yd*  (get_tile "yd")
        *dst:zz*   (get_tile "zz")   *dst:tol*  (get_tile "tol")  *dst:rot* (get_tile "rot")
        *dst:ctr*  (get_tile "ctr")  *dst:pos*  (get_tile "pos")
        *dst:dx*   (get_tile "dx")   *dst:dy*   (get_tile "dy")   *dst:flt* (get_tile "flt")
        *dst:rel*  (get_tile "rel")  *dst:del*  (get_tile "del")))

;; kieu "theo thu tu dat block" thi khong can huong/zic zac/dung sai
(defun dst:modes (/ m ok r)
  (setq m (get_tile "mode") ok (dst:relok))
  (foreach k '("xd" "yd" "zz" "tol") (mode_tile k (if (= m "m0") 1 0)))
  (if (not ok) (set_tile "rel" "0"))
  (mode_tile "rel" (if ok 0 1))
  (setq r (and ok (= (get_tile "rel") "1")))
  (foreach k '("pos" "ctr" "dx" "dy") (mode_tile k (if r 1 0)))
  (set_tile "refinfo"
    (if (dst:refed)
      (strcat "Block mau: " (cdr (assoc 2 (dst:refed))))
      "Block mau: (chua chon)")))

;; ---------- chon text mau ----------
(defun dst:picksample (/ s e ed)
  (setq s (entsel "\nChon text mau (TEXT/MTEXT): "))
  (if s
    (progn
      (setq e (car s) ed (entget e))
      (if (member (cdr (assoc 0 ed)) '("TEXT" "MTEXT"))
        (setq *dst:sample* e
              *dst:txt*    (cdr (assoc 1 ed))
              *dst:hgt*    (dst:n2s (cdr (assoc 40 ed))))
        (princ "\nDoi tuong chon khong phai TEXT/MTEXT.")))))

(defun dst:sampleed (/ r)
  (if *dst:sample*
    (progn
      (setq r (vl-catch-all-apply 'entget (list *dst:sample*)))
      (if (or (vl-catch-all-error-p r) (null r)) nil r))))

;; chon block mau (block ma text mau dang nam canh)
(defun dst:pickblock (/ r)
  (setq r (entsel "\nChon block mau (block nam canh text mau): "))
  (if r
    (if (= (cdr (assoc 0 (entget (car r)))) "INSERT")
      (setq *dst:refblk* (car r))
      (princ "\nDoi tuong chon khong phai block."))))

(defun dst:refed (/ r)
  (if *dst:refblk*
    (progn
      (setq r (vl-catch-all-apply 'entget (list *dst:refblk*)))
      (if (or (vl-catch-all-error-p r) (null r)) nil
        (if (= (cdr (assoc 0 r)) "INSERT") r nil)))))

(defun dst:relok () (and (dst:sampleed) (dst:refed) t))

(defun dst:g (ed code def / a) (if (setq a (assoc code ed)) (cdr a) def))

;; tinh vi tri text mau so voi block mau: (lx ly goc-tuong-doi goc-text)
(defun dst:calcrel (/ ted bed tp ins r sx sy dx dy ta)
  (setq ted (dst:sampleed) bed (dst:refed))
  (setq tp (if (and (= (dst:g ted 0 "") "TEXT") (assoc 11 ted)
                    (or (/= 0 (dst:g ted 72 0)) (/= 0 (dst:g ted 73 0))))
             (cdr (assoc 11 ted))
             (cdr (assoc 10 ted))))
  (setq ta (if (and (= (dst:g ted 0 "") "MTEXT") (assoc 11 ted))
             (angle '(0.0 0.0 0.0) (cdr (assoc 11 ted)))
             (dst:g ted 50 0.0)))
  (setq ins (cdr (assoc 10 bed)) r (dst:g bed 50 0.0)
        sx (dst:g bed 41 1.0) sy (dst:g bed 42 1.0))
  (if (equal sx 0.0 1e-9) (setq sx 1.0))
  (if (equal sy 0.0 1e-9) (setq sy 1.0))
  (setq dx (- (car tp) (car ins)) dy (- (cadr tp) (cadr ins)))
  (list (/ (+ (* dx (cos r)) (* dy (sin r))) sx)
        (/ (- (* dy (cos r)) (* dx (sin r))) sy)
        (- ta r)
        ta))

;; ---------- tien ich ----------
(defun dst:digit (c) (and (= (strlen c) 1) (>= c "0") (<= c "9")))

;; tach text mau: (tien-to so be-rong-so-0 hau-to)
(defun dst:parse (s / i j num)
  (setq i (strlen s))
  (while (and (> i 0) (not (dst:digit (substr s i 1)))) (setq i (1- i)))
  (if (= i 0)
    (list s 1 0 "")
    (progn
      (setq j i)
      (while (and (> j 1) (dst:digit (substr s (1- j) 1))) (setq j (1- j)))
      (setq num (substr s j (1+ (- i j))))
      (list (substr s 1 (1- j))
            (atoi num)
            (if (and (> (strlen num) 1) (= (substr num 1 1) "0")) (strlen num) 0)
            (substr s (1+ i))))))

(defun dst:numstr (n w / s)
  (setq s (itoa n))
  (while (< (strlen s) w) (setq s (strcat "0" s)))
  s)

(defun dst:hex (h / n)
  (setq n 0.0)
  (foreach c (vl-string->list (strcase h))
    (setq n (+ (* n 16.0) (if (>= c 65) (- c 55) (- c 48)))))
  n)

(defun dst:bbox (e / o mn mx r)
  (setq o (vlax-ename->vla-object e))
  (setq r (vl-catch-all-apply 'vla-getboundingbox (list o 'mn 'mx)))
  (if (vl-catch-all-error-p r)
    nil
    (list (vlax-safearray->list mn) (vlax-safearray->list mx))))

;; goc chu luon doc duoc: (90,270] thi quay 180
(defun dst:readable (a)
  (setq a (rem (+ a (* 4 pi)) (* 2 pi)))
  (if (and (> a (+ (/ pi 2) 1e-6)) (<= a (+ (* 1.5 pi) 1e-6)))
    (setq a (rem (+ a pi) (* 2 pi))))
  a)

(defun dst:set (ed code val / a)
  (if (setq a (assoc code ed))
    (subst (cons code val) a ed)
    (append ed (list (cons code val)))))

;; ---------- tao text (copy thuoc tinh tu text mau neu co) ----------
(defun dst:mk (pt ang str hgt ctr / ed ty)
  (setq ed (dst:sampleed))
  (setq ty (if ed (cdr (assoc 0 ed)) ""))
  (cond
    ((= ty "MTEXT")
     (setq ed (vl-remove-if '(lambda (x) (member (car x) '(-1 5 330 3))) ed))
     (setq ed (dst:set ed 10 pt))
     (setq ed (dst:set ed 11 (list (cos ang) (sin ang) 0.0)))
     (setq ed (dst:set ed 50 ang))
     (setq ed (dst:set ed 40 hgt))
     (setq ed (dst:set ed 1 str))
     (if ctr (setq ed (dst:set ed 71 5)))
     (entmake ed))
    ((= ty "TEXT")
     (setq ed (vl-remove-if '(lambda (x) (member (car x) '(-1 5 330))) ed))
     (setq ed (dst:set ed 10 pt))
     (setq ed (dst:set ed 50 ang))
     (setq ed (dst:set ed 40 hgt))
     (setq ed (dst:set ed 1 str))
     (if ctr (setq ed (dst:set (dst:set ed 72 1) 73 2)))
     (if (or ctr (/= 0 (dst:g ed 72 0)) (/= 0 (dst:g ed 73 0))) (setq ed (dst:set ed 11 pt)))
     (entmake ed))
    (t
     (setq ed (list (cons 0 "TEXT") (cons 8 (getvar "CLAYER")) (cons 10 pt)
                    (cons 40 hgt) (cons 1 str) (cons 50 ang)
                    (cons 7 (getvar "TEXTSTYLE"))))
     (if ctr (setq ed (append ed (list (cons 72 1) (cons 11 pt) (cons 73 2)))))
     (entmake ed))))

;; ---------- sap xep ----------
;; gk: chi so khoa nhom (hang/cot), ik: chi so khoa trong nhom
(defun dst:order (items gk gasc ik iasc tol zz / sorted rows cur base res ri)
  (setq sorted
    (vl-sort items
      (function (lambda (a b)
        (if gasc (< (nth gk a) (nth gk b)) (> (nth gk a) (nth gk b)))))))
  (setq rows nil cur nil)
  (foreach it sorted
    (if (and cur (<= (abs (- (nth gk it) base)) tol))
      (setq cur (cons it cur))
      (progn
        (if cur (setq rows (cons (reverse cur) rows)))
        (setq cur (list it) base (nth gk it)))))
  (if cur (setq rows (cons (reverse cur) rows)))
  (setq rows (reverse rows) res nil ri 0)
  (foreach r rows
    (setq r (vl-sort r
              (function (lambda (a b)
                (if iasc (< (nth ik a) (nth ik b)) (> (nth ik a) (nth ik b)))))))
    (if (and zz (= (rem ri 2) 1)) (setq r (reverse r)))
    (setq res (append res r) ri (1+ ri)))
  res)

;; ---------- thuc hien ----------
(defun dst:run (/ ss i e ed ins rot bb cx cy hh ww items step hgt tol dx dy
                  ctr zz useRot useIns flt pr pre num wid suf ord cnt sumd th
                  bx by pt ang str doc m rel relv sx sy)
  (setq step (atoi *dst:step*)
        hgt  (distof *dst:hgt*)
        tol  (distof *dst:tol*)
        dx   (distof *dst:dx*)
        dy   (distof *dst:dy*))
  (if (= step 0) (setq step 1))
  (if (or (null hgt) (<= hgt 0)) (setq hgt 2.5))
  (if (null tol) (setq tol 0.0))
  (if (null dx) (setq dx 0.0))
  (if (null dy) (setq dy 0.0))
  (setq ctr  (= *dst:ctr* "1")
        zz   (= *dst:zz* "1")
        useRot (= *dst:rot* "1")
        useIns (= *dst:pos* "p1")
        m    *dst:mode*)
  (setq rel (and (= *dst:rel* "1") (dst:relok)))
  (if rel (setq relv (dst:calcrel) ctr nil))
  (setq flt (if (/= *dst:flt* "")
              (list (cons 0 "INSERT") (cons 2 *dst:flt*))
              (list (cons 0 "INSERT"))))
  (princ "\nQuet chon vung chua cac block can danh so: ")
  (setq ss (ssget flt))
  (if (null ss)
    (princ "\nKhong chon duoc block nao.")
    (progn
      ;; thu thap thong tin block
      (setq i 0 items nil sumd 0.0)
      (repeat (sslength ss)
        (setq e (ssname ss i) ed (entget e) i (1+ i)
              ins (cdr (assoc 10 ed))
              rot (if (assoc 50 ed) (cdr (assoc 50 ed)) 0.0)
              bb  (dst:bbox e))
        (if bb
          (setq cx (/ (+ (car (car bb)) (car (cadr bb))) 2.0)
                cy (/ (+ (cadr (car bb)) (cadr (cadr bb))) 2.0)
                ww (- (car (cadr bb)) (car (car bb)))
                hh (- (cadr (cadr bb)) (cadr (car bb))))
          (setq cx (car ins) cy (cadr ins) ww 0.0 hh 0.0))
        (setq items (cons (list e cx cy ins rot hh ww (dst:hex (cdr (assoc 5 ed)))
                               (dst:g ed 41 1.0) (dst:g ed 42 1.0))
                         items)))
      (setq items (reverse items))
      ;; sap xep
      (cond
        ((= m "m0")
         (setq ord (vl-sort items (function (lambda (a b) (< (nth 7 a) (nth 7 b)))))))
        ((= m "m1")
         (if (<= tol 0)
           (progn (foreach it items (setq sumd (+ sumd (nth 5 it))))
                  (setq tol (max 1e-4 (* 0.5 (/ sumd (length items)))))))
         (setq ord (dst:order items 2 (= *dst:yd* "y0") 1 (= *dst:xd* "x0") tol zz)))
        (t
         (if (<= tol 0)
           (progn (foreach it items (setq sumd (+ sumd (nth 6 it))))
                  (setq tol (max 1e-4 (* 0.5 (/ sumd (length items)))))))
         (setq ord (dst:order items 1 (= *dst:xd* "x0") 2 (= *dst:yd* "y0") tol zz))))
      ;; rai text
      (setq pr  (dst:parse *dst:txt*)
            pre (car pr) num (cadr pr) wid (caddr pr) suf (cadddr pr))
      (setq doc (vla-get-activedocument (vlax-get-acad-object)))
      (vla-startundomark doc)
      (setq cnt 0)
      (foreach it ord
        (setq th (nth 4 it))
        (if rel
          (setq sx (nth 8 it) sy (nth 9 it)
                bx (car (nth 3 it)) by (cadr (nth 3 it))
                pt (list (+ bx (- (* (car relv) sx (cos th)) (* (cadr relv) sy (sin th))))
                         (+ by (+ (* (car relv) sx (sin th)) (* (cadr relv) sy (cos th))))
                         (if (caddr (nth 3 it)) (caddr (nth 3 it)) 0.0))
                ang (if useRot (dst:readable (+ th (caddr relv))) (cadddr relv)))
          (progn
            (setq th (if useRot th 0.0))
            (if useIns
              (setq bx (car (nth 3 it)) by (cadr (nth 3 it)))
              (setq bx (nth 1 it) by (nth 2 it)))
            (setq pt (list (+ bx (- (* dx (cos th)) (* dy (sin th))))
                           (+ by (+ (* dx (sin th)) (* dy (cos th))))
                           (if (caddr (nth 3 it)) (caddr (nth 3 it)) 0.0)))
            (setq ang (if useRot (dst:readable (nth 4 it)) 0.0))))
        (setq str (strcat pre (dst:numstr num wid) suf))
        (dst:mk pt ang str hgt ctr)
        (setq num (+ num step) cnt (1+ cnt)))
      (if (and (= *dst:del* "1") (dst:sampleed))
        (progn (entdel *dst:sample*) (setq *dst:sample* nil)))
      (vla-endundomark doc)
      (princ (strcat "\nDa danh so " (itoa cnt) " block. Text cuoi cung: "
                     pre (dst:numstr (- num step) wid) suf)))))

;; ---------- lenh chinh ----------
(defun dst:main (/ dcl id what)
  (dst:init)
  ;; buoc 1: chon so (text mau), buoc 2: chon block mau, roi moi hien bang
  (princ "\nBuoc 1: chon text/so mau (Enter = tu nhap trong bang).")
  (setq *dst:sample* nil)
  (dst:picksample)
  (if (dst:sampleed)
    (progn
      (dst:pickblock)
      (if (dst:relok) (setq *dst:rel* "1"))))
  (setq dcl (dst:dcl) id (load_dialog dcl) what 99)
  (while (>= what 2)
    (if (not (new_dialog "dstttbl" id))
      (progn (princ "\nLoi nap hop thoai DCL.") (setq what 0))
      (progn
        (dst:settiles)
        (action_tile "mode"   "(dst:modes)")
        (action_tile "rel"    "(dst:modes)")
        (action_tile "pick"   "(dst:getvals)(done_dialog 2)")
        (action_tile "pickb"  "(dst:getvals)(done_dialog 3)")
        (action_tile "accept" "(dst:getvals)(done_dialog 1)")
        (action_tile "cancel" "(done_dialog 0)")
        (setq what (start_dialog))
        (cond ((= what 2) (dst:picksample))
              ((= what 3) (dst:pickblock))))))
  (unload_dialog id)
  (vl-file-delete dcl)
  (if (= what 1) (dst:run))
  (princ))

(defun c:DSTTTBL () (dst:main))
(defun c:DANHSOTHUTUTHEOBLOCK () (dst:main))

(princ "\nDa nap DSTTTBL / DANHSOTHUTUTHEOBLOCK - Danh so thu tu theo block.")
(princ)
