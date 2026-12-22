;;;; android-widget.lisp - Java classes of android-widget, their methods' bodies in DEX constructs (tools/dexpar/jsrc.java).
;;;; SPDX-License-Identifier: GPL-3.0-or-later
;;;;
;;;; From ScarletNX's src/android/framework, commit 0f2475458 [SCARLETNX-ANDROID] [DEXFMT] [DEX039].
;;;; dex-* names the Dalvik instruction an operation is, java-* a shape of src/os/android/defjava.lisp.

(in-package :os.android)

(java-class "Landroid/widget/AbsListView;"
  (:super "Landroid/widget/AdapterView;"
    :interfaces
    ("Landroid/text/TextWatcher;" "Landroid/view/ViewTreeObserver$OnGlobalLayoutListener;"
      "Landroid/widget/Filter$FilterListener;" "Landroid/view/ViewTreeObserver$OnTouchModeChangeListener;")
    :access (:public :abstract) :source "android/widget/AbsListView.java")
  (:field "CHOICE_MODE_NONE" "I" (:public :static :final) 0)
  (:field "CHOICE_MODE_SINGLE" "I" (:public :static :final) 1)
  (:field "CHOICE_MODE_MULTIPLE" "I" (:public :static :final) 2)
  (:field "CHOICE_MODE_MULTIPLE_MODAL" "I" (:public :static :final) 3)
  (:field "TRANSCRIPT_MODE_DISABLED" "I" (:public :static :final) 0)
  (:field "TRANSCRIPT_MODE_NORMAL" "I" (:public :static :final) 1)
  (:field "TRANSCRIPT_MODE_ALWAYS_SCROLL" "I" (:public :static :final) 2)
  (:field "mAdapter" "Landroid/widget/ListAdapter;")
  (:field "choiceMode" "I" (:private))
  (:field "checkStates" "Landroid/util/SparseBooleanArray;" (:private :final))
  (:field "onScrollListener" "Landroid/widget/AbsListView$OnScrollListener;" (:private))
  (:field "selector" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "drawSelectorOnTop" "Z" (:private))
  (:field "stackFromBottom" "Z" (:private))
  (:field "fastScroll" "Z" (:private))
  (:field "textFilter" "Z" (:private))
  (:field "smoothScrollbar" "Z" (:private))
  (:field "scrollingCache" "Z" (:private))
  (:field "transcriptMode" "I" (:private))
  (:field "cacheColorHint" "I" (:private))
  (:field "touchSlop" "I" (:private :final))
  (:field "downX" "F" (:private))
  (:field "downY" "F" (:private))
  (:field "lastY" "F" (:private))
  (:field "dragging" "Z" (:private))
  (:field "dataSetObserver" "Landroid/database/DataSetObserver;" (:private :final))
  (:field "selectedChildViewEnabled" "Z" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AdapterView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "choiceMode" "I" (dex-sget :self "CHOICE_MODE_NONE" "I"))
    (java-set-field "checkStates" "Landroid/util/SparseBooleanArray;"
      (java-new "Landroid/util/SparseBooleanArray;" "()V"))
    (java-set-field "smoothScrollbar" "Z" 1)
    (java-set-field "dataSetObserver" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/AbsListView$1;" "(Landroid/widget/AbsListView;)V" this))
    (java-set-field "touchSlop" "I"
      (dex-invoke-virtual
        (dex-invoke-static "Landroid/view/ViewConfiguration;" "get"
          "(Landroid/content/Context;)Landroid/view/ViewConfiguration;" context)
        "Landroid/view/ViewConfiguration;" "getScaledTouchSlop" "()I"))
    (dex-invoke-virtual this :self "setFocusableInTouchMode" "(Z)V" 1)
    (dex-invoke-virtual this :self "setWillNotDraw" "(Z)V" 0))
  (:method "getAdapter" "()Landroid/widget/ListAdapter;" () (:public)
    (java-return (java-field "mAdapter" "Landroid/widget/ListAdapter;")))
  (:method "setAdapter" "(Landroid/widget/ListAdapter;)V" (adapter) (:public)
    (when (dex-if-nez (java-field "mAdapter" "Landroid/widget/ListAdapter;"))
      (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/ListAdapter;")
        "Landroid/widget/ListAdapter;" "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V"
        (java-field "dataSetObserver" "Landroid/database/DataSetObserver;")))
    (java-set-field "mAdapter" "Landroid/widget/ListAdapter;" adapter)
    (when (dex-if-nez adapter)
      (dex-invoke-interface adapter "Landroid/widget/ListAdapter;" "registerDataSetObserver"
        "(Landroid/database/DataSetObserver;)V"
        (java-field "dataSetObserver" "Landroid/database/DataSetObserver;")))
    (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
      "Landroid/util/SparseBooleanArray;" "clear" "()V")
    (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I" 0)
    (dex-iput this "Landroid/widget/AdapterView;" "selectedPosition" "I"
      (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I"))
    (dex-invoke-virtual this :self "updateEmptyStatus" "()V")
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getSelectedView" "()Landroid/view/View;" () (:public)
    (let ((i (dex-sub-int (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I")
               (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))))
      (java-return (if (and
                         (dex-if-gez i)
                         (dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I")))
                     (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)
                     0))))
  (:method "setChoiceMode" "(I)V" (choice-mode) (:public)
    (java-set-field "choiceMode" "I" choice-mode)
    (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
      "Landroid/util/SparseBooleanArray;" "clear" "()V"))
  (:method "getChoiceMode" "()I" () (:public) (java-return (java-field "choiceMode" "I")))
  (:method "setItemChecked" "(IZ)V" (position value) (:public)
    (when (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_NONE" "I")) (java-return))
    (when (and
            (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_SINGLE" "I"))
            (dex-if-nez value))
      (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
        "Landroid/util/SparseBooleanArray;" "clear" "()V"))
    (if (dex-if-nez value)
      (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
        "Landroid/util/SparseBooleanArray;" "put" "(IZ)V" position 1)
      (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
        "Landroid/util/SparseBooleanArray;" "delete" "(I)V" position))
    (dex-invoke-virtual this :self "refreshChecked" "()V"))
  (:method "isItemChecked" "(I)Z" (position) (:public)
    (java-return (b2i (and
                        (dex-if-ne (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_NONE" "I"))
                        (dex-if-nez (dex-invoke-virtual
                                      (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                                      "Landroid/util/SparseBooleanArray;" "get" "(I)Z" position))))))
  (:method "getCheckedItemPosition" "()I" () (:public)
    (java-return (if (and
                       (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_SINGLE" "I"))
                       (dex-if-eq
                         (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                           "Landroid/util/SparseBooleanArray;" "size" "()I") 1))
                   (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                     "Landroid/util/SparseBooleanArray;" "keyAt" "(I)I" 0)
                   (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I"))))
  (:method "getCheckedItemPositions" "()Landroid/util/SparseBooleanArray;" () (:public)
    (java-return (if (dex-if-ne (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_NONE" "I"))
                   (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                   0)))
  (:method "getCheckedItemCount" "()I" () (:public)
    (let ((n 0))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual
                                   (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                                   "Landroid/util/SparseBooleanArray;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (when (dex-if-nez (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                              "Landroid/util/SparseBooleanArray;" "valueAt" "(I)Z" i))
            (setq n (dex-add-int n 1)))))
      (java-return n)))
  (:method "getCheckedItemIds" "()[J" () (:public)
    (when (or
            (dex-if-eqz (java-field "mAdapter" "Landroid/widget/ListAdapter;"))
            (not (dex-if-nez (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/ListAdapter;")
                               "Landroid/widget/ListAdapter;" "hasStableIds" "()Z"))))
      (java-return (dex-new-array "[J" 0)))
    (let ((ids (dex-new-array "[J" (dex-invoke-virtual this :self "getCheckedItemCount" "()I"))))
      (let* ((i 0) (n 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual
                                   (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                                   "Landroid/util/SparseBooleanArray;" "size" "()I"))
                    (setq i (dex-add-int i 1)))
          (when (dex-if-nez (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                              "Landroid/util/SparseBooleanArray;" "valueAt" "(I)Z" i))
            (let* ((%array-3 ids)
                   (%index-4 (let* ((%old-5 n) (%new-6 (dex-add-int %old-5 1))) (setq n %new-6) %old-5)))
              (dex-aput-wide %array-3 %index-4
                (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/ListAdapter;")
                  "Landroid/widget/ListAdapter;" "getItemId" "(I)J"
                  (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                    "Landroid/util/SparseBooleanArray;" "keyAt" "(I)I" i)))))))
      (java-return ids)))
  (:method "clearChoices" "()V" () (:public)
    (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
      "Landroid/util/SparseBooleanArray;" "clear" "()V")
    (dex-invoke-virtual this :self "refreshChecked" "()V"))
  (:method "refreshChecked" "()V" () ()
    :form
    (let ((ch 0))
      (block method
        (when (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_NONE" "I")) (java-return))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                      (setq i (dex-add-int i 1)))
            (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
              (let ((on (dex-invoke-virtual (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                          "Landroid/util/SparseBooleanArray;" "get" "(I)Z"
                          (dex-add-int (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I") i))))
                (if (java-instance ch "Landroid/widget/Checkable;" c)
                  (dex-invoke-interface ch "Landroid/widget/Checkable;" "setChecked" "(Z)V" on)
                  (dex-invoke-virtual c "Landroid/view/View;" "setActivated" "(Z)V" on)))))))))
  (:method "performItemClick" "(Landroid/view/View;IJ)Z" (view position id) (:public)
    (if (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_SINGLE" "I"))
      (dex-invoke-virtual this :self "setItemChecked" "(IZ)V" position 1)
      (when (or
              (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_MULTIPLE" "I"))
              (dex-if-eq (java-field "choiceMode" "I") (dex-sget :self "CHOICE_MODE_MULTIPLE_MODAL" "I")))
        (dex-invoke-virtual this :self "setItemChecked" "(IZ)V" position
          (b2i (not (dex-if-nez (dex-invoke-virtual
                                  (java-field "checkStates" "Landroid/util/SparseBooleanArray;")
                                  "Landroid/util/SparseBooleanArray;" "get" "(I)Z" position)))))))
    (java-return (dex-invoke-super this "Landroid/widget/AdapterView;" "performItemClick"
                   "(Landroid/view/View;IJ)Z" view position id)))
  (:method "setOnScrollListener" "(Landroid/widget/AbsListView$OnScrollListener;)V" (l) (:public)
    (java-set-field "onScrollListener" "Landroid/widget/AbsListView$OnScrollListener;" l)
    (when (dex-if-nez l) (dex-invoke-virtual this :self "reportScroll" "()V")))
  (:method "reportScroll" "()V" () ()
    (when (dex-if-nez (java-field "onScrollListener" "Landroid/widget/AbsListView$OnScrollListener;"))
      (dex-invoke-interface (java-field "onScrollListener" "Landroid/widget/AbsListView$OnScrollListener;")
        "Landroid/widget/AbsListView$OnScrollListener;" "onScroll" "(Landroid/widget/AbsListView;III)V" this
        (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I")
        (dex-invoke-virtual this :self "getChildCount" "()I") (dex-invoke-virtual this :self "getCount" "()I"))))
  (:method "setSelector" "(Landroid/graphics/drawable/Drawable;)V" (sel) (:public)
    (java-set-field "selector" "Landroid/graphics/drawable/Drawable;" sel))
  (:method "setSelector" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setSelector" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "getSelector" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "selector" "Landroid/graphics/drawable/Drawable;")))
  (:method "setDrawSelectorOnTop" "(Z)V" (on-top) (:public) (java-set-field "drawSelectorOnTop" "Z" on-top))
  (:method "isDrawSelectorOnTop" "()Z" () (:public) (java-return (java-field "drawSelectorOnTop" "Z")))
  (:method "setStackFromBottom" "(Z)V" (stack-from-bottom) (:public)
    (java-set-field "stackFromBottom" "Z" stack-from-bottom))
  (:method "isStackFromBottom" "()Z" () (:public) (java-return (java-field "stackFromBottom" "Z")))
  (:method "setFastScrollEnabled" "(Z)V" (enabled) (:public) (java-set-field "fastScroll" "Z" enabled))
  (:method "isFastScrollEnabled" "()Z" () (:public) (java-return (java-field "fastScroll" "Z")))
  (:method "setTextFilterEnabled" "(Z)V" (text-filter-enabled) (:public)
    (java-set-field "textFilter" "Z" text-filter-enabled))
  (:method "isTextFilterEnabled" "()Z" () (:public) (java-return (java-field "textFilter" "Z")))
  (:method "setSmoothScrollbarEnabled" "(Z)V" (enabled) (:public)
    (java-set-field "smoothScrollbar" "Z" enabled))
  (:method "isSmoothScrollbarEnabled" "()Z" () (:public) (java-return (java-field "smoothScrollbar" "Z")))
  (:method "setScrollingCacheEnabled" "(Z)V" (enabled) (:public)
    (java-set-field "scrollingCache" "Z" enabled))
  (:method "isScrollingCacheEnabled" "()Z" () (:public) (java-return (java-field "scrollingCache" "Z")))
  (:method "setTranscriptMode" "(I)V" (mode) (:public) (java-set-field "transcriptMode" "I" mode))
  (:method "getTranscriptMode" "()I" () (:public) (java-return (java-field "transcriptMode" "I")))
  (:method "setCacheColorHint" "(I)V" (color) (:public) (java-set-field "cacheColorHint" "I" color))
  (:method "getCacheColorHint" "()I" () (:public) (java-return (java-field "cacheColorHint" "I")))
  (:method "setRecyclerListener" "(Landroid/widget/AbsListView$RecyclerListener;)V" (listener) (:public))
  (:method "scrollListBy" "(I)V" (y) (:public) (dex-invoke-virtual this :self "scrollContentBy" "(I)V" y))
  (:method "canScrollList" "(I)Z" (direction) (:public)
    (let ((n (dex-invoke-virtual this :self "getChildCount" "()I")))
      (when (dex-if-eqz n) (java-return 0))
      (when (dex-if-gtz direction)
        (java-return (b2i (or
                            (dex-if-lt
                              (dex-add-int (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I")
                                n) (dex-invoke-virtual this :self "getCount" "()I"))
                            (dex-if-gt
                              (dex-invoke-virtual
                                (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;"
                                  (dex-sub-int n 1)) "Landroid/view/View;" "getBottom" "()I")
                              (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
                                (dex-invoke-virtual this :self "getPaddingBottom" "()I")))))))
      (java-return (b2i (or
                          (dex-if-gtz (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))
                          (dex-if-lt
                            (dex-invoke-virtual
                              (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                              "Landroid/view/View;" "getTop" "()I")
                            (dex-invoke-virtual this :self "getPaddingTop" "()I")))))))
  (:method "smoothScrollToPosition" "(I)V" (position) (:public)
    (dex-invoke-virtual this :self "setSelection" "(I)V" position))
  (:method "smoothScrollToPositionFromTop" "(II)V" (position offset) (:public)
    (dex-invoke-virtual this :self "setSelectionFromTop" "(II)V" position offset))
  (:method "smoothScrollToPositionFromTop" "(III)V" (position offset duration) (:public)
    (dex-invoke-virtual this :self "setSelectionFromTop" "(II)V" position offset))
  (:method "invalidateViews" "()V" () (:public)
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "smoothScrollBy" "(II)V" (distance duration) (:public)
    (dex-invoke-virtual this :self "scrollListBy" "(I)V" distance))
  (:method "setSelectionFromTop" "(II)V" (position y) (:public)
    (dex-invoke-virtual this :self "setSelection" "(I)V" position))
  (:method "scrollContentBy" "(I)V" (dy) (:abstract))
  (:method "onInterceptTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getActionMasked" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((2) case-5) (:default case-6))
          case-3
          (java-set-field "downX" "F" (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getX" "()F"))
          (java-set-field "downY" "F"
            (let ((%value-4 (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F")))
              (java-set-field "lastY" "F" %value-4)
              %value-4))
          (java-set-field "dragging" "Z" 0)
          (java-return 0)
          case-5
          (when (and
                  (not (dex-if-nez (java-field "dragging" "Z")))
                  (dex-if-gtz (dex-cmpl-float
                                (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F"
                                  (dex-sub-float
                                    (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F")
                                    (java-field "downY" "F"))) (dex-int-to-float (java-field "touchSlop" "I")))))
            (progn
              (java-set-field "dragging" "Z" 1)
              (java-set-field "lastY" "F" (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F"))
              (dex-invoke-direct this :self "scrollStateChanged" "(I)V"
                (dex-sget "Landroid/widget/AbsListView$OnScrollListener;" "SCROLL_STATE_TOUCH_SCROLL" "I"))))
          (java-return (java-field "dragging" "Z"))
          case-6
          (java-return 0)))))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isEnabled" "()Z")))
      (java-return (b2i (or
                          (dex-if-nez (dex-invoke-virtual this :self "isClickable" "()Z"))
                          (dex-if-nez (dex-invoke-virtual this :self "isLongClickable" "()Z"))))))
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getActionMasked" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((2) case-5) ((1) case-6) ((3) case-7) (:default case-8))
          case-3
          (java-set-field "downX" "F" (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getX" "()F"))
          (java-set-field "downY" "F"
            (let ((%value-4 (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F")))
              (java-set-field "lastY" "F" %value-4)
              %value-4))
          (java-set-field "dragging" "Z" 0)
          (java-return 1)
          case-5
          (when (and
                  (not (dex-if-nez (java-field "dragging" "Z")))
                  (dex-if-gtz (dex-cmpl-float
                                (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F"
                                  (dex-sub-float
                                    (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F")
                                    (java-field "downY" "F"))) (dex-int-to-float (java-field "touchSlop" "I")))))
            (progn
              (java-set-field "dragging" "Z" 1)
              (dex-invoke-direct this :self "scrollStateChanged" "(I)V"
                (dex-sget "Landroid/widget/AbsListView$OnScrollListener;" "SCROLL_STATE_TOUCH_SCROLL" "I"))))
          (when (dex-if-nez (java-field "dragging" "Z"))
            (let ((dy (dex-float-to-int (dex-sub-float (java-field "lastY" "F")
                                          (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F")))))
              (when (dex-if-nez dy)
                (progn
                  (dex-invoke-virtual this :self "scrollListBy" "(I)V" dy)
                  (java-set-field "lastY" "F" (dex-sub-float (java-field "lastY" "F") (dex-int-to-float dy)))))))
          (java-return 1)
          case-6
          (if (dex-if-nez (java-field "dragging" "Z"))
            (dex-invoke-direct this :self "scrollStateChanged" "(I)V"
              (dex-sget "Landroid/widget/AbsListView$OnScrollListener;" "SCROLL_STATE_IDLE" "I"))
            (let ((position (dex-invoke-virtual this :self "pointToPosition" "(II)I"
                              (dex-float-to-int (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getX"
                                                  "()F"))
                              (dex-float-to-int (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY"
                                                  "()F")))))
              (when (and
                      (and
                        (dex-if-ne position (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I"))
                        (dex-if-nez (java-field "mAdapter" "Landroid/widget/ListAdapter;")))
                      (dex-if-nez (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/ListAdapter;")
                                    "Landroid/widget/ListAdapter;" "isEnabled" "(I)Z" position)))
                (dex-invoke-virtual this :self "performItemClick" "(Landroid/view/View;IJ)Z"
                  (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;"
                    (dex-sub-int position (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I")))
                  position (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/ListAdapter;")
                             "Landroid/widget/ListAdapter;" "getItemId" "(I)J" position)))))
          (java-set-field "dragging" "Z" 0)
          (java-return 1)
          case-7
          (when (dex-if-nez (java-field "dragging" "Z"))
            (dex-invoke-direct this :self "scrollStateChanged" "(I)V"
              (dex-sget "Landroid/widget/AbsListView$OnScrollListener;" "SCROLL_STATE_IDLE" "I")))
          (java-set-field "dragging" "Z" 0)
          (java-return 1)
          case-8
          (java-return 1)))))
  (:method "scrollStateChanged" "(I)V" (state) (:private)
    (when (dex-if-nez (java-field "onScrollListener" "Landroid/widget/AbsListView$OnScrollListener;"))
      (dex-invoke-interface (java-field "onScrollListener" "Landroid/widget/AbsListView$OnScrollListener;")
        "Landroid/widget/AbsListView$OnScrollListener;" "onScrollStateChanged"
        "(Landroid/widget/AbsListView;I)V" this state)))
  (:method "pointToPosition" "(II)I" (x y) (:public)
    (let* ((i (dex-sub-int (dex-invoke-virtual this :self "getChildCount" "()I") 1)))
      (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
        (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
          (when (and
                  (and
                    (and
                      (and
                        (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                          (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
                        (dex-if-ge x (dex-invoke-virtual c "Landroid/view/View;" "getLeft" "()I")))
                      (dex-if-lt x (dex-invoke-virtual c "Landroid/view/View;" "getRight" "()I")))
                    (dex-if-ge y (dex-invoke-virtual c "Landroid/view/View;" "getTop" "()I")))
                  (dex-if-lt y (dex-invoke-virtual c "Landroid/view/View;" "getBottom" "()I")))
            (java-return (dex-add-int (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I") i))))))
    (java-return (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I")))
  (:method "pointToRowId" "(II)J" (x y) (:public)
    (let ((p (dex-invoke-virtual this :self "pointToPosition" "(II)I" x y)))
      (java-return (if (and
                         (dex-if-gez p)
                         (dex-if-nez (java-field "mAdapter" "Landroid/widget/ListAdapter;")))
                     (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/ListAdapter;")
                       "Landroid/widget/ListAdapter;" "getItemId" "(I)J" p)
                     (dex-sget-wide "Landroid/widget/AdapterView;" "INVALID_ROW_ID" "J")))))
  (:method "generateDefaultLayoutParams" "()Landroid/view/ViewGroup$LayoutParams;" () (:protected)
    (java-return (java-new "Landroid/widget/AbsListView$LayoutParams;" "(III)V"
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I") 0)))
  (:method "generateLayoutParams"
      "(Landroid/view/ViewGroup$LayoutParams;)Landroid/view/ViewGroup$LayoutParams;" (p) (:protected)
    (java-return (java-new "Landroid/widget/AbsListView$LayoutParams;"
                   "(Landroid/view/ViewGroup$LayoutParams;)V" p)))
  (:method "generateLayoutParams" "(Landroid/util/AttributeSet;)Landroid/widget/AbsListView$LayoutParams;"
      (attrs) (:public)
    (java-return (java-new "Landroid/widget/AbsListView$LayoutParams;"
                   "(Landroid/content/Context;Landroid/util/AttributeSet;)V"
                   (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;") attrs)))
  (:method "checkLayoutParams" "(Landroid/view/ViewGroup$LayoutParams;)Z" (p) (:protected)
    (java-return (b2i (dex-if-nez (dex-instance-of p "Landroid/widget/AbsListView$LayoutParams;")))))
  (:method "beforeTextChanged" "(Ljava/lang/CharSequence;III)V" (s start count after) (:public))
  (:method "onTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before count) (:public)
    :form
    (let ((f 0))
      (block method
        (when (and
                (dex-if-nez (java-field "textFilter" "Z"))
                (java-instance f "Landroid/widget/Filterable;"
                  (java-field "mAdapter" "Landroid/widget/ListAdapter;")))
          (dex-invoke-virtual
            (dex-invoke-interface f "Landroid/widget/Filterable;" "getFilter" "()Landroid/widget/Filter;")
            "Landroid/widget/Filter;" "filter"
            "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterListener;)V" s this)))))
  (:method "afterTextChanged" "(Landroid/text/Editable;)V" (s) (:public))
  (:method "onFilterComplete" "(I)V" (count) (:public))
  (:method "onGlobalLayout" "()V" () (:public))
  (:method "onTouchModeChanged" "(Z)V" (is-in-touch-mode) (:public))
  (:method "getListPaddingTop" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getPaddingTop" "()I")))
  (:method "getListPaddingBottom" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getPaddingBottom" "()I")))
  (:method "getListPaddingLeft" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
  (:method "getListPaddingRight" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getPaddingRight" "()I")))
  (:method "isSelectedChildViewEnabled" "()Z" () (:public)
    (java-return (java-field "selectedChildViewEnabled" "Z")))
  (:method "setSelectedChildViewEnabled" "(Z)V" (selected-child-view-enabled) (:public)
    (java-set-field "selectedChildViewEnabled" "Z" selected-child-view-enabled))
  (:method "layoutChildren" "()V" () (:protected) (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/AbsListView$1;"
  (:super "Landroid/database/DataSetObserver;" :source "android/widget/AbsListView.java")
  (:field "this$0" "Landroid/widget/AbsListView;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/AbsListView;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/AbsListView;" %outer)
    (dex-invoke-direct this "Landroid/database/DataSetObserver;" "<init>" "()V"))
  (:method "onChanged" "()V" () (:public)
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/AbsListView;") "Landroid/widget/AbsListView;"
      "updateEmptyStatus" "()V")
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/AbsListView;") "Landroid/widget/AbsListView;"
      "requestLayout" "()V")
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/AbsListView;") "Landroid/widget/AbsListView;"
      "invalidate" "()V"))
  (:method "onInvalidated" "()V" () (:public)
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/AbsListView;") "Landroid/widget/AbsListView;"
      "updateEmptyStatus" "()V")
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/AbsListView;") "Landroid/widget/AbsListView;"
      "requestLayout" "()V")
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/AbsListView;") "Landroid/widget/AbsListView;"
      "invalidate" "()V")))
(java-class "Landroid/widget/AbsListView$OnScrollListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AbsListView.java" :outer "Landroid/widget/AbsListView;")
  (:field "SCROLL_STATE_IDLE" "I" (:public :static :final) 0)
  (:field "SCROLL_STATE_TOUCH_SCROLL" "I" (:public :static :final) 1)
  (:field "SCROLL_STATE_FLING" "I" (:public :static :final) 2)
  (:method "onScrollStateChanged" "(Landroid/widget/AbsListView;I)V" (view scroll-state) (:public :abstract))
  (:method "onScroll" "(Landroid/widget/AbsListView;III)V"
      (view first-visible-item visible-item-count total-item-count) (:public :abstract)))
(java-class "Landroid/widget/AbsListView$SelectionBoundsAdjuster;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AbsListView.java" :outer "Landroid/widget/AbsListView;")
  (:method "adjustListItemSelectionBounds" "(Landroid/graphics/Rect;)V" (bounds) (:public :abstract)))
(java-class "Landroid/widget/AbsListView$RecyclerListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AbsListView.java" :outer "Landroid/widget/AbsListView;")
  (:method "onMovedToScrapHeap" "(Landroid/view/View;)V" (view) (:public :abstract)))
(java-class "Landroid/widget/AbsListView$LayoutParams;"
  (:super "Landroid/view/ViewGroup$LayoutParams;" :access (:public :static)
    :source "android/widget/AbsListView.java" :outer "Landroid/widget/AbsListView;")
  (:field "viewType" "I")
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (c attrs) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$LayoutParams;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" c attrs))
  (:method "<init>" "(II)V" (w h) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$LayoutParams;" "<init>" "(II)V" w h))
  (:method "<init>" "(III)V" (w h view-type) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$LayoutParams;" "<init>" "(II)V" w h)
    (java-set-field "viewType" "I" view-type))
  (:method "<init>" "(Landroid/view/ViewGroup$LayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$LayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$LayoutParams;)V" source)))
(java-class "Landroid/widget/AbsSeekBar;"
  (:super "Landroid/widget/ProgressBar;" :access (:public :abstract) :source "android/widget/AbsSeekBar.java")
  (:field "thumb" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "thumbOffset" "I" (:private))
  (:field "keyProgressIncrement" "I" (:private))
  (:field "splitTrack" "Z" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ProgressBar;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "keyProgressIncrement" "I" 1)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setClickable" "(Z)V" 1))
  (:method "setThumb" "(Landroid/graphics/drawable/Drawable;)V" (thumb) (:public)
    (when (and
            (dex-if-nez (java-field "thumb" "Landroid/graphics/drawable/Drawable;"))
            (dex-if-ne (java-field "thumb" "Landroid/graphics/drawable/Drawable;") thumb))
      (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setCallback"
        "(Landroid/graphics/drawable/Drawable$Callback;)V" 0))
    (java-set-field "thumb" "Landroid/graphics/drawable/Drawable;" thumb)
    (when (dex-if-nez thumb)
      (progn
        (dex-invoke-virtual thumb "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
        (java-set-field "thumbOffset" "I"
          (dex-div-int
            (dex-invoke-virtual thumb "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I") 2))
        (when (dex-if-nez (dex-invoke-virtual thumb "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z"))
          (dex-invoke-virtual thumb "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
            (dex-invoke-virtual this :self "getDrawableState" "()[I")))))
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getThumb" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "thumb" "Landroid/graphics/drawable/Drawable;")))
  (:method "getThumbOffset" "()I" () (:public) (java-return (java-field "thumbOffset" "I")))
  (:method "setThumbOffset" "(I)V" (thumb-offset) (:public)
    (java-set-field "thumbOffset" "I" thumb-offset)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setSplitTrack" "(Z)V" (split-track) (:public) (java-set-field "splitTrack" "Z" split-track))
  (:method "getSplitTrack" "()Z" () (:public) (java-return (java-field "splitTrack" "Z")))
  (:method "setKeyProgressIncrement" "(I)V" (increment) (:public)
    (java-set-field "keyProgressIncrement" "I" (if (dex-if-ltz increment) (dex-neg-int increment) increment)))
  (:method "getKeyProgressIncrement" "()I" () (:public) (java-return (java-field "keyProgressIncrement" "I")))
  (:method "setMax" "(I)V" (max) (:public :synchronized)
    (dex-invoke-super this "Landroid/widget/ProgressBar;" "setMax" "(I)V" max)
    (let ((range (dex-sub-int (dex-invoke-virtual this :self "getMax" "()I")
                   (dex-invoke-virtual this :self "getMin" "()I"))))
      (when (or
              (dex-if-eqz (java-field "keyProgressIncrement" "I"))
              (dex-if-gt (dex-div-int range (java-field "keyProgressIncrement" "I")) 20))
        (dex-invoke-virtual this :self "setKeyProgressIncrement" "(I)V"
          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
            (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
              (dex-div-float (dex-int-to-float range) (dex-const-float #x41A00000))))))))
  (:method "verifyDrawable" "(Landroid/graphics/drawable/Drawable;)Z" (who) (:protected)
    (java-return (b2i (or
                        (dex-if-eq who (java-field "thumb" "Landroid/graphics/drawable/Drawable;"))
                        (dex-if-nez (dex-invoke-super this "Landroid/widget/ProgressBar;" "verifyDrawable"
                                      "(Landroid/graphics/drawable/Drawable;)Z" who))))))
  (:method "drawableStateChanged" "()V" () (:protected)
    (dex-invoke-super this "Landroid/widget/ProgressBar;" "drawableStateChanged" "()V")
    (when (and
            (and
              (dex-if-nez (java-field "thumb" "Landroid/graphics/drawable/Drawable;"))
              (dex-if-nez (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
                            "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
            (dex-if-nez (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
                          "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
                          (dex-invoke-virtual this :self "getDrawableState" "()[I"))))
      (dex-invoke-virtual this :self "invalidateDrawable" "(Landroid/graphics/drawable/Drawable;)V"
        (java-field "thumb" "Landroid/graphics/drawable/Drawable;"))))
  (:method "jumpDrawablesToCurrentState" "()V" () (:public)
    (dex-invoke-super this "Landroid/widget/ProgressBar;" "jumpDrawablesToCurrentState" "()V")
    (when (dex-if-nez (java-field "thumb" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "jumpToCurrentState" "()V")))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected :synchronized)
    (dex-invoke-super this "Landroid/widget/ProgressBar;" "onDraw" "(Landroid/graphics/Canvas;)V" canvas)
    (when (dex-if-eqz (java-field "thumb" "Landroid/graphics/drawable/Drawable;")) (java-return))
    (let ((available (dex-add-int
                       (dex-sub-int
                         (dex-sub-int
                           (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
                             (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                           (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                         (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
                           "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I"))
                       (dex-mul-int 2 (java-field "thumbOffset" "I")))))
      (let ((x (dex-add-int
                 (dex-sub-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                   (java-field "thumbOffset" "I"))
                 (dex-long-to-int (dex-div-long
                                    (dex-mul-long
                                      (dex-int-to-long (dex-invoke-virtual this :self "level" "(I)I"
                                                         (dex-invoke-virtual this :self "getProgress" "()I")))
                                      (dex-int-to-long (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                                         available))) (dex-int-to-long 10000))))))
        (let ((h (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
                   "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I")))
          (let ((y (dex-div-int (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I") h) 2)))
            (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
              "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V" x y
              (dex-add-int x (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
                               "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I"))
              (dex-add-int y h))
            (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
              "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V" canvas))))))
  (:method "onStartTrackingTouch" "()V" () ())
  (:method "onStopTrackingTouch" "()V" () ())
  (:method "trackTouch" "(Landroid/view/MotionEvent;)V" (event) (:private)
    (let ((width (dex-sub-int
                   (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
                     (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                   (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
      (let ((scale (if (dex-if-gtz width)
                     (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
                       (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" (dex-int-to-float 1)
                         (dex-div-float
                           (dex-sub-float (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getX" "()F")
                             (dex-int-to-float (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
                           (dex-int-to-float width))))
                     (dex-int-to-float 0))))
        (dex-invoke-virtual this :self "setProgressInternal" "(IZ)Z"
          (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
            (dex-add-float (dex-int-to-float (dex-invoke-virtual this :self "getMin" "()I"))
              (dex-mul-float scale (dex-int-to-float (dex-sub-int
                                                       (dex-invoke-virtual this :self "getMax" "()I")
                                                       (dex-invoke-virtual this :self "getMin" "()I")))))) 1))))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isEnabled" "()Z"))) (java-return 0))
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getActionMasked" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((2) case-4) ((1) case-5) ((3) case-6) (:default case-7))
          case-3
          (dex-invoke-virtual this :self "setPressed" "(Z)V" 1)
          (dex-invoke-virtual this :self "onStartTrackingTouch" "()V")
          (dex-invoke-direct this :self "trackTouch" "(Landroid/view/MotionEvent;)V" event)
          (when (dex-if-nez (dex-invoke-virtual this :self "getParent" "()Landroid/view/ViewParent;"))
            (dex-invoke-interface (dex-invoke-virtual this :self "getParent" "()Landroid/view/ViewParent;")
              "Landroid/view/ViewParent;" "requestDisallowInterceptTouchEvent" "(Z)V" 1))
          (return-from break-1)
          case-4
          (dex-invoke-direct this :self "trackTouch" "(Landroid/view/MotionEvent;)V" event)
          (return-from break-1)
          case-5
          (dex-invoke-direct this :self "trackTouch" "(Landroid/view/MotionEvent;)V" event)
          (dex-invoke-virtual this :self "onStopTrackingTouch" "()V")
          (dex-invoke-virtual this :self "setPressed" "(Z)V" 0)
          (dex-invoke-virtual this :self "performClick" "()Z")
          (return-from break-1)
          case-6
          (dex-invoke-virtual this :self "onStopTrackingTouch" "()V")
          (dex-invoke-virtual this :self "setPressed" "(Z)V" 0)
          (return-from break-1)
          case-7
          (return-from break-1))))
    (java-return 1))
  (:method "onKeyDown" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public)
    (when (dex-if-nez (dex-invoke-virtual this :self "isEnabled" "()Z"))
      (progn
        (when (or
                (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DPAD_LEFT" "I"))
                (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_MINUS" "I")))
          (progn
            (dex-invoke-virtual this :self "setProgressInternal" "(IZ)Z"
              (dex-sub-int (dex-invoke-virtual this :self "getProgress" "()I")
                (java-field "keyProgressIncrement" "I")) 1)
            (java-return 1)))
        (when (or
                (or
                  (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DPAD_RIGHT" "I"))
                  (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_PLUS" "I")))
                (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_EQUALS" "I")))
          (progn
            (dex-invoke-virtual this :self "setProgressInternal" "(IZ)Z"
              (dex-add-int (dex-invoke-virtual this :self "getProgress" "()I")
                (java-field "keyProgressIncrement" "I")) 1)
            (java-return 1)))))
    (java-return (dex-invoke-super this "Landroid/widget/ProgressBar;" "onKeyDown"
                   "(ILandroid/view/KeyEvent;)Z" key-code event)))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/AbsSpinner;"
  (:super "Landroid/widget/AdapterView;" :access (:public :abstract) :source "android/widget/AbsSpinner.java")
  (:field "mAdapter" "Landroid/widget/SpinnerAdapter;")
  (:field "observer" "Landroid/database/DataSetObserver;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AdapterView;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "observer" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/AbsSpinner$1;" "(Landroid/widget/AbsSpinner;)V" this)))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AdapterView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "observer" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/AbsSpinner$1;" "(Landroid/widget/AbsSpinner;)V" this)))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AdapterView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "observer" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/AbsSpinner$1;" "(Landroid/widget/AbsSpinner;)V" this)))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AdapterView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "observer" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/AbsSpinner$1;" "(Landroid/widget/AbsSpinner;)V" this)))
  (:method "setAdapter" "(Landroid/widget/SpinnerAdapter;)V" (adapter) (:public)
    (when (dex-if-nez (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;"))
      (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;")
        "Landroid/widget/SpinnerAdapter;" "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V"
        (java-field "observer" "Landroid/database/DataSetObserver;")))
    (java-set-field "mAdapter" "Landroid/widget/SpinnerAdapter;" adapter)
    (when (dex-if-nez adapter)
      (dex-invoke-interface adapter "Landroid/widget/SpinnerAdapter;" "registerDataSetObserver"
        "(Landroid/database/DataSetObserver;)V" (java-field "observer" "Landroid/database/DataSetObserver;")))
    (dex-iput this "Landroid/widget/AdapterView;" "selectedPosition" "I"
      (if (and
            (dex-if-nez adapter)
            (dex-if-gtz (dex-invoke-interface adapter "Landroid/widget/SpinnerAdapter;" "getCount" "()I")))
        0
        (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I")))
    (dex-invoke-virtual this :self "removeAllViewsInLayout" "()V")
    (dex-invoke-virtual this :self "updateEmptyStatus" "()V")
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "fireSelected" "()V"))
  (:method "dataChanged" "()V" () (:private)
    (let ((count (dex-invoke-virtual this :self "getCount" "()I")))
      (let ((old (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I")))
        (if (dex-if-eqz count)
          (dex-iput this "Landroid/widget/AdapterView;" "selectedPosition" "I"
            (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I"))
          (when (or
                  (dex-if-ltz (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I"))
                  (dex-if-ge (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I") count))
            (dex-iput this "Landroid/widget/AdapterView;" "selectedPosition" "I"
              (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (dex-sub-int count 1)
                  (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I"))))))
        (dex-invoke-virtual this :self "updateEmptyStatus" "()V")
        (dex-invoke-virtual this :self "requestLayout" "()V")
        (dex-invoke-virtual this :self "invalidate" "()V")
        (when (dex-if-ne old (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I"))
          (dex-invoke-virtual this :self "fireSelected" "()V")))))
  (:method "getAdapter" "()Landroid/widget/SpinnerAdapter;" () (:public)
    (java-return (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;")))
  (:method "getCount" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;"))
                   (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;")
                     "Landroid/widget/SpinnerAdapter;" "getCount" "()I")
                   0)))
  (:method "setSelection" "(I)V" (position) (:public)
    (dex-invoke-virtual this :self "setSelection" "(IZ)V" position 0))
  (:method "setSelection" "(IZ)V" (position animate) (:public)
    (when (or
            (or (dex-if-ltz position) (dex-if-ge position (dex-invoke-virtual this :self "getCount" "()I")))
            (dex-if-eq position (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I")))
      (java-return))
    (dex-iput this "Landroid/widget/AdapterView;" "selectedPosition" "I" position)
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V")
    (dex-invoke-virtual this :self "fireSelected" "()V"))
  (:method "getSelectedView" "()Landroid/view/View;" () (:public)
    (java-return (if (dex-if-gtz (dex-invoke-virtual this :self "getChildCount" "()I"))
                   (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                   0)))
  (:method "pointToPosition" "(II)I" (x y) (:public)
    (let ((c (dex-invoke-virtual this :self "getSelectedView" "()Landroid/view/View;")))
      (java-return (if (and
                         (and
                           (and
                             (and
                               (dex-if-nez c)
                               (dex-if-ge x (dex-invoke-virtual c "Landroid/view/View;" "getLeft" "()I")))
                             (dex-if-lt x (dex-invoke-virtual c "Landroid/view/View;" "getRight" "()I")))
                           (dex-if-ge y (dex-invoke-virtual c "Landroid/view/View;" "getTop" "()I")))
                         (dex-if-lt y (dex-invoke-virtual c "Landroid/view/View;" "getBottom" "()I")))
                     (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I")
                     (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I")))))
  (:method "selectedItemView" "()Landroid/view/View;" () ()
    (let ((old (if (dex-if-gtz (dex-invoke-virtual this :self "getChildCount" "()I"))
                 (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                 0)))
      (dex-invoke-virtual this :self "removeAllViewsInLayout" "()V")
      (when (or
              (or
                (dex-if-eqz (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;"))
                (dex-if-ltz (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I")))
              (dex-if-ge (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I")
                (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;")
                  "Landroid/widget/SpinnerAdapter;" "getCount" "()I")))
        (java-return 0))
      (let ((v (dex-invoke-interface (java-field "mAdapter" "Landroid/widget/SpinnerAdapter;")
                 "Landroid/widget/SpinnerAdapter;" "getView"
                 "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
                 (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I") old this)))
        (let ((lp (dex-invoke-virtual v "Landroid/view/View;" "getLayoutParams"
                    "()Landroid/view/ViewGroup$LayoutParams;")))
          (dex-invoke-virtual this :self "addViewInLayout"
            "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;Z)Z" v 0
            (if (dex-if-nez lp)
              lp
              (dex-invoke-virtual this :self "generateDefaultLayoutParams"
                "()Landroid/view/ViewGroup$LayoutParams;")) 1)
          (java-return v)))))
  (:method "generateDefaultLayoutParams" "()Landroid/view/ViewGroup$LayoutParams;" () (:protected)
    (java-return (java-new "Landroid/view/ViewGroup$LayoutParams;" "(II)V"
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I"))))
  (:method "onSaveInstanceState" "()Landroid/os/Parcelable;" () (:public)
    (java-return (java-new "Landroid/widget/AbsSpinner$SavedState;" "(Landroid/os/Parcelable;I)V"
                   (dex-invoke-super this "Landroid/widget/AdapterView;" "onSaveInstanceState"
                     "()Landroid/os/Parcelable;")
                   (dex-iget this "Landroid/widget/AdapterView;" "selectedPosition" "I"))))
  (:method "onRestoreInstanceState" "(Landroid/os/Parcelable;)V" (state) (:public)
    :form
    (let ((s 0))
      (block method
        (when (not (java-instance s "Landroid/widget/AbsSpinner$SavedState;" state))
          (progn
            (dex-invoke-super this "Landroid/widget/AdapterView;" "onRestoreInstanceState"
              "(Landroid/os/Parcelable;)V" state)
            (java-return)))
        (dex-invoke-super this "Landroid/widget/AdapterView;" "onRestoreInstanceState"
          "(Landroid/os/Parcelable;)V"
          (dex-invoke-virtual s "Landroid/widget/AbsSpinner$SavedState;" "getSuperState"
            "()Landroid/os/Parcelable;"))
        (when (dex-if-gez (dex-iget s "Landroid/widget/AbsSpinner$SavedState;" "position" "I"))
          (dex-invoke-virtual this :self "setSelection" "(I)V"
            (dex-iget s "Landroid/widget/AbsSpinner$SavedState;" "position" "I"))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/AbsSpinner$1;"
  (:super "Landroid/database/DataSetObserver;" :source "android/widget/AbsSpinner.java")
  (:field "this$0" "Landroid/widget/AbsSpinner;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/AbsSpinner;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/AbsSpinner;" %outer)
    (dex-invoke-direct this "Landroid/database/DataSetObserver;" "<init>" "()V"))
  (:method "onChanged" "()V" () (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/widget/AbsSpinner;") "Landroid/widget/AbsSpinner;"
      "dataChanged" "()V"))
  (:method "onInvalidated" "()V" () (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/widget/AbsSpinner;") "Landroid/widget/AbsSpinner;"
      "dataChanged" "()V")))
(java-class "Landroid/widget/AbsSpinner$SavedState;"
  (:super "Landroid/view/View$BaseSavedState;" :access (:static) :source "android/widget/AbsSpinner.java"
    :outer "Landroid/widget/AbsSpinner;")
  (:field "position" "I" (:final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Parcelable;I)V" (super-state position) (:constructor)
    (dex-invoke-direct this "Landroid/view/View$BaseSavedState;" "<init>" "(Landroid/os/Parcelable;)V"
      super-state)
    (java-set-field "position" "I" position))
  (:method "<init>" "(Landroid/os/Parcel;)V" (in) (:constructor)
    (dex-invoke-direct this "Landroid/view/View$BaseSavedState;" "<init>" "(Landroid/os/Parcel;)V" in)
    (java-set-field "position" "I" (dex-invoke-virtual in "Landroid/os/Parcel;" "readInt" "()I")))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-super this "Landroid/view/View$BaseSavedState;" "writeToParcel" "(Landroid/os/Parcel;I)V" out
      flags)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "position" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/widget/AbsSpinner$SavedState$1;" "()V"))))
(java-class "Landroid/widget/AbsSpinner$SavedState$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/widget/AbsSpinner.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/widget/AbsSpinner$SavedState;" (in) (:public)
    (java-return (java-new "Landroid/widget/AbsSpinner$SavedState;" "(Landroid/os/Parcel;)V" in)))
  (:method "newArray" "(I)[Landroid/widget/AbsSpinner$SavedState;" (size) (:public)
    (java-return (dex-new-array "[Landroid/widget/AbsSpinner$SavedState;" size))))
(java-class "Landroid/widget/Adapter;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/widget/Adapter.java")
  (:field "IGNORE_ITEM_VIEW_TYPE" "I" (:public :static :final) -1)
  (:field "NO_SELECTION" "I" (:public :static :final) -2147483648)
  (:method "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public :abstract))
  (:method "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public :abstract))
  (:method "getCount" "()I" () (:public :abstract))
  (:method "getItem" "(I)Ljava/lang/Object;" (position) (:public :abstract))
  (:method "getItemId" "(I)J" (position) (:public :abstract))
  (:method "hasStableIds" "()Z" () (:public :abstract))
  (:method "getView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public :abstract))
  (:method "getItemViewType" "(I)I" (position) (:public :abstract))
  (:method "getViewTypeCount" "()I" () (:public :abstract))
  (:method "isEmpty" "()Z" () (:public :abstract))
  (:method "getAutofillOptions" "()[Ljava/lang/CharSequence;" () (:public) (java-return 0)))
(java-class "Landroid/widget/AdapterView;"
  (:super "Landroid/view/ViewGroup;" :access (:public :abstract) :source "android/widget/AdapterView.java")
  (:field "ITEM_VIEW_TYPE_IGNORE" "I" (:public :static :final) -1)
  (:field "ITEM_VIEW_TYPE_HEADER_OR_FOOTER" "I" (:public :static :final) -2)
  (:field "INVALID_POSITION" "I" (:public :static :final) -1)
  (:field "INVALID_ROW_ID" "J" (:public :static :final) -9223372036854775808)
  (:field "firstPosition" "I")
  (:field "selectedPosition" "I")
  (:field "emptyView" "Landroid/view/View;" (:private))
  (:field "onItemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;" (:private))
  (:field "onItemLongClickListener" "Landroid/widget/AdapterView$OnItemLongClickListener;" (:private))
  (:field "onItemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "selectedPosition" "I" (dex-sget :self "INVALID_POSITION" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "selectedPosition" "I" (dex-sget :self "INVALID_POSITION" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "selectedPosition" "I" (dex-sget :self "INVALID_POSITION" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "selectedPosition" "I" (dex-sget :self "INVALID_POSITION" "I")))
  (:method "getAdapter" "()Landroid/widget/Adapter;" () (:public :abstract))
  (:method "setAdapter" "(Landroid/widget/Adapter;)V" (adapter) (:public :abstract))
  (:method "getSelectedView" "()Landroid/view/View;" () (:public :abstract))
  (:method "setSelection" "(I)V" (position) (:public :abstract))
  (:method "setOnItemClickListener" "(Landroid/widget/AdapterView$OnItemClickListener;)V" (listener) (:public)
    (java-set-field "onItemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;" listener))
  (:method "getOnItemClickListener" "()Landroid/widget/AdapterView$OnItemClickListener;" () (:public :final)
    (java-return (java-field "onItemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")))
  (:method "performItemClick" "(Landroid/view/View;IJ)Z" (view position id) (:public)
    (when (dex-if-eqz (java-field "onItemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;"))
      (java-return 0))
    (dex-invoke-virtual this :self "playSoundEffect" "(I)V"
      (dex-sget "Landroid/view/SoundEffectConstants;" "CLICK" "I"))
    (dex-invoke-interface
      (java-field "onItemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")
      "Landroid/widget/AdapterView$OnItemClickListener;" "onItemClick"
      "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" this view position id)
    (java-return 1))
  (:method "setOnItemLongClickListener" "(Landroid/widget/AdapterView$OnItemLongClickListener;)V" (listener)
      (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isLongClickable" "()Z")))
      (dex-invoke-virtual this :self "setLongClickable" "(Z)V" 1))
    (java-set-field "onItemLongClickListener" "Landroid/widget/AdapterView$OnItemLongClickListener;" listener))
  (:method "getOnItemLongClickListener" "()Landroid/widget/AdapterView$OnItemLongClickListener;" ()
      (:public :final)
    (java-return (java-field "onItemLongClickListener" "Landroid/widget/AdapterView$OnItemLongClickListener;")))
  (:method "setOnItemSelectedListener" "(Landroid/widget/AdapterView$OnItemSelectedListener;)V" (listener)
      (:public)
    (java-set-field "onItemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;" listener))
  (:method "getOnItemSelectedListener" "()Landroid/widget/AdapterView$OnItemSelectedListener;" ()
      (:public :final)
    (java-return (java-field "onItemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;")))
  (:method "fireSelected" "()V" () ()
    (when (dex-if-eqz (java-field "onItemSelectedListener"
                        "Landroid/widget/AdapterView$OnItemSelectedListener;"))
      (java-return))
    (if (and
          (dex-if-gez (java-field "selectedPosition" "I"))
          (dex-if-lt (java-field "selectedPosition" "I") (dex-invoke-virtual this :self "getCount" "()I")))
      (let ((v (dex-invoke-virtual this :self "getSelectedView" "()Landroid/view/View;")))
        (dex-invoke-interface
          (java-field "onItemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;")
          "Landroid/widget/AdapterView$OnItemSelectedListener;" "onItemSelected"
          "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" this v (java-field "selectedPosition" "I")
          (dex-invoke-interface (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")
            "Landroid/widget/Adapter;" "getItemId" "(I)J" (java-field "selectedPosition" "I"))))
      (dex-invoke-interface
        (java-field "onItemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;")
        "Landroid/widget/AdapterView$OnItemSelectedListener;" "onNothingSelected"
        "(Landroid/widget/AdapterView;)V" this)))
  (:method "addView" "(Landroid/view/View;)V" (child) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "addView(View) is not supported in AdapterView"))))
  (:method "addView" "(Landroid/view/View;I)V" (child index) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "addView(View, int) is not supported in AdapterView"))))
  (:method "addView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (child params) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "addView(View, LayoutParams) is not supported in AdapterView"))))
  (:method "addView" "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;)V" (child index params)
      (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "addView(View, int, LayoutParams) is not supported in AdapterView"))))
  (:method "removeView" "(Landroid/view/View;)V" (child) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "removeView(View) is not supported in AdapterView"))))
  (:method "removeViewAt" "(I)V" (index) (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "removeViewAt(int) is not supported in AdapterView"))))
  (:method "removeAllViews" "()V" () (:public)
    (dex-throw (java-new "Ljava/lang/UnsupportedOperationException;" "(Ljava/lang/String;)V"
                 (dex-const-string "removeAllViews() is not supported in AdapterView"))))
  (:method "setOnClickListener" "(Landroid/view/View$OnClickListener;)V" (l) (:public)
    (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                 (dex-const-string
                   "Don't call setOnClickListener for an AdapterView. You probably want setOnItemClickListener instead"))))
  (:method "getSelectedItemPosition" "()I" () (:public) (java-return (java-field "selectedPosition" "I")))
  (:method "getSelectedItemId" "()J" () (:public)
    (let ((a (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")))
      (java-return (if (and
                         (and (dex-if-nez a) (dex-if-gez (java-field "selectedPosition" "I")))
                         (dex-if-lt (java-field "selectedPosition" "I")
                           (dex-invoke-interface a "Landroid/widget/Adapter;" "getCount" "()I")))
                     (dex-invoke-interface a "Landroid/widget/Adapter;" "getItemId" "(I)J"
                       (java-field "selectedPosition" "I"))
                     (dex-sget-wide :self "INVALID_ROW_ID" "J")))))
  (:method "getSelectedItem" "()Ljava/lang/Object;" () (:public)
    (let ((a (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")))
      (java-return (if (and
                         (and (dex-if-nez a) (dex-if-gez (java-field "selectedPosition" "I")))
                         (dex-if-lt (java-field "selectedPosition" "I")
                           (dex-invoke-interface a "Landroid/widget/Adapter;" "getCount" "()I")))
                     (dex-invoke-interface a "Landroid/widget/Adapter;" "getItem" "(I)Ljava/lang/Object;"
                       (java-field "selectedPosition" "I"))
                     0))))
  (:method "getCount" "()I" () (:public)
    (let ((a (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")))
      (java-return (if (dex-if-nez a) (dex-invoke-interface a "Landroid/widget/Adapter;" "getCount" "()I") 0))))
  (:method "getPositionForView" "(Landroid/view/View;)I" (view) (:public)
    :form
    (let ((pv 0))
      (block method
        (let ((v view))
          (let* ((p (dex-invoke-virtual v "Landroid/view/View;" "getParent" "()Landroid/view/ViewParent;")))
            (java-loop ((dex-if-ne p this)
                        (setq p (dex-invoke-virtual v "Landroid/view/View;" "getParent"
                                  "()Landroid/view/ViewParent;")))
              (when (not (java-instance pv "Landroid/view/View;" p))
                (java-return (dex-sget :self "INVALID_POSITION" "I")))
              (setq v pv)))
          (let ((i (dex-invoke-virtual this :self "indexOfChild" "(Landroid/view/View;)I" v)))
            (java-return (if (dex-if-gez i)
                           (dex-add-int (java-field "firstPosition" "I") i)
                           (dex-sget :self "INVALID_POSITION" "I"))))))))
  (:method "getFirstVisiblePosition" "()I" () (:public) (java-return (java-field "firstPosition" "I")))
  (:method "getLastVisiblePosition" "()I" () (:public)
    (java-return (dex-sub-int
                   (dex-add-int (java-field "firstPosition" "I")
                     (dex-invoke-virtual this :self "getChildCount" "()I")) 1)))
  (:method "getItemAtPosition" "(I)Ljava/lang/Object;" (position) (:public)
    (let ((a (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")))
      (java-return (if (or (dex-if-eqz a) (dex-if-ltz position))
                     0
                     (dex-invoke-interface a "Landroid/widget/Adapter;" "getItem" "(I)Ljava/lang/Object;"
                       position)))))
  (:method "getItemIdAtPosition" "(I)J" (position) (:public)
    (let ((a (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")))
      (java-return (if (or (dex-if-eqz a) (dex-if-ltz position))
                     (dex-sget-wide :self "INVALID_ROW_ID" "J")
                     (dex-invoke-interface a "Landroid/widget/Adapter;" "getItemId" "(I)J" position)))))
  (:method "setEmptyView" "(Landroid/view/View;)V" (empty-view) (:public)
    (java-set-field "emptyView" "Landroid/view/View;" empty-view)
    (dex-invoke-virtual this :self "updateEmptyStatus" "()V"))
  (:method "getEmptyView" "()Landroid/view/View;" () (:public)
    (java-return (java-field "emptyView" "Landroid/view/View;")))
  (:method "updateEmptyStatus" "()V" () ()
    (let ((a (dex-invoke-virtual this :self "getAdapter" "()Landroid/widget/Adapter;")))
      (let ((empty (b2i (or
                          (dex-if-eqz a)
                          (dex-if-nez (dex-invoke-interface a "Landroid/widget/Adapter;" "isEmpty" "()Z"))))))
        (when (dex-if-eqz (java-field "emptyView" "Landroid/view/View;"))
          (progn
            (dex-invoke-virtual this :self "setVisibility" "(I)V"
              (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
            (java-return)))
        (dex-invoke-virtual (java-field "emptyView" "Landroid/view/View;") "Landroid/view/View;"
          "setVisibility" "(I)V" (if (dex-if-nez empty)
                                   (dex-sget "Landroid/view/View;" "VISIBLE" "I")
                                   (dex-sget "Landroid/view/View;" "GONE" "I")))
        (dex-invoke-virtual this :self "setVisibility" "(I)V"
          (if (dex-if-nez empty)
            (dex-sget "Landroid/view/View;" "GONE" "I")
            (dex-sget "Landroid/view/View;" "VISIBLE" "I"))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/AdapterView$OnItemClickListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AdapterView.java" :outer "Landroid/widget/AdapterView;")
  (:method "onItemClick" "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" (parent view position id)
      (:public :abstract)))
(java-class "Landroid/widget/AdapterView$OnItemLongClickListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AdapterView.java" :outer "Landroid/widget/AdapterView;")
  (:method "onItemLongClick" "(Landroid/widget/AdapterView;Landroid/view/View;IJ)Z" (parent view position id)
      (:public :abstract)))
(java-class "Landroid/widget/AdapterView$OnItemSelectedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AdapterView.java" :outer "Landroid/widget/AdapterView;")
  (:method "onItemSelected" "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" (parent view position id)
      (:public :abstract))
  (:method "onNothingSelected" "(Landroid/widget/AdapterView;)V" (parent) (:public :abstract)))
(java-class "Landroid/widget/ArrayAdapter;"
  (:super "Landroid/widget/BaseAdapter;"
    :interfaces ("Landroid/widget/Filterable;" "Landroid/widget/ThemedSpinnerAdapter;") :access (:public)
    :source "android/widget/ArrayAdapter.java")
  (:field "lock" "Ljava/lang/Object;" (:private :final))
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "resource" "I" (:private :final))
  (:field "dropDownResource" "I" (:private))
  (:field "fieldId" "I" (:private :final))
  (:field "objects" "Ljava/util/List;" (:private))
  (:field "originalValues" "Ljava/util/ArrayList;" (:private))
  (:field "notifyOnChange" "Z" (:private))
  (:field "dropDownTheme" "Landroid/content/res/Resources$Theme;" (:private))
  (:field "filter" "Landroid/widget/ArrayAdapter$ArrayFilter;" (:private))
  (:method "<init>" "(Landroid/content/Context;I)V" (context resource) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;IILjava/util/List;)V" context resource 0
      (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/content/Context;II)V" (context resource text-view-resource-id)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;IILjava/util/List;)V" context resource
      text-view-resource-id (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "<init>" "(Landroid/content/Context;I[Ljava/lang/Object;)V" (context resource objects)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;IILjava/util/List;)V" context resource 0
      (dex-invoke-static "Ljava/util/Arrays;" "asList" "([Ljava/lang/Object;)Ljava/util/List;" objects)))
  (:method "<init>" "(Landroid/content/Context;II[Ljava/lang/Object;)V"
      (context resource text-view-resource-id objects) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;IILjava/util/List;)V" context resource
      text-view-resource-id (dex-invoke-static "Ljava/util/Arrays;" "asList"
                              "([Ljava/lang/Object;)Ljava/util/List;" objects)))
  (:method "<init>" "(Landroid/content/Context;ILjava/util/List;)V" (context resource objects)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;IILjava/util/List;)V" context resource 0
      objects))
  (:method "<init>" "(Landroid/content/Context;IILjava/util/List;)V"
      (context resource text-view-resource-id objects) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/BaseAdapter;" "<init>" "()V")
    (java-set-field "lock" "Ljava/lang/Object;" (java-new "Ljava/lang/Object;" "()V"))
    (java-set-field "notifyOnChange" "Z" 1)
    (java-set-field "context" "Landroid/content/Context;" context)
    (java-set-field "resource" "I"
      (let ((%value-1 resource)) (java-set-field "dropDownResource" "I" %value-1) %value-1))
    (java-set-field "fieldId" "I" text-view-resource-id)
    (java-set-field "objects" "Ljava/util/List;" objects))
  (:method "target" "()Ljava/util/List;" () (:private)
    (java-return (if (dex-if-nez (java-field "originalValues" "Ljava/util/ArrayList;"))
                   (java-field "originalValues" "Ljava/util/ArrayList;")
                   (java-field "objects" "Ljava/util/List;"))))
  (:method "add" "(Ljava/lang/Object;)V" (object) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-interface (dex-invoke-direct this :self "target" "()Ljava/util/List;") "Ljava/util/List;"
          "add" "(Ljava/lang/Object;)Z" object)
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "addAll" "(Ljava/util/Collection;)V" (collection) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-interface (dex-invoke-direct this :self "target" "()Ljava/util/List;") "Ljava/util/List;"
          "addAll" "(Ljava/util/Collection;)Z" collection)
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "addAll" "([Ljava/lang/Object;)V" (items) (:public :varargs)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-static "Ljava/util/Collections;" "addAll" "(Ljava/util/Collection;[Ljava/lang/Object;)Z"
          (dex-invoke-direct this :self "target" "()Ljava/util/List;") items)
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "insert" "(Ljava/lang/Object;I)V" (object index) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-interface (dex-invoke-direct this :self "target" "()Ljava/util/List;") "Ljava/util/List;"
          "add" "(ILjava/lang/Object;)V" index object)
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "remove" "(Ljava/lang/Object;)V" (object) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-interface (dex-invoke-direct this :self "target" "()Ljava/util/List;") "Ljava/util/List;"
          "remove" "(Ljava/lang/Object;)Z" object)
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "clear" "()V" () (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-interface (dex-invoke-direct this :self "target" "()Ljava/util/List;") "Ljava/util/List;"
          "clear" "()V")
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "sort" "(Ljava/util/Comparator;)V" (comparator) (:public)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (dex-invoke-static "Ljava/util/Collections;" "sort" "(Ljava/util/List;Ljava/util/Comparator;)V"
          (dex-invoke-direct this :self "target" "()Ljava/util/List;") comparator)
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-direct this :self "changed" "()V"))
  (:method "changed" "()V" () (:private)
    (when (dex-if-nez (java-field "notifyOnChange" "Z"))
      (dex-invoke-virtual this :self "notifyDataSetChanged" "()V")))
  (:method "notifyDataSetChanged" "()V" () (:public)
    (dex-invoke-super this "Landroid/widget/BaseAdapter;" "notifyDataSetChanged" "()V")
    (java-set-field "notifyOnChange" "Z" 1))
  (:method "setNotifyOnChange" "(Z)V" (notify-on-change) (:public)
    (java-set-field "notifyOnChange" "Z" notify-on-change))
  (:method "getContext" "()Landroid/content/Context;" () (:public)
    (java-return (java-field "context" "Landroid/content/Context;")))
  (:method "getCount" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "objects" "Ljava/util/List;") "Ljava/util/List;" "size"
                   "()I")))
  (:method "getItem" "(I)Ljava/lang/Object;" (position) (:public)
    (java-return (dex-invoke-interface (java-field "objects" "Ljava/util/List;") "Ljava/util/List;" "get"
                   "(I)Ljava/lang/Object;" position)))
  (:method "getPosition" "(Ljava/lang/Object;)I" (item) (:public)
    (java-return (dex-invoke-interface (java-field "objects" "Ljava/util/List;") "Ljava/util/List;" "indexOf"
                   "(Ljava/lang/Object;)I" item)))
  (:method "getItemId" "(I)J" (position) (:public) (java-return (dex-int-to-long position)))
  (:method "getView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public)
    (java-return (dex-invoke-direct this :self "createView"
                   "(Landroid/view/LayoutInflater;ILandroid/view/View;Landroid/view/ViewGroup;I)Landroid/view/View;"
                   (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
                     "(Landroid/content/Context;)Landroid/view/LayoutInflater;"
                     (java-field "context" "Landroid/content/Context;")) position convert-view parent
                   (java-field "resource" "I"))))
  (:method "createView"
      "(Landroid/view/LayoutInflater;ILandroid/view/View;Landroid/view/ViewGroup;I)Landroid/view/View;"
      (inflater position convert-view parent res) (:private)
    :form
    (let ((cs 0))
      (block method
        (let ((view (if (dex-if-nez convert-view)
                      convert-view
                      (dex-invoke-virtual inflater "Landroid/view/LayoutInflater;" "inflate"
                        "(ILandroid/view/ViewGroup;Z)Landroid/view/View;" res parent 0))))
          (let ((text 0))
            (dex-try
              (setq text (if (dex-if-eqz (java-field "fieldId" "I"))
                           (dex-check-cast "Landroid/widget/TextView;" view)
                           (dex-check-cast "Landroid/widget/TextView;"
                             (dex-invoke-virtual view "Landroid/view/View;" "findViewById"
                               "(I)Landroid/view/View;" (java-field "fieldId" "I")))))
              (:catch ("Ljava/lang/ClassCastException;") e
                (dex-throw (java-new "Ljava/lang/IllegalStateException;"
                             "(Ljava/lang/String;Ljava/lang/Throwable;)V"
                             (dex-const-string "ArrayAdapter requires the resource ID to be a TextView") e))))
            (when (dex-if-eqz text)
              (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                           (java-string "Failed to find view with ID " ("I" (java-field "fieldId" "I"))
                             " in item layout"))))
            (let ((item (dex-invoke-virtual this :self "getItem" "(I)Ljava/lang/Object;" position)))
              (dex-invoke-virtual text "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V"
                (if (java-instance cs "Ljava/lang/CharSequence;" item)
                  cs
                  (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
                    item)))
              (java-return view)))))))
  (:method "setDropDownViewResource" "(I)V" (resource) (:public)
    (java-set-field "dropDownResource" "I" resource))
  (:method "setDropDownViewTheme" "(Landroid/content/res/Resources$Theme;)V" (theme) (:public)
    (java-set-field "dropDownTheme" "Landroid/content/res/Resources$Theme;" theme))
  (:method "getDropDownViewTheme" "()Landroid/content/res/Resources$Theme;" () (:public)
    (java-return (java-field "dropDownTheme" "Landroid/content/res/Resources$Theme;")))
  (:method "getDropDownView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public)
    (let ((c (if (dex-if-nez (java-field "dropDownTheme" "Landroid/content/res/Resources$Theme;"))
               (java-new "Landroid/view/ContextThemeWrapper;"
                 "(Landroid/content/Context;Landroid/content/res/Resources$Theme;)V"
                 (java-field "context" "Landroid/content/Context;")
                 (java-field "dropDownTheme" "Landroid/content/res/Resources$Theme;"))
               (java-field "context" "Landroid/content/Context;"))))
      (java-return (dex-invoke-direct this :self "createView"
                     "(Landroid/view/LayoutInflater;ILandroid/view/View;Landroid/view/ViewGroup;I)Landroid/view/View;"
                     (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
                       "(Landroid/content/Context;)Landroid/view/LayoutInflater;" c) position convert-view
                     parent (java-field "dropDownResource" "I")))))
  (:method "createFromResource" "(Landroid/content/Context;II)Landroid/widget/ArrayAdapter;"
      (context text-array-res-id text-view-res-id) (:public :static)
    (java-return (java-new :self "(Landroid/content/Context;IILjava/util/List;)V" context text-view-res-id 0
                   (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                     (dex-invoke-static "Ljava/util/Arrays;" "asList" "([Ljava/lang/Object;)Ljava/util/List;"
                       (dex-invoke-virtual
                         (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                           "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                         "getTextArray" "(I)[Ljava/lang/CharSequence;" text-array-res-id))))))
  (:method "getFilter" "()Landroid/widget/Filter;" () (:public)
    (when (dex-if-eqz (java-field "filter" "Landroid/widget/ArrayAdapter$ArrayFilter;"))
      (java-set-field "filter" "Landroid/widget/ArrayAdapter$ArrayFilter;"
        (java-new "Landroid/widget/ArrayAdapter$ArrayFilter;" "(Landroid/widget/ArrayAdapter;)V" this)))
    (java-return (java-field "filter" "Landroid/widget/ArrayAdapter$ArrayFilter;")))
  (:method "getAutofillOptions" "()[Ljava/lang/CharSequence;" () (:public)
    (let ((explicit (dex-invoke-super this "Landroid/widget/BaseAdapter;" "getAutofillOptions"
                      "()[Ljava/lang/CharSequence;")))
      (when (dex-if-nez explicit) (java-return explicit))
      (when (dex-if-nez (dex-invoke-interface (java-field "objects" "Ljava/util/List;") "Ljava/util/List;"
                          "isEmpty" "()Z"))
        (java-return 0))
      (let ((options (dex-new-array "[Ljava/lang/CharSequence;"
                       (dex-invoke-interface (java-field "objects" "Ljava/util/List;") "Ljava/util/List;"
                         "size" "()I"))))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length options)) (setq i (dex-add-int i 1)))
            (let* ((%array-3 options) (%index-4 i))
              (dex-aput-object %array-3 %index-4
                (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
                  (dex-invoke-interface (java-field "objects" "Ljava/util/List;") "Ljava/util/List;" "get"
                    "(I)Ljava/lang/Object;" i))))))
        (java-return options)))))
(java-class "Landroid/widget/ArrayAdapter$ArrayFilter;"
  (:super "Landroid/widget/Filter;" :access (:private :final) :source "android/widget/ArrayAdapter.java"
    :outer "Landroid/widget/ArrayAdapter;")
  (:field "this$0" "Landroid/widget/ArrayAdapter;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/ArrayAdapter;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Landroid/widget/ArrayAdapter;" %outer)
    (dex-invoke-direct this "Landroid/widget/Filter;" "<init>" "()V"))
  (:method "performFiltering" "(Ljava/lang/CharSequence;)Landroid/widget/Filter$FilterResults;" (prefix)
      (:protected)
    (let ((results (java-new "Landroid/widget/Filter$FilterResults;" "()V")))
      (let ((values 0))
        (let ((%monitor-1 (dex-iget-object (java-field "this$0" "Landroid/widget/ArrayAdapter;")
                            "Landroid/widget/ArrayAdapter;" "lock" "Ljava/lang/Object;")))
          (dex-monitor-enter %monitor-1)
          (unwind-protect
            (progn
              (when (dex-if-eqz (dex-iget-object (java-field "this$0" "Landroid/widget/ArrayAdapter;")
                                  "Landroid/widget/ArrayAdapter;" "originalValues" "Ljava/util/ArrayList;"))
                (let* ((%object-2 (java-field "this$0" "Landroid/widget/ArrayAdapter;")))
                  (dex-iput-object %object-2 "Landroid/widget/ArrayAdapter;" "originalValues"
                    "Ljava/util/ArrayList;"
                    (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                      (dex-iget-object (java-field "this$0" "Landroid/widget/ArrayAdapter;")
                        "Landroid/widget/ArrayAdapter;" "objects" "Ljava/util/List;")))))
              (setq values (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
                             (dex-iget-object (java-field "this$0" "Landroid/widget/ArrayAdapter;")
                               "Landroid/widget/ArrayAdapter;" "originalValues" "Ljava/util/ArrayList;"))))
            (dex-monitor-exit %monitor-1)))
        (when (or
                (dex-if-eqz prefix)
                (dex-if-eqz (dex-invoke-interface prefix "Ljava/lang/CharSequence;" "length" "()I")))
          (progn
            (dex-iput-object results "Landroid/widget/Filter$FilterResults;" "values" "Ljava/lang/Object;"
              values)
            (dex-iput results "Landroid/widget/Filter$FilterResults;" "count" "I"
              (dex-invoke-virtual values "Ljava/util/ArrayList;" "size" "()I"))
            (java-return results)))
        (let ((p (dex-invoke-virtual
                   (dex-invoke-interface prefix "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "toLowerCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                   (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;"))))
          (let ((kept (java-new "Ljava/util/ArrayList;" "()V")))
            (java-for-each (v "Ljava/util/ArrayList;" values :by dex-invoke-virtual)
              (let ((text (dex-invoke-virtual
                            (dex-invoke-static "Ljava/lang/String;" "valueOf"
                              "(Ljava/lang/Object;)Ljava/lang/String;" v) "Ljava/lang/String;" "toLowerCase"
                            "(Ljava/util/Locale;)Ljava/lang/String;"
                            (dex-sget-object "Ljava/util/Locale;" "ROOT" "Ljava/util/Locale;"))))
                (when (dex-if-nez (dex-invoke-virtual text "Ljava/lang/String;" "startsWith"
                                    "(Ljava/lang/String;)Z" p))
                  (progn
                    (dex-invoke-virtual kept "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" v)
                    (return-from continue)))
                (java-for-each (word "[Ljava/lang/String;"
                                 (dex-invoke-virtual text "Ljava/lang/String;" "split"
                                   "(Ljava/lang/String;)[Ljava/lang/String;" (dex-const-string " ")))
                  (when (dex-if-nez (dex-invoke-virtual word "Ljava/lang/String;" "startsWith"
                                      "(Ljava/lang/String;)Z" p))
                    (progn
                      (dex-invoke-virtual kept "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z" v)
                      (return-from break))))))
            (dex-iput-object results "Landroid/widget/Filter$FilterResults;" "values" "Ljava/lang/Object;"
              kept)
            (dex-iput results "Landroid/widget/Filter$FilterResults;" "count" "I"
              (dex-invoke-virtual kept "Ljava/util/ArrayList;" "size" "()I"))
            (java-return results))))))
  (:method "publishResults" "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterResults;)V"
      (constraint results) (:protected)
    (let* ((%object-1 (java-field "this$0" "Landroid/widget/ArrayAdapter;")))
      (dex-iput-object %object-1 "Landroid/widget/ArrayAdapter;" "objects" "Ljava/util/List;"
        (dex-check-cast "Ljava/util/List;"
          (dex-iget-object results "Landroid/widget/Filter$FilterResults;" "values" "Ljava/lang/Object;"))))
    (if (dex-if-gtz (dex-iget results "Landroid/widget/Filter$FilterResults;" "count" "I"))
      (dex-invoke-virtual (java-field "this$0" "Landroid/widget/ArrayAdapter;")
        "Landroid/widget/ArrayAdapter;" "notifyDataSetChanged" "()V")
      (dex-invoke-virtual (java-field "this$0" "Landroid/widget/ArrayAdapter;")
        "Landroid/widget/ArrayAdapter;" "notifyDataSetInvalidated" "()V"))))
(java-class "Landroid/widget/AutoCompleteTextView;"
  (:super "Landroid/widget/EditText;" :interfaces ("Landroid/widget/Filter$FilterListener;") :access (:public)
    :source "android/widget/AutoCompleteTextView.java")
  (:field "adapter" "Landroid/widget/ListAdapter;" (:private))
  (:field "filter" "Landroid/widget/Filter;" (:private))
  (:field "threshold" "I" (:private))
  (:field "dropDownWidth" "I" (:private))
  (:field "dropDownHeight" "I" (:private))
  (:field "dropDownHorizontalOffset" "I" (:private))
  (:field "dropDownVerticalOffset" "I" (:private))
  (:field "listSelection" "I" (:private))
  (:field "popupShowing" "Z" (:private))
  (:field "blockCompletion" "Z" (:private))
  (:field "completionHint" "Ljava/lang/CharSequence;" (:private))
  (:field "dropDownBackground" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;" (:private))
  (:field "itemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;" (:private))
  (:field "dismissListener" "Landroid/widget/AutoCompleteTextView$OnDismissListener;" (:private))
  (:field "validator" "Landroid/widget/AutoCompleteTextView$Validator;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;IILandroid/content/res/Resources$Theme;)V" context
      attrs def-style-attr def-style-res 0))
  (:method "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;IILandroid/content/res/Resources$Theme;)V"
      (context attrs def-style-attr def-style-res popup-theme) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/EditText;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "threshold" "I" 2)
    (java-set-field "dropDownWidth" "I" -2)
    (java-set-field "dropDownHeight" "I" -2)
    (java-set-field "listSelection" "I" (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I"))
    (dex-invoke-virtual this :self "addTextChangedListener" "(Landroid/text/TextWatcher;)V"
      (java-new "Landroid/widget/AutoCompleteTextView$1;" "(Landroid/widget/AutoCompleteTextView;)V" this)))
  (:method "doAfterTextChanged" "()V" () (:private)
    (when (dex-if-nez (java-field "blockCompletion" "Z")) (java-return))
    (if (dex-if-nez (dex-invoke-virtual this :self "enoughToFilter" "()Z"))
      (when (dex-if-nez (java-field "filter" "Landroid/widget/Filter;"))
        (dex-invoke-virtual this :self "performFiltering" "(Ljava/lang/CharSequence;I)V"
          (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;") 0))
      (dex-invoke-virtual this :self "dismissDropDown" "()V")))
  (:method "setAdapter" "(Landroid/widget/ListAdapter;)V" (adapter) (:public)
    (java-set-field "adapter" "Landroid/widget/ListAdapter;" adapter)
    (java-set-field "filter" "Landroid/widget/Filter;"
      (if (dex-if-nez adapter)
        (dex-invoke-interface adapter "Landroid/widget/ListAdapter;" "getFilter" "()Landroid/widget/Filter;")
        0)))
  (:method "getAdapter" "()Landroid/widget/ListAdapter;" () (:public)
    (java-return (java-field "adapter" "Landroid/widget/ListAdapter;")))
  (:method "getFilter" "()Landroid/widget/Filter;" () (:protected)
    (java-return (java-field "filter" "Landroid/widget/Filter;")))
  (:method "setThreshold" "(I)V" (threshold) (:public)
    (java-set-field "threshold" "I" (if (dex-if-lez threshold) 1 threshold)))
  (:method "getThreshold" "()I" () (:public) (java-return (java-field "threshold" "I")))
  (:method "enoughToFilter" "()Z" () (:public)
    (java-return (b2i (dex-if-ge
                        (dex-invoke-interface
                          (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")
                          "Landroid/text/Editable;" "length" "()I") (java-field "threshold" "I")))))
  (:method "performFiltering" "(Ljava/lang/CharSequence;I)V" (text key-code) (:protected)
    (dex-invoke-virtual (java-field "filter" "Landroid/widget/Filter;") "Landroid/widget/Filter;" "filter"
      "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterListener;)V" text this))
  (:method "onFilterComplete" "(I)V" (count) (:public)
    (if (and
          (and (dex-if-gtz count) (dex-if-nez (dex-invoke-virtual this :self "enoughToFilter" "()Z")))
          (dex-if-nez (dex-invoke-virtual this :self "hasFocus" "()Z")))
      (dex-invoke-virtual this :self "showDropDown" "()V")
      (dex-invoke-virtual this :self "dismissDropDown" "()V")))
  (:method "showDropDown" "()V" () (:public) (java-set-field "popupShowing" "Z" 1))
  (:method "dismissDropDown" "()V" () (:public)
    (when (not (dex-if-nez (java-field "popupShowing" "Z"))) (java-return))
    (java-set-field "popupShowing" "Z" 0)
    (when (dex-if-nez (java-field "dismissListener" "Landroid/widget/AutoCompleteTextView$OnDismissListener;"))
      (dex-invoke-interface
        (java-field "dismissListener" "Landroid/widget/AutoCompleteTextView$OnDismissListener;")
        "Landroid/widget/AutoCompleteTextView$OnDismissListener;" "onDismiss" "()V")))
  (:method "isPopupShowing" "()Z" () (:public) (java-return (java-field "popupShowing" "Z")))
  (:method "setOnItemClickListener" "(Landroid/widget/AdapterView$OnItemClickListener;)V" (l) (:public)
    (java-set-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;" l))
  (:method "getOnItemClickListener" "()Landroid/widget/AdapterView$OnItemClickListener;" () (:public)
    (java-return (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")))
  (:method "setOnItemSelectedListener" "(Landroid/widget/AdapterView$OnItemSelectedListener;)V" (l) (:public)
    (java-set-field "itemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;" l))
  (:method "getOnItemSelectedListener" "()Landroid/widget/AdapterView$OnItemSelectedListener;" () (:public)
    (java-return (java-field "itemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;")))
  (:method "setOnDismissListener" "(Landroid/widget/AutoCompleteTextView$OnDismissListener;)V"
      (dismiss-listener) (:public)
    (java-set-field "dismissListener" "Landroid/widget/AutoCompleteTextView$OnDismissListener;"
      dismiss-listener))
  (:method "setCompletionHint" "(Ljava/lang/CharSequence;)V" (hint) (:public)
    (java-set-field "completionHint" "Ljava/lang/CharSequence;" hint))
  (:method "getCompletionHint" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "completionHint" "Ljava/lang/CharSequence;")))
  (:method "getDropDownWidth" "()I" () (:public) (java-return (java-field "dropDownWidth" "I")))
  (:method "setDropDownWidth" "(I)V" (width) (:public) (java-set-field "dropDownWidth" "I" width))
  (:method "getDropDownHeight" "()I" () (:public) (java-return (java-field "dropDownHeight" "I")))
  (:method "setDropDownHeight" "(I)V" (height) (:public) (java-set-field "dropDownHeight" "I" height))
  (:method "setDropDownHorizontalOffset" "(I)V" (offset) (:public)
    (java-set-field "dropDownHorizontalOffset" "I" offset))
  (:method "getDropDownHorizontalOffset" "()I" () (:public)
    (java-return (java-field "dropDownHorizontalOffset" "I")))
  (:method "setDropDownVerticalOffset" "(I)V" (offset) (:public)
    (java-set-field "dropDownVerticalOffset" "I" offset))
  (:method "getDropDownVerticalOffset" "()I" () (:public)
    (java-return (java-field "dropDownVerticalOffset" "I")))
  (:method "setDropDownBackgroundDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public)
    (java-set-field "dropDownBackground" "Landroid/graphics/drawable/Drawable;" d))
  (:method "setDropDownBackgroundResource" "(I)V" (id) (:public)
    (java-set-field "dropDownBackground" "Landroid/graphics/drawable/Drawable;"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" id)))
  (:method "getDropDownBackground" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "dropDownBackground" "Landroid/graphics/drawable/Drawable;")))
  (:method "setDropDownAnchor" "(I)V" (id) (:public))
  (:method "getListSelection" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "popupShowing" "Z"))
                   (java-field "listSelection" "I")
                   (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I"))))
  (:method "setListSelection" "(I)V" (position) (:public)
    (when (and (dex-if-nez (java-field "popupShowing" "Z")) (dex-if-gez position))
      (java-set-field "listSelection" "I" position)))
  (:method "clearListSelection" "()V" () (:public)
    (java-set-field "listSelection" "I" (dex-sget "Landroid/widget/AdapterView;" "INVALID_POSITION" "I")))
  (:method "performCompletion" "()V" () (:public)
    (when (or
            (or
              (dex-if-eqz (java-field "adapter" "Landroid/widget/ListAdapter;"))
              (dex-if-ltz (java-field "listSelection" "I")))
            (dex-if-ge (java-field "listSelection" "I")
              (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                "Landroid/widget/ListAdapter;" "getCount" "()I")))
      (java-return))
    (let ((item (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                  "Landroid/widget/ListAdapter;" "getItem" "(I)Ljava/lang/Object;"
                  (java-field "listSelection" "I"))))
      (java-set-field "blockCompletion" "Z" 1)
      (dex-invoke-virtual this :self "replaceText" "(Ljava/lang/CharSequence;)V"
        (dex-invoke-virtual this :self "convertSelectionToString"
          "(Ljava/lang/Object;)Ljava/lang/CharSequence;" item))
      (java-set-field "blockCompletion" "Z" 0)
      (when (dex-if-nez (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;"))
        (dex-invoke-interface
          (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")
          "Landroid/widget/AdapterView$OnItemClickListener;" "onItemClick"
          "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" 0 0 (java-field "listSelection" "I")
          (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
            "Landroid/widget/ListAdapter;" "getItemId" "(I)J" (java-field "listSelection" "I"))))
      (dex-invoke-virtual this :self "dismissDropDown" "()V")))
  (:method "isPerformingCompletion" "()Z" () (:public) (java-return (java-field "blockCompletion" "Z")))
  (:method "convertSelectionToString" "(Ljava/lang/Object;)Ljava/lang/CharSequence;" (selected-item)
      (:protected)
    (java-return (if (dex-if-nez (java-field "filter" "Landroid/widget/Filter;"))
                   (dex-invoke-virtual (java-field "filter" "Landroid/widget/Filter;")
                     "Landroid/widget/Filter;" "convertResultToString"
                     "(Ljava/lang/Object;)Ljava/lang/CharSequence;" selected-item)
                   (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
                     selected-item))))
  (:method "replaceText" "(Ljava/lang/CharSequence;)V" (text) (:protected)
    (dex-invoke-virtual this :self "clearComposingText" "()V")
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V" text)
    (let ((e (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")))
      (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;I)V" e
        (dex-invoke-interface e "Landroid/text/Editable;" "length" "()I"))))
  (:method "clearComposingText" "()V" () (:public))
  (:method "setText" "(Ljava/lang/CharSequence;Z)V" (text filter) (:public)
    (when (dex-if-nez filter)
      (progn (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V" text) (java-return)))
    (java-set-field "blockCompletion" "Z" 1)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V" text)
    (java-set-field "blockCompletion" "Z" 0))
  (:method "setValidator" "(Landroid/widget/AutoCompleteTextView$Validator;)V" (validator) (:public)
    (java-set-field "validator" "Landroid/widget/AutoCompleteTextView$Validator;" validator))
  (:method "getValidator" "()Landroid/widget/AutoCompleteTextView$Validator;" () (:public)
    (java-return (java-field "validator" "Landroid/widget/AutoCompleteTextView$Validator;")))
  (:method "performValidation" "()V" () (:public)
    (when (dex-if-eqz (java-field "validator" "Landroid/widget/AutoCompleteTextView$Validator;"))
      (java-return))
    (let ((text (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")))
      (when (and
              (not (dex-if-nez (dex-invoke-static "Landroid/text/TextUtils;" "isEmpty"
                                 "(Ljava/lang/CharSequence;)Z" text)))
              (not (dex-if-nez (dex-invoke-interface
                                 (java-field "validator" "Landroid/widget/AutoCompleteTextView$Validator;")
                                 "Landroid/widget/AutoCompleteTextView$Validator;" "isValid"
                                 "(Ljava/lang/CharSequence;)Z" text))))
        (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
          (dex-invoke-interface (java-field "validator" "Landroid/widget/AutoCompleteTextView$Validator;")
            "Landroid/widget/AutoCompleteTextView$Validator;" "fixText"
            "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" text)))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/AutoCompleteTextView$Validator;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AutoCompleteTextView.java" :outer "Landroid/widget/AutoCompleteTextView;")
  (:method "isValid" "(Ljava/lang/CharSequence;)Z" (text) (:public :abstract))
  (:method "fixText" "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" (invalid-text) (:public :abstract)))
(java-class "Landroid/widget/AutoCompleteTextView$OnDismissListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/AutoCompleteTextView.java" :outer "Landroid/widget/AutoCompleteTextView;")
  (:method "onDismiss" "()V" () (:public :abstract)))
(java-class "Landroid/widget/AutoCompleteTextView$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/TextWatcher;")
    :source "android/widget/AutoCompleteTextView.java")
  (:field "this$0" "Landroid/widget/AutoCompleteTextView;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/AutoCompleteTextView;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/AutoCompleteTextView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "beforeTextChanged" "(Ljava/lang/CharSequence;III)V" (s start count after) (:public))
  (:method "onTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before count) (:public))
  (:method "afterTextChanged" "(Landroid/text/Editable;)V" (s) (:public)
    (dex-invoke-direct (java-field "this$0" "Landroid/widget/AutoCompleteTextView;")
      "Landroid/widget/AutoCompleteTextView;" "doAfterTextChanged" "()V")))
(java-class "Landroid/widget/BaseAdapter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/ListAdapter;" "Landroid/widget/SpinnerAdapter;")
    :access (:public :abstract) :source "android/widget/BaseAdapter.java")
  (:field "observers" "Ljava/util/ArrayList;" (:private :final))
  (:field "autofillOptions" "[Ljava/lang/CharSequence;" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "observers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "hasStableIds" "()Z" () (:public) (java-return 0))
  (:method "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (when (dex-if-eqz observer)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "The observer is null."))))
    (let ((%monitor-1 (java-field "observers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (progn
          (when (dex-if-nez (dex-invoke-virtual (java-field "observers" "Ljava/util/ArrayList;")
                              "Ljava/util/ArrayList;" "contains" "(Ljava/lang/Object;)Z" observer))
            (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                         (java-string "Observer " ("Ljava/lang/Object;" observer) " is already registered."))))
          (dex-invoke-virtual (java-field "observers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
            "(Ljava/lang/Object;)Z" observer))
        (dex-monitor-exit %monitor-1))))
  (:method "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (when (dex-if-eqz observer)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "The observer is null."))))
    (let ((%monitor-1 (java-field "observers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (when (not (dex-if-nez (dex-invoke-virtual (java-field "observers" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "remove" "(Ljava/lang/Object;)Z" observer)))
          (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                       (java-string "Observer " ("Ljava/lang/Object;" observer) " was not registered."))))
        (dex-monitor-exit %monitor-1))))
  (:method "observers" "()[Landroid/database/DataSetObserver;" () (:private)
    (let ((%monitor-1 (java-field "observers" "Ljava/util/ArrayList;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (java-return (dex-check-cast "[Landroid/database/DataSetObserver;"
                       (dex-invoke-virtual (java-field "observers" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                         (dex-new-array "[Landroid/database/DataSetObserver;" 0))))
        (dex-monitor-exit %monitor-1))))
  (:method "notifyDataSetChanged" "()V" () (:public)
    (let ((o (dex-invoke-direct this :self "observers" "()[Landroid/database/DataSetObserver;")))
      (let* ((i (dex-sub-int (dex-array-length o) 1)))
        (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
          (dex-invoke-virtual (dex-aget-object o i) "Landroid/database/DataSetObserver;" "onChanged" "()V")))))
  (:method "notifyDataSetInvalidated" "()V" () (:public)
    (let ((o (dex-invoke-direct this :self "observers" "()[Landroid/database/DataSetObserver;")))
      (let* ((i (dex-sub-int (dex-array-length o) 1)))
        (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
          (dex-invoke-virtual (dex-aget-object o i) "Landroid/database/DataSetObserver;" "onInvalidated" "()V")))))
  (:method "areAllItemsEnabled" "()Z" () (:public) (java-return 1))
  (:method "isEnabled" "(I)Z" (position) (:public) (java-return 1))
  (:method "getDropDownView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public)
    (java-return (dex-invoke-virtual this :self "getView"
                   "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;" position convert-view
                   parent)))
  (:method "getItemViewType" "(I)I" (position) (:public) (java-return 0))
  (:method "getViewTypeCount" "()I" () (:public) (java-return 1))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (b2i (dex-if-eqz (dex-invoke-virtual this :self "getCount" "()I")))))
  (:method "getAutofillOptions" "()[Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "autofillOptions" "[Ljava/lang/CharSequence;")))
  (:method "setAutofillOptions" "([Ljava/lang/CharSequence;)V" (options) (:public :varargs)
    (java-set-field "autofillOptions" "[Ljava/lang/CharSequence;" options)))
(java-class "Landroid/widget/Button;"
  (:super "Landroid/widget/TextView;" :access (:public) :source "android/widget/Button.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/TextView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (dex-invoke-virtual this :self "setClickable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setGravity" "(I)V" (dex-sget "Landroid/view/Gravity;" "CENTER" "I")))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/CheckBox;"
  (:super "Landroid/widget/CompoundButton;" :access (:public) :source "android/widget/CheckBox.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CompoundButton;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/Checkable;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/widget/Checkable.java")
  (:method "setChecked" "(Z)V" (checked) (:public :abstract))
  (:method "isChecked" "()Z" () (:public :abstract))
  (:method "toggle" "()V" () (:public :abstract)))
(java-class "Landroid/widget/CheckedTextView;"
  (:super "Landroid/widget/TextView;" :interfaces ("Landroid/widget/Checkable;") :access (:public)
    :source "android/widget/CheckedTextView.java")
  (:field "CHECKED_STATE_SET" "[I" (:private :static :final))
  (:field "checked" "Z" (:private))
  (:field "checkMark" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "checkMarkTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "checkMarkTintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/TextView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "toggle" "()V" () (:public)
    (dex-invoke-virtual this :self "setChecked" "(Z)V" (b2i (not (dex-if-nez (java-field "checked" "Z"))))))
  (:method "isChecked" "()Z" () (:public) (java-return (java-field "checked" "Z")))
  (:method "setChecked" "(Z)V" (checked) (:public)
    (when (dex-if-ne (java-field "checked" "Z") checked)
      (progn
        (java-set-field "checked" "Z" checked)
        (dex-invoke-virtual this :self "refreshDrawableState" "()V"))))
  (:method "setCheckMarkDrawable" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setCheckMarkDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (if (dex-if-nez res-id)
        (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
          "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)
        0)))
  (:method "setCheckMarkDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public)
    (when (dex-if-nez (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setCallback"
        "(Landroid/graphics/drawable/Drawable$Callback;)V" 0))
    (java-set-field "checkMark" "Landroid/graphics/drawable/Drawable;" d)
    (when (dex-if-nez d)
      (progn
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
        (when (dex-if-nez (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z"))
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
            (dex-invoke-virtual this :self "getDrawableState" "()[I")))
        (when (dex-if-nez (java-field "checkMarkTint" "Landroid/content/res/ColorStateList;"))
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintList"
            "(Landroid/content/res/ColorStateList;)V"
            (java-field "checkMarkTint" "Landroid/content/res/ColorStateList;")))
        (when (dex-if-nez (java-field "checkMarkTintMode" "Landroid/graphics/PorterDuff$Mode;"))
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintMode"
            "(Landroid/graphics/PorterDuff$Mode;)V"
            (java-field "checkMarkTintMode" "Landroid/graphics/PorterDuff$Mode;")))
        (when (dex-if-gtz (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight"
                            "()I"))
          (dex-invoke-virtual this :self "setMinimumHeight" "(I)V"
            (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I")))))
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getCheckMarkDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")))
  (:method "setCheckMarkTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "checkMarkTint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getCheckMarkTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "checkMarkTint" "Landroid/content/res/ColorStateList;")))
  (:method "setCheckMarkTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (tint-mode) (:public)
    (java-set-field "checkMarkTintMode" "Landroid/graphics/PorterDuff$Mode;" tint-mode)
    (when (dex-if-nez (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" tint-mode)))
  (:method "getCheckMarkTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "checkMarkTintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "getCompoundPaddingRight" "()I" () (:public)
    (let ((padding (dex-invoke-super this "Landroid/widget/TextView;" "getCompoundPaddingRight" "()I")))
      (java-return (if (dex-if-nez (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
                     (dex-add-int padding (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                            (dex-invoke-virtual
                                              (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                                              "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I")))
                     padding))))
  (:method "onCreateDrawableState" "(I)[I" (extra-space) (:protected)
    (let ((state (dex-invoke-super this "Landroid/widget/TextView;" "onCreateDrawableState" "(I)[I"
                   (dex-add-int extra-space 1))))
      (when (dex-if-nez (java-field "checked" "Z"))
        (dex-invoke-static "Landroid/view/View;" "mergeDrawableStates" "([I[I)[I" state
          (dex-sget-object :self "CHECKED_STATE_SET" "[I")))
      (java-return state)))
  (:method "drawableStateChanged" "()V" () (:protected)
    (dex-invoke-super this "Landroid/widget/TextView;" "drawableStateChanged" "()V")
    (when (and
            (and
              (dex-if-nez (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
              (dex-if-nez (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                            "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
            (dex-if-nez (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                          "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
                          (dex-invoke-virtual this :self "getDrawableState" "()[I"))))
      (dex-invoke-virtual this :self "invalidateDrawable" "(Landroid/graphics/drawable/Drawable;)V"
        (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))))
  (:method "verifyDrawable" "(Landroid/graphics/drawable/Drawable;)Z" (who) (:protected)
    (java-return (b2i (or
                        (dex-if-eq who (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
                        (dex-if-nez (dex-invoke-super this "Landroid/widget/TextView;" "verifyDrawable"
                                      "(Landroid/graphics/drawable/Drawable;)Z" who))))))
  (:method "jumpDrawablesToCurrentState" "()V" () (:public)
    (dex-invoke-super this "Landroid/widget/TextView;" "jumpDrawablesToCurrentState" "()V")
    (when (dex-if-nez (java-field "checkMark" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "jumpToCurrentState" "()V")))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected)
    (dex-invoke-super this "Landroid/widget/TextView;" "onDraw" "(Landroid/graphics/Canvas;)V" canvas)
    (when (dex-if-eqz (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")) (java-return))
    (let ((w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
               (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                 "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I"))))
      (let ((h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                 (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                   "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I"))))
        (let ((g (dex-and-int (dex-invoke-virtual this :self "getGravity" "()I")
                   (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I"))))
          (let ((top (if (dex-if-eq g (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I"))
                       (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I") h)
                       (if (dex-if-eq g (dex-sget "Landroid/view/Gravity;" "CENTER_VERTICAL" "I"))
                         (dex-div-int (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I") h) 2)
                         0))))
            (let ((right (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
                           (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
              (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V" (dex-sub-int right w) top right
                (dex-add-int top h))
              (dex-invoke-virtual (java-field "checkMark" "Landroid/graphics/drawable/Drawable;")
                "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V" canvas)))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CHECKED_STATE_SET" "[I" (java-array "[I" 16842912))))
(java-class "Landroid/widget/CompoundButton;"
  (:super "Landroid/widget/Button;" :interfaces ("Landroid/widget/Checkable;") :access (:public :abstract)
    :source "android/widget/CompoundButton.java")
  (:field "CHECKED_STATE_SET" "[I" (:private :static :final))
  (:field "checked" "Z" (:private))
  (:field "broadcasting" "Z" (:private))
  (:field "buttonDrawable" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "buttonTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "buttonTintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:field "onCheckedChangeListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;" (:private))
  (:field "widgetListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/Button;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (dex-invoke-virtual this :self "setGravity" "(I)V"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "CENTER_VERTICAL" "I")
        (dex-sget "Landroid/view/Gravity;" "START" "I"))))
  (:method "toggle" "()V" () (:public)
    (dex-invoke-virtual this :self "setChecked" "(Z)V" (b2i (not (dex-if-nez (java-field "checked" "Z"))))))
  (:method "performClick" "()Z" () (:public)
    (dex-invoke-virtual this :self "toggle" "()V")
    (let ((handled (dex-invoke-super this "Landroid/widget/Button;" "performClick" "()Z")))
      (when (not (dex-if-nez handled))
        (dex-invoke-virtual this :self "playSoundEffect" "(I)V"
          (dex-sget "Landroid/view/SoundEffectConstants;" "CLICK" "I")))
      (java-return handled)))
  (:method "isChecked" "()Z" () (:public) (java-return (java-field "checked" "Z")))
  (:method "setChecked" "(Z)V" (checked) (:public)
    (when (dex-if-eq (java-field "checked" "Z") checked) (java-return))
    (java-set-field "checked" "Z" checked)
    (dex-invoke-virtual this :self "refreshDrawableState" "()V")
    (when (dex-if-nez (java-field "broadcasting" "Z")) (java-return))
    (java-set-field "broadcasting" "Z" 1)
    (when (dex-if-nez (java-field "onCheckedChangeListener"
                        "Landroid/widget/CompoundButton$OnCheckedChangeListener;"))
      (dex-invoke-interface
        (java-field "onCheckedChangeListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;")
        "Landroid/widget/CompoundButton$OnCheckedChangeListener;" "onCheckedChanged"
        "(Landroid/widget/CompoundButton;Z)V" this checked))
    (when (dex-if-nez (java-field "widgetListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;"))
      (dex-invoke-interface
        (java-field "widgetListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;")
        "Landroid/widget/CompoundButton$OnCheckedChangeListener;" "onCheckedChanged"
        "(Landroid/widget/CompoundButton;Z)V" this checked))
    (java-set-field "broadcasting" "Z" 0))
  (:method "setOnCheckedChangeListener" "(Landroid/widget/CompoundButton$OnCheckedChangeListener;)V"
      (listener) (:public)
    (java-set-field "onCheckedChangeListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;"
      listener))
  (:method "setButtonDrawable" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setButtonDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (if (dex-if-nez res-id)
        (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
          "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)
        0)))
  (:method "setButtonDrawable" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public)
    (when (dex-if-eq (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;") drawable)
      (java-return))
    (when (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
      (progn
        (dex-invoke-virtual (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
          "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" 0)
        (dex-invoke-virtual this :self "unscheduleDrawable" "(Landroid/graphics/drawable/Drawable;)V"
          (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))))
    (java-set-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;" drawable)
    (when (dex-if-nez drawable)
      (progn
        (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
        (when (dex-if-nez (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "isStateful"
                            "()Z"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
            (dex-invoke-virtual this :self "getDrawableState" "()[I")))
        (when (dex-if-nez (java-field "buttonTint" "Landroid/content/res/ColorStateList;"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setTintList"
            "(Landroid/content/res/ColorStateList;)V"
            (java-field "buttonTint" "Landroid/content/res/ColorStateList;")))
        (when (dex-if-nez (java-field "buttonTintMode" "Landroid/graphics/PorterDuff$Mode;"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setTintMode"
            "(Landroid/graphics/PorterDuff$Mode;)V"
            (java-field "buttonTintMode" "Landroid/graphics/PorterDuff$Mode;")))
        (dex-invoke-direct this :self "buttonMinHeight" "(I)V"
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I"))))
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "buttonMinHeight" "(I)V" (h) (:private)
    (when (dex-if-gtz h) (dex-invoke-virtual this :self "setMinimumHeight" "(I)V" h)))
  (:method "getButtonDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")))
  (:method "setButtonTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "buttonTint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getButtonTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "buttonTint" "Landroid/content/res/ColorStateList;")))
  (:method "setButtonTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (tint-mode) (:public)
    (java-set-field "buttonTintMode" "Landroid/graphics/PorterDuff$Mode;" tint-mode)
    (when (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" tint-mode)))
  (:method "getButtonTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "buttonTintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "getCompoundPaddingLeft" "()I" () (:public)
    (let ((padding (dex-invoke-super this "Landroid/widget/Button;" "getCompoundPaddingLeft" "()I")))
      (java-return (if (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
                     (dex-add-int padding (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                            (dex-invoke-virtual
                                              (java-field "buttonDrawable"
                                                "Landroid/graphics/drawable/Drawable;")
                                              "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I")))
                     padding))))
  (:method "onCreateDrawableState" "(I)[I" (extra-space) (:protected)
    (let ((state (dex-invoke-super this "Landroid/widget/Button;" "onCreateDrawableState" "(I)[I"
                   (dex-add-int extra-space 1))))
      (when (dex-if-nez (java-field "checked" "Z"))
        (dex-invoke-static "Landroid/view/View;" "mergeDrawableStates" "([I[I)[I" state
          (dex-sget-object :self "CHECKED_STATE_SET" "[I")))
      (java-return state)))
  (:method "drawableStateChanged" "()V" () (:protected)
    (dex-invoke-super this "Landroid/widget/Button;" "drawableStateChanged" "()V")
    (when (and
            (and
              (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
              (dex-if-nez (dex-invoke-virtual
                            (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
                            "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
            (dex-if-nez (dex-invoke-virtual
                          (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
                          "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
                          (dex-invoke-virtual this :self "getDrawableState" "()[I"))))
      (dex-invoke-virtual this :self "invalidateDrawable" "(Landroid/graphics/drawable/Drawable;)V"
        (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))))
  (:method "drawableHotspotChanged" "(FF)V" (x y) (:public)
    (dex-invoke-super this "Landroid/widget/Button;" "drawableHotspotChanged" "(FF)V" x y)
    (when (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setHotspot" "(FF)V" x y)))
  (:method "verifyDrawable" "(Landroid/graphics/drawable/Drawable;)Z" (who) (:protected)
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-super this "Landroid/widget/Button;" "verifyDrawable"
                                      "(Landroid/graphics/drawable/Drawable;)Z" who))
                        (dex-if-eq who (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))))))
  (:method "jumpDrawablesToCurrentState" "()V" () (:public)
    (dex-invoke-super this "Landroid/widget/Button;" "jumpDrawablesToCurrentState" "()V")
    (when (dex-if-nez (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "jumpToCurrentState" "()V")))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected)
    (let ((d (java-field "buttonDrawable" "Landroid/graphics/drawable/Drawable;")))
      (when (dex-if-nez d)
        (let ((h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                   (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I"))))
          (let ((w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                     (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I"))))
            (let ((g (dex-and-int (dex-invoke-virtual this :self "getGravity" "()I")
                       (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I"))))
              (let ((top (if (dex-if-eq g (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I"))
                           (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I") h)
                           (if (dex-if-eq g (dex-sget "Landroid/view/Gravity;" "CENTER_VERTICAL" "I"))
                             (dex-div-int (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I") h) 2)
                             0))))
                (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V" 0 top w
                  (dex-add-int top h))
                (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "draw"
                  "(Landroid/graphics/Canvas;)V" canvas))))))
      (dex-invoke-super this "Landroid/widget/Button;" "onDraw" "(Landroid/graphics/Canvas;)V" canvas)))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CHECKED_STATE_SET" "[I" (java-array "[I" 16842912))))
(java-class "Landroid/widget/CompoundButton$OnCheckedChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/CompoundButton.java" :outer "Landroid/widget/CompoundButton;")
  (:method "onCheckedChanged" "(Landroid/widget/CompoundButton;Z)V" (button-view is-checked)
      (:public :abstract)))
(java-class "Landroid/widget/CursorAdapter;"
  (:super "Landroid/widget/BaseAdapter;" :interfaces ("Landroid/widget/Filterable;")
    :access (:public :abstract) :source "android/widget/CursorAdapter.java")
  (:field "FLAG_AUTO_REQUERY" "I" (:public :static :final) 1)
  (:field "FLAG_REGISTER_CONTENT_OBSERVER" "I" (:public :static :final) 2)
  (:field "mDataValid" "Z" (:protected))
  (:field "mAutoRequery" "Z" (:protected))
  (:field "mCursor" "Landroid/database/Cursor;" (:protected))
  (:field "mContext" "Landroid/content/Context;" (:protected))
  (:field "mRowIDColumn" "I" (:protected))
  (:field "observe" "Z" (:private))
  (:field "filterQueryProvider" "Landroid/widget/FilterQueryProvider;" (:private))
  (:field "filter" "Landroid/widget/Filter;" (:private))
  (:field "changeObserver" "Landroid/database/ContentObserver;" (:private :final))
  (:field "dataSetObserver" "Landroid/database/DataSetObserver;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;Landroid/database/Cursor;)V" (context c) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/BaseAdapter;" "<init>" "()V")
    (java-set-field "changeObserver" "Landroid/database/ContentObserver;"
      (java-new "Landroid/widget/CursorAdapter$1;" "(Landroid/widget/CursorAdapter;Landroid/os/Handler;)V"
        this (java-new "Landroid/os/Handler;" "()V")))
    (java-set-field "dataSetObserver" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/CursorAdapter$2;" "(Landroid/widget/CursorAdapter;)V" this))
    (dex-invoke-virtual this :self "init" "(Landroid/content/Context;Landroid/database/Cursor;I)V" context c
      (dex-sget :self "FLAG_AUTO_REQUERY" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/database/Cursor;Z)V" (context c auto-requery)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/BaseAdapter;" "<init>" "()V")
    (java-set-field "changeObserver" "Landroid/database/ContentObserver;"
      (java-new "Landroid/widget/CursorAdapter$1;" "(Landroid/widget/CursorAdapter;Landroid/os/Handler;)V"
        this (java-new "Landroid/os/Handler;" "()V")))
    (java-set-field "dataSetObserver" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/CursorAdapter$2;" "(Landroid/widget/CursorAdapter;)V" this))
    (dex-invoke-virtual this :self "init" "(Landroid/content/Context;Landroid/database/Cursor;I)V" context c
      (if (dex-if-nez auto-requery)
        (dex-sget :self "FLAG_AUTO_REQUERY" "I")
        (dex-sget :self "FLAG_REGISTER_CONTENT_OBSERVER" "I"))))
  (:method "<init>" "(Landroid/content/Context;Landroid/database/Cursor;I)V" (context c flags)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/BaseAdapter;" "<init>" "()V")
    (java-set-field "changeObserver" "Landroid/database/ContentObserver;"
      (java-new "Landroid/widget/CursorAdapter$1;" "(Landroid/widget/CursorAdapter;Landroid/os/Handler;)V"
        this (java-new "Landroid/os/Handler;" "()V")))
    (java-set-field "dataSetObserver" "Landroid/database/DataSetObserver;"
      (java-new "Landroid/widget/CursorAdapter$2;" "(Landroid/widget/CursorAdapter;)V" this))
    (dex-invoke-virtual this :self "init" "(Landroid/content/Context;Landroid/database/Cursor;I)V" context c
      flags))
  (:method "init" "(Landroid/content/Context;Landroid/database/Cursor;Z)V" (context c auto-requery)
      (:protected)
    (dex-invoke-virtual this :self "init" "(Landroid/content/Context;Landroid/database/Cursor;I)V" context c
      (if (dex-if-nez auto-requery)
        (dex-sget :self "FLAG_AUTO_REQUERY" "I")
        (dex-sget :self "FLAG_REGISTER_CONTENT_OBSERVER" "I"))))
  (:method "init" "(Landroid/content/Context;Landroid/database/Cursor;I)V" (context c flags) ()
    (java-set-field "mAutoRequery" "Z"
      (b2i (dex-if-nez (dex-and-int flags (dex-sget :self "FLAG_AUTO_REQUERY" "I")))))
    (java-set-field "observe" "Z"
      (b2i (or
             (dex-if-nez (java-field "mAutoRequery" "Z"))
             (dex-if-nez (dex-and-int flags (dex-sget :self "FLAG_REGISTER_CONTENT_OBSERVER" "I"))))))
    (java-set-field "mContext" "Landroid/content/Context;" context)
    (java-set-field "mCursor" "Landroid/database/Cursor;" c)
    (java-set-field "mDataValid" "Z" (b2i (dex-if-nez c)))
    (java-set-field "mRowIDColumn" "I"
      (if (dex-if-nez c)
        (dex-invoke-interface c "Landroid/database/Cursor;" "getColumnIndexOrThrow" "(Ljava/lang/String;)I"
          (dex-const-string "_id"))
        -1))
    (when (dex-if-nez c) (dex-invoke-direct this :self "register" "(Landroid/database/Cursor;)V" c)))
  (:method "register" "(Landroid/database/Cursor;)V" (c) (:private)
    (when (dex-if-nez (java-field "observe" "Z"))
      (dex-invoke-interface c "Landroid/database/Cursor;" "registerContentObserver"
        "(Landroid/database/ContentObserver;)V"
        (java-field "changeObserver" "Landroid/database/ContentObserver;")))
    (dex-invoke-interface c "Landroid/database/Cursor;" "registerDataSetObserver"
      "(Landroid/database/DataSetObserver;)V"
      (java-field "dataSetObserver" "Landroid/database/DataSetObserver;")))
  (:method "unregister" "(Landroid/database/Cursor;)V" (c) (:private)
    (when (dex-if-nez (java-field "observe" "Z"))
      (dex-invoke-interface c "Landroid/database/Cursor;" "unregisterContentObserver"
        "(Landroid/database/ContentObserver;)V"
        (java-field "changeObserver" "Landroid/database/ContentObserver;")))
    (dex-invoke-interface c "Landroid/database/Cursor;" "unregisterDataSetObserver"
      "(Landroid/database/DataSetObserver;)V"
      (java-field "dataSetObserver" "Landroid/database/DataSetObserver;")))
  (:method "getCursor" "()Landroid/database/Cursor;" () (:public)
    (java-return (java-field "mCursor" "Landroid/database/Cursor;")))
  (:method "getCount" "()I" () (:public)
    (java-return (if (and
                       (dex-if-nez (java-field "mDataValid" "Z"))
                       (dex-if-nez (java-field "mCursor" "Landroid/database/Cursor;")))
                   (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                     "Landroid/database/Cursor;" "getCount" "()I")
                   0)))
  (:method "getItem" "(I)Ljava/lang/Object;" (position) (:public)
    (when (or
            (not (dex-if-nez (java-field "mDataValid" "Z")))
            (dex-if-eqz (java-field "mCursor" "Landroid/database/Cursor;")))
      (java-return 0))
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "moveToPosition" "(I)Z" position)
    (java-return (java-field "mCursor" "Landroid/database/Cursor;")))
  (:method "getItemId" "(I)J" (position) (:public)
    (java-return (if (and
                       (and
                         (dex-if-nez (java-field "mDataValid" "Z"))
                         (dex-if-nez (java-field "mCursor" "Landroid/database/Cursor;")))
                       (dex-if-nez (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                                     "Landroid/database/Cursor;" "moveToPosition" "(I)Z" position)))
                   (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                     "Landroid/database/Cursor;" "getLong" "(I)J" (java-field "mRowIDColumn" "I"))
                   (dex-int-to-long 0))))
  (:method "hasStableIds" "()Z" () (:public) (java-return 1))
  (:method "getView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public)
    (when (not (dex-if-nez (java-field "mDataValid" "Z")))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "this should only be called when the cursor is valid"))))
    (when (not (dex-if-nez (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                             "Landroid/database/Cursor;" "moveToPosition" "(I)Z" position)))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (java-string "couldn't move cursor to position " ("I" position)))))
    (let ((v (if (dex-if-nez convert-view)
               convert-view
               (dex-invoke-virtual this :self "newView"
                 "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
                 (java-field "mContext" "Landroid/content/Context;")
                 (java-field "mCursor" "Landroid/database/Cursor;") parent))))
      (dex-invoke-virtual this :self "bindView"
        "(Landroid/view/View;Landroid/content/Context;Landroid/database/Cursor;)V" v
        (java-field "mContext" "Landroid/content/Context;") (java-field "mCursor" "Landroid/database/Cursor;"))
      (java-return v)))
  (:method "getDropDownView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public)
    (when (not (dex-if-nez (java-field "mDataValid" "Z"))) (java-return 0))
    (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
      "moveToPosition" "(I)Z" position)
    (let ((v (if (dex-if-nez convert-view)
               convert-view
               (dex-invoke-virtual this :self "newDropDownView"
                 "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
                 (java-field "mContext" "Landroid/content/Context;")
                 (java-field "mCursor" "Landroid/database/Cursor;") parent))))
      (dex-invoke-virtual this :self "bindView"
        "(Landroid/view/View;Landroid/content/Context;Landroid/database/Cursor;)V" v
        (java-field "mContext" "Landroid/content/Context;") (java-field "mCursor" "Landroid/database/Cursor;"))
      (java-return v)))
  (:method "newView"
      "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
      (context cursor parent) (:public :abstract))
  (:method "newDropDownView"
      "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
      (context cursor parent) (:public)
    (java-return (dex-invoke-virtual this :self "newView"
                   "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
                   context cursor parent)))
  (:method "bindView" "(Landroid/view/View;Landroid/content/Context;Landroid/database/Cursor;)V"
      (view context cursor) (:public :abstract))
  (:method "changeCursor" "(Landroid/database/Cursor;)V" (cursor) (:public)
    (let ((old (dex-invoke-virtual this :self "swapCursor"
                 "(Landroid/database/Cursor;)Landroid/database/Cursor;" cursor)))
      (when (dex-if-nez old) (dex-invoke-interface old "Landroid/database/Cursor;" "close" "()V"))))
  (:method "swapCursor" "(Landroid/database/Cursor;)Landroid/database/Cursor;" (new-cursor) (:public)
    (when (dex-if-eq new-cursor (java-field "mCursor" "Landroid/database/Cursor;")) (java-return 0))
    (let ((old (java-field "mCursor" "Landroid/database/Cursor;")))
      (when (dex-if-nez old) (dex-invoke-direct this :self "unregister" "(Landroid/database/Cursor;)V" old))
      (java-set-field "mCursor" "Landroid/database/Cursor;" new-cursor)
      (if (dex-if-nez new-cursor)
        (progn
          (dex-invoke-direct this :self "register" "(Landroid/database/Cursor;)V" new-cursor)
          (java-set-field "mRowIDColumn" "I"
            (dex-invoke-interface new-cursor "Landroid/database/Cursor;" "getColumnIndexOrThrow"
              "(Ljava/lang/String;)I" (dex-const-string "_id")))
          (java-set-field "mDataValid" "Z" 1)
          (dex-invoke-virtual this :self "notifyDataSetChanged" "()V"))
        (progn
          (java-set-field "mRowIDColumn" "I" -1)
          (java-set-field "mDataValid" "Z" 0)
          (dex-invoke-virtual this :self "notifyDataSetInvalidated" "()V")))
      (java-return old)))
  (:method "convertToString" "(Landroid/database/Cursor;)Ljava/lang/CharSequence;" (cursor) (:public)
    (java-return (if (dex-if-eqz cursor)
                   (dex-const-string "")
                   (dex-invoke-interface cursor "Landroid/database/Cursor;" "toString" "()Ljava/lang/String;"))))
  (:method "runQueryOnBackgroundThread" "(Ljava/lang/CharSequence;)Landroid/database/Cursor;" (constraint)
      (:public)
    (java-return (if (dex-if-nez (java-field "filterQueryProvider" "Landroid/widget/FilterQueryProvider;"))
                   (dex-invoke-interface
                     (java-field "filterQueryProvider" "Landroid/widget/FilterQueryProvider;")
                     "Landroid/widget/FilterQueryProvider;" "runQuery"
                     "(Ljava/lang/CharSequence;)Landroid/database/Cursor;" constraint)
                   (java-field "mCursor" "Landroid/database/Cursor;"))))
  (:method "getFilter" "()Landroid/widget/Filter;" () (:public)
    (when (dex-if-eqz (java-field "filter" "Landroid/widget/Filter;"))
      (java-set-field "filter" "Landroid/widget/Filter;"
        (java-new "Landroid/widget/CursorAdapter$3;" "(Landroid/widget/CursorAdapter;)V" this)))
    (java-return (java-field "filter" "Landroid/widget/Filter;")))
  (:method "getFilterQueryProvider" "()Landroid/widget/FilterQueryProvider;" () (:public)
    (java-return (java-field "filterQueryProvider" "Landroid/widget/FilterQueryProvider;")))
  (:method "setFilterQueryProvider" "(Landroid/widget/FilterQueryProvider;)V" (filter-query-provider)
      (:public)
    (java-set-field "filterQueryProvider" "Landroid/widget/FilterQueryProvider;" filter-query-provider))
  (:method "onContentChanged" "()V" () (:protected)
    (when (and
            (and
              (dex-if-nez (java-field "mAutoRequery" "Z"))
              (dex-if-nez (java-field "mCursor" "Landroid/database/Cursor;")))
            (not (dex-if-nez (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;")
                               "Landroid/database/Cursor;" "isClosed" "()Z"))))
      (java-set-field "mDataValid" "Z"
        (dex-invoke-interface (java-field "mCursor" "Landroid/database/Cursor;") "Landroid/database/Cursor;"
          "requery" "()Z")))))
(java-class "Landroid/widget/CursorAdapter$1;"
  (:super "Landroid/database/ContentObserver;" :source "android/widget/CursorAdapter.java")
  (:field "this$0" "Landroid/widget/CursorAdapter;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/CursorAdapter;Landroid/os/Handler;)V" (%outer handler) (:constructor)
    (java-set-field "this$0" "Landroid/widget/CursorAdapter;" %outer)
    (dex-invoke-direct this "Landroid/database/ContentObserver;" "<init>" "(Landroid/os/Handler;)V" handler))
  (:method "deliverSelfNotifications" "()Z" () (:public) (java-return 1))
  (:method "onChange" "(Z)V" (self-change) (:public)
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/CursorAdapter;")
      "Landroid/widget/CursorAdapter;" "onContentChanged" "()V")))
(java-class "Landroid/widget/CursorAdapter$2;"
  (:super "Landroid/database/DataSetObserver;" :source "android/widget/CursorAdapter.java")
  (:field "this$0" "Landroid/widget/CursorAdapter;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/CursorAdapter;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/CursorAdapter;" %outer)
    (dex-invoke-direct this "Landroid/database/DataSetObserver;" "<init>" "()V"))
  (:method "onChanged" "()V" () (:public)
    (let* ((%object-1 (java-field "this$0" "Landroid/widget/CursorAdapter;")))
      (dex-iput-boolean %object-1 "Landroid/widget/CursorAdapter;" "mDataValid" "Z" 1))
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/CursorAdapter;")
      "Landroid/widget/CursorAdapter;" "notifyDataSetChanged" "()V"))
  (:method "onInvalidated" "()V" () (:public)
    (let* ((%object-1 (java-field "this$0" "Landroid/widget/CursorAdapter;")))
      (dex-iput-boolean %object-1 "Landroid/widget/CursorAdapter;" "mDataValid" "Z" 0))
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/CursorAdapter;")
      "Landroid/widget/CursorAdapter;" "notifyDataSetInvalidated" "()V")))
(java-class "Landroid/widget/CursorAdapter$3;"
  (:super "Landroid/widget/Filter;" :source "android/widget/CursorAdapter.java")
  (:field "this$0" "Landroid/widget/CursorAdapter;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/CursorAdapter;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/CursorAdapter;" %outer)
    (dex-invoke-direct this "Landroid/widget/Filter;" "<init>" "()V"))
  (:method "convertResultToString" "(Ljava/lang/Object;)Ljava/lang/CharSequence;" (result-value) (:public)
    (java-return (dex-invoke-virtual (java-field "this$0" "Landroid/widget/CursorAdapter;")
                   "Landroid/widget/CursorAdapter;" "convertToString"
                   "(Landroid/database/Cursor;)Ljava/lang/CharSequence;"
                   (dex-check-cast "Landroid/database/Cursor;" result-value))))
  (:method "performFiltering" "(Ljava/lang/CharSequence;)Landroid/widget/Filter$FilterResults;" (constraint)
      (:protected)
    (let ((c (dex-invoke-virtual (java-field "this$0" "Landroid/widget/CursorAdapter;")
               "Landroid/widget/CursorAdapter;" "runQueryOnBackgroundThread"
               "(Ljava/lang/CharSequence;)Landroid/database/Cursor;" constraint)))
      (let ((r (java-new "Landroid/widget/Filter$FilterResults;" "()V")))
        (when (dex-if-nez c)
          (progn
            (dex-iput r "Landroid/widget/Filter$FilterResults;" "count" "I"
              (dex-invoke-interface c "Landroid/database/Cursor;" "getCount" "()I"))
            (dex-iput-object r "Landroid/widget/Filter$FilterResults;" "values" "Ljava/lang/Object;" c)))
        (java-return r))))
  (:method "publishResults" "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterResults;)V"
      (constraint results) (:protected)
    (when (and
            (dex-if-nez (dex-iget-object results "Landroid/widget/Filter$FilterResults;" "values"
                          "Ljava/lang/Object;"))
            (dex-if-ne
              (dex-iget-object results "Landroid/widget/Filter$FilterResults;" "values" "Ljava/lang/Object;")
              (dex-iget-object (java-field "this$0" "Landroid/widget/CursorAdapter;")
                "Landroid/widget/CursorAdapter;" "mCursor" "Landroid/database/Cursor;")))
      (dex-invoke-virtual (java-field "this$0" "Landroid/widget/CursorAdapter;")
        "Landroid/widget/CursorAdapter;" "changeCursor" "(Landroid/database/Cursor;)V"
        (dex-check-cast "Landroid/database/Cursor;"
          (dex-iget-object results "Landroid/widget/Filter$FilterResults;" "values" "Ljava/lang/Object;"))))))
(java-class "Landroid/widget/DatePicker;"
  (:super "Landroid/widget/FrameLayout;" :access (:public) :source "android/widget/DatePicker.java")
  (:field "year" "I" (:private))
  (:field "month" "I" (:private))
  (:field "day" "I" (:private))
  (:field "minDate" "J" (:private))
  (:field "maxDate" "J" (:private))
  (:field "firstDayOfWeek" "I" (:private))
  (:field "calendarShown" "Z" (:private))
  (:field "spinnersShown" "Z" (:private))
  (:field "listener" "Landroid/widget/DatePicker$OnDateChangedListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "minDate" "J" (dex-sget-wide "Ljava/lang/Long;" "MIN_VALUE" "J"))
    (java-set-field "maxDate" "J" (dex-sget-wide "Ljava/lang/Long;" "MAX_VALUE" "J"))
    (java-set-field "firstDayOfWeek" "I"
      (dex-invoke-virtual (dex-invoke-static "Ljava/util/Calendar;" "getInstance" "()Ljava/util/Calendar;")
        "Ljava/util/Calendar;" "getFirstDayOfWeek" "()I"))
    (java-set-field "calendarShown" "Z" 1)
    (java-set-field "spinnersShown" "Z" 1)
    (let ((c (dex-invoke-static "Ljava/util/Calendar;" "getInstance" "()Ljava/util/Calendar;")))
      (java-set-field "year" "I"
        (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I" (dex-sget "Ljava/util/Calendar;" "YEAR" "I")))
      (java-set-field "month" "I"
        (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
          (dex-sget "Ljava/util/Calendar;" "MONTH" "I")))
      (java-set-field "day" "I"
        (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
          (dex-sget "Ljava/util/Calendar;" "DAY_OF_MONTH" "I")))))
  (:method "init" "(IIILandroid/widget/DatePicker$OnDateChangedListener;)V"
      (year month-of-year day-of-month on-date-changed-listener) (:public)
    (dex-invoke-direct this :self "set" "(III)Z" year month-of-year day-of-month)
    (java-set-field "listener" "Landroid/widget/DatePicker$OnDateChangedListener;" on-date-changed-listener))
  (:method "setOnDateChangedListener" "(Landroid/widget/DatePicker$OnDateChangedListener;)V"
      (on-date-changed-listener) (:public)
    (java-set-field "listener" "Landroid/widget/DatePicker$OnDateChangedListener;" on-date-changed-listener))
  (:method "updateDate" "(III)V" (year month day-of-month) (:public)
    (when (and
            (dex-if-nez (dex-invoke-direct this :self "set" "(III)Z" year month day-of-month))
            (dex-if-nez (java-field "listener" "Landroid/widget/DatePicker$OnDateChangedListener;")))
      (dex-invoke-interface (java-field "listener" "Landroid/widget/DatePicker$OnDateChangedListener;")
        "Landroid/widget/DatePicker$OnDateChangedListener;" "onDateChanged"
        "(Landroid/widget/DatePicker;III)V" this (java-field "year" "I") (java-field "month" "I")
        (java-field "day" "I"))))
  (:method "set" "(III)Z" (y m d) (:private)
    (let ((c (dex-invoke-static "Ljava/util/Calendar;" "getInstance" "()Ljava/util/Calendar;")))
      (dex-invoke-virtual c "Ljava/util/Calendar;" "clear" "()V")
      (dex-invoke-virtual c "Ljava/util/Calendar;" "set" "(III)V" y m d)
      (let ((t% (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" (java-field "minDate" "J")
                  (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J" (java-field "maxDate" "J")
                    (dex-invoke-virtual c "Ljava/util/Calendar;" "getTimeInMillis" "()J")))))
        (dex-invoke-virtual c "Ljava/util/Calendar;" "setTimeInMillis" "(J)V" t%)
        (let ((ny (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
                    (dex-sget "Ljava/util/Calendar;" "YEAR" "I"))))
          (let ((nm (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
                      (dex-sget "Ljava/util/Calendar;" "MONTH" "I"))))
            (let ((nd (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
                        (dex-sget "Ljava/util/Calendar;" "DAY_OF_MONTH" "I"))))
              (when (and
                      (and (dex-if-eq ny (java-field "year" "I")) (dex-if-eq nm (java-field "month" "I")))
                      (dex-if-eq nd (java-field "day" "I")))
                (java-return 0))
              (java-set-field "year" "I" ny)
              (java-set-field "month" "I" nm)
              (java-set-field "day" "I" nd)
              (java-return 1)))))))
  (:method "getYear" "()I" () (:public) (java-return (java-field "year" "I")))
  (:method "getMonth" "()I" () (:public) (java-return (java-field "month" "I")))
  (:method "getDayOfMonth" "()I" () (:public) (java-return (java-field "day" "I")))
  (:method "getMinDate" "()J" () (:public)
    (java-return (if (dex-if-eqz (dex-cmp-long (java-field "minDate" "J")
                                   (dex-sget-wide "Ljava/lang/Long;" "MIN_VALUE" "J")))
                   (dex-invoke-virtual (java-new "Ljava/util/GregorianCalendar;" "(III)V" 1900 0 1)
                     "Ljava/util/GregorianCalendar;" "getTimeInMillis" "()J")
                   (java-field "minDate" "J"))))
  (:method "setMinDate" "(J)V" (min-date) (:public)
    (java-set-field "minDate" "J" min-date)
    (dex-invoke-direct this :self "set" "(III)Z" (java-field "year" "I") (java-field "month" "I")
      (java-field "day" "I")))
  (:method "getMaxDate" "()J" () (:public)
    (java-return (if (dex-if-eqz (dex-cmp-long (java-field "maxDate" "J")
                                   (dex-sget-wide "Ljava/lang/Long;" "MAX_VALUE" "J")))
                   (dex-invoke-virtual (java-new "Ljava/util/GregorianCalendar;" "(III)V" 2100 11 31)
                     "Ljava/util/GregorianCalendar;" "getTimeInMillis" "()J")
                   (java-field "maxDate" "J"))))
  (:method "setMaxDate" "(J)V" (max-date) (:public)
    (java-set-field "maxDate" "J" max-date)
    (dex-invoke-direct this :self "set" "(III)Z" (java-field "year" "I") (java-field "month" "I")
      (java-field "day" "I")))
  (:method "setFirstDayOfWeek" "(I)V" (first-day-of-week) (:public)
    (when (or
            (dex-if-lt first-day-of-week (dex-sget "Ljava/util/Calendar;" "SUNDAY" "I"))
            (dex-if-gt first-day-of-week (dex-sget "Ljava/util/Calendar;" "SATURDAY" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "firstDayOfWeek must be between 1 and 7"))))
    (java-set-field "firstDayOfWeek" "I" first-day-of-week))
  (:method "getFirstDayOfWeek" "()I" () (:public) (java-return (java-field "firstDayOfWeek" "I")))
  (:method "getCalendarViewShown" "()Z" () (:public) (java-return (java-field "calendarShown" "Z")))
  (:method "setCalendarViewShown" "(Z)V" (shown) (:public) (java-set-field "calendarShown" "Z" shown))
  (:method "getSpinnersShown" "()Z" () (:public) (java-return (java-field "spinnersShown" "Z")))
  (:method "setSpinnersShown" "(Z)V" (shown) (:public) (java-set-field "spinnersShown" "Z" shown))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/DatePicker$OnDateChangedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/DatePicker.java" :outer "Landroid/widget/DatePicker;")
  (:method "onDateChanged" "(Landroid/widget/DatePicker;III)V" (view year month-of-year day-of-month)
      (:public :abstract)))
(java-class "Landroid/widget/EdgeEffect;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/EdgeEffect.java")
  (:field "TYPE_GLOW" "I" (:public :static :final) 0)
  (:field "TYPE_STRETCH" "I" (:public :static :final) 1)
  (:field "DEFAULT_BLEND_MODE" "Landroid/graphics/BlendMode;" (:public :static :final))
  (:field "distance" "F" (:private))
  (:field "velocity" "F" (:private))
  (:field "width" "I" (:private))
  (:field "height" "I" (:private))
  (:field "color" "I" (:private))
  (:field "type" "I" (:private))
  (:field "releaseTime" "J" (:private))
  (:field "blendMode" "Landroid/graphics/BlendMode;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "color" "I" 872415231)
    (java-set-field "type" "I" (dex-sget :self "TYPE_STRETCH" "I"))
    (java-set-field "releaseTime" "J" (dex-int-to-long -1))
    (java-set-field "blendMode" "Landroid/graphics/BlendMode;"
      (dex-sget-object :self "DEFAULT_BLEND_MODE" "Landroid/graphics/BlendMode;")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "color" "I" 872415231)
    (java-set-field "type" "I" (dex-sget :self "TYPE_STRETCH" "I"))
    (java-set-field "releaseTime" "J" (dex-int-to-long -1))
    (java-set-field "blendMode" "Landroid/graphics/BlendMode;"
      (dex-sget-object :self "DEFAULT_BLEND_MODE" "Landroid/graphics/BlendMode;")))
  (:method "setSize" "(II)V" (width height) (:public)
    (java-set-field "width" "I" width)
    (java-set-field "height" "I" height))
  (:method "setType" "(I)V" (type) (:public) (java-set-field "type" "I" type))
  (:method "getType" "()I" () (:public) (java-return (java-field "type" "I")))
  (:method "isFinished" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-eqz (dex-cmpl-float (java-field "distance" "F") (dex-int-to-float 0)))
                        (dex-if-ltz (dex-cmp-long (java-field "releaseTime" "J") (dex-int-to-long 0)))))))
  (:method "finish" "()V" () (:public)
    (java-set-field "distance" "F" (dex-int-to-float 0))
    (java-set-field "releaseTime" "J" (dex-int-to-long -1)))
  (:method "onPull" "(F)V" (delta-distance) (:public)
    (dex-invoke-virtual this :self "onPullDistance" "(FF)F" delta-distance (dex-const-float #x3F000000)))
  (:method "onPull" "(FF)V" (delta-distance displacement) (:public)
    (dex-invoke-virtual this :self "onPullDistance" "(FF)F" delta-distance displacement))
  (:method "onPullDistance" "(FF)F" (delta-distance displacement) (:public)
    (let ((before (java-field "distance" "F")))
      (java-set-field "distance" "F"
        (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
          (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F" (dex-int-to-float 1)
            (dex-add-float (java-field "distance" "F") delta-distance))))
      (java-set-field "releaseTime" "J" (dex-int-to-long -1))
      (java-return (dex-sub-float (java-field "distance" "F") before))))
  (:method "getDistance" "()F" () (:public)
    (when (dex-if-gez (dex-cmp-long (java-field "releaseTime" "J") (dex-int-to-long 0)))
      (let ((t% (dex-div-float
                  (dex-long-to-float (dex-sub-long
                                       (dex-invoke-static "Landroid/view/animation/AnimationUtils;"
                                         "currentAnimationTimeMillis" "()J") (java-field "releaseTime" "J")))
                  (dex-const-float #x43960000))))
        (if (dex-if-gez (dex-cmpl-float t% (dex-int-to-float 1)))
          (progn
            (java-set-field "distance" "F" (dex-int-to-float 0))
            (java-set-field "releaseTime" "J" (dex-int-to-long -1)))
          (java-return (dex-mul-float
                         (dex-mul-float (java-field "distance" "F") (dex-sub-float (dex-int-to-float 1) t%))
                         (dex-sub-float (dex-int-to-float 1) t%))))))
    (java-return (java-field "distance" "F")))
  (:method "onRelease" "()V" () (:public)
    (when (and
            (dex-if-gtz (dex-cmpl-float (java-field "distance" "F") (dex-int-to-float 0)))
            (dex-if-ltz (dex-cmp-long (java-field "releaseTime" "J") (dex-int-to-long 0))))
      (java-set-field "releaseTime" "J"
        (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J"))))
  (:method "onAbsorb" "(I)V" (velocity) (:public) (java-set-field "velocity" "F" (dex-int-to-float velocity)))
  (:method "setColor" "(I)V" (color) (:public) (java-set-field "color" "I" color))
  (:method "getColor" "()I" () (:public) (java-return (java-field "color" "I")))
  (:method "setBlendMode" "(Landroid/graphics/BlendMode;)V" (blendmode) (:public)
    (java-set-field "blendMode" "Landroid/graphics/BlendMode;" blendmode))
  (:method "getBlendMode" "()Landroid/graphics/BlendMode;" () (:public)
    (java-return (java-field "blendMode" "Landroid/graphics/BlendMode;")))
  (:method "getMaxHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "draw" "(Landroid/graphics/Canvas;)Z" (canvas) (:public)
    (let ((animating (b2i (dex-if-gez (dex-cmp-long (java-field "releaseTime" "J") (dex-int-to-long 0))))))
      (dex-invoke-virtual this :self "getDistance" "()F")
      (java-return animating)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "DEFAULT_BLEND_MODE" "Landroid/graphics/BlendMode;"
      (dex-sget-object "Landroid/graphics/BlendMode;" "SRC_ATOP" "Landroid/graphics/BlendMode;"))))
(java-class "Landroid/widget/EditText;"
  (:super "Landroid/widget/TextView;" :access (:public) :source "android/widget/EditText.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/TextView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setFocusableInTouchMode" "(Z)V" 1)
    (dex-invoke-virtual this :self "setClickable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setLongClickable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setRawInputType" "(I)V"
      (dex-sget "Landroid/text/InputType;" "TYPE_CLASS_TEXT" "I"))
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V" (dex-const-string "")))
  (:method "getFreezesText" "()Z" () (:public) (java-return 1))
  (:method "getDefaultEditable" "()Z" () (:protected) (java-return 1))
  (:method "getText" "()Landroid/text/Editable;" () (:public)
    :form
    (let ((e 0))
      (block method
        (let ((text (dex-invoke-super this "Landroid/widget/TextView;" "getText" "()Ljava/lang/CharSequence;")))
          (when (java-instance e "Landroid/text/Editable;" text) (java-return e))
          (dex-invoke-super this "Landroid/widget/TextView;" "setText"
            "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" text
            (dex-sget-object "Landroid/widget/TextView$BufferType;" "EDITABLE"
              "Landroid/widget/TextView$BufferType;"))
          (java-return (dex-check-cast "Landroid/text/Editable;"
                         (dex-invoke-super this "Landroid/widget/TextView;" "getText"
                           "()Ljava/lang/CharSequence;")))))))
  (:method "setText" "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" (text type) (:public)
    (dex-invoke-super this "Landroid/widget/TextView;" "setText"
      "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" text
      (dex-sget-object "Landroid/widget/TextView$BufferType;" "EDITABLE"
        "Landroid/widget/TextView$BufferType;")))
  (:method "setSelection" "(II)V" (start stop) (:public)
    (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;II)V"
      (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;") start stop))
  (:method "setSelection" "(I)V" (index) (:public)
    (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;I)V"
      (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;") index))
  (:method "selectAll" "()V" () (:public)
    (let ((e (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")))
      (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;II)V" e 0
        (dex-invoke-interface e "Landroid/text/Editable;" "length" "()I"))))
  (:method "extendSelection" "(I)V" (index) (:public)
    (let ((e (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")))
      (let ((start (dex-invoke-static "Landroid/text/Selection;" "getSelectionStart"
                     "(Ljava/lang/CharSequence;)I" e)))
        (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;II)V" e
          (if (dex-if-ltz start) index start) index))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/ExpandableListView;"
  (:super "Landroid/widget/ListView;" :access (:public) :source "android/widget/ExpandableListView.java")
  (:field "PACKED_POSITION_TYPE_GROUP" "I" (:public :static :final) 0)
  (:field "PACKED_POSITION_TYPE_CHILD" "I" (:public :static :final) 1)
  (:field "PACKED_POSITION_TYPE_NULL" "I" (:public :static :final) 2)
  (:field "PACKED_POSITION_VALUE_NULL" "J" (:public :static :final) 4294967295)
  (:field "CHILD_INDICATOR_INHERIT" "I" (:public :static :final) -1)
  (:field "TYPE_MASK" "J" (:private :static :final) -9223372036854775808)
  (:field "GROUP_MASK" "J" (:private :static :final) 9223372032559808512)
  (:field "CHILD_MASK" "J" (:private :static :final) 4294967295)
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ListView;" "<init>" "(Landroid/content/Context;)V" context))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ListView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ListView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ListView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "getPackedPositionType" "(J)I" (packed-position) (:public :static)
    (when (dex-if-eqz (dex-cmp-long packed-position (dex-sget-wide :self "PACKED_POSITION_VALUE_NULL" "J")))
      (java-return (dex-sget :self "PACKED_POSITION_TYPE_NULL" "I")))
    (java-return (if (dex-if-nez (dex-cmp-long
                                   (dex-and-long packed-position (dex-sget-wide :self "TYPE_MASK" "J"))
                                   (dex-int-to-long 0)))
                   (dex-sget :self "PACKED_POSITION_TYPE_CHILD" "I")
                   (dex-sget :self "PACKED_POSITION_TYPE_GROUP" "I"))))
  (:method "getPackedPositionGroup" "(J)I" (packed-position) (:public :static)
    (when (dex-if-eqz (dex-cmp-long packed-position (dex-sget-wide :self "PACKED_POSITION_VALUE_NULL" "J")))
      (java-return -1))
    (java-return (dex-long-to-int (dex-ushr-long
                                    (dex-and-long packed-position (dex-sget-wide :self "GROUP_MASK" "J")) 32))))
  (:method "getPackedPositionChild" "(J)I" (packed-position) (:public :static)
    (when (or
            (dex-if-eqz (dex-cmp-long packed-position (dex-sget-wide :self "PACKED_POSITION_VALUE_NULL" "J")))
            (dex-if-eqz (dex-cmp-long (dex-and-long packed-position (dex-sget-wide :self "TYPE_MASK" "J"))
                          (dex-int-to-long 0))))
      (java-return -1))
    (java-return (dex-long-to-int (dex-and-long packed-position (dex-sget-wide :self "CHILD_MASK" "J")))))
  (:method "getPackedPositionForChild" "(II)J" (group-position child-position) (:public :static)
    (java-return (dex-or-long
                   (dex-or-long (dex-sget-wide :self "TYPE_MASK" "J")
                     (dex-shl-long (dex-and-long (dex-int-to-long group-position) 2147483647) 32))
                   (dex-and-long (dex-int-to-long child-position) (dex-sget-wide :self "CHILD_MASK" "J")))))
  (:method "getPackedPositionForGroup" "(I)J" (group-position) (:public :static)
    (java-return (dex-shl-long (dex-and-long (dex-int-to-long group-position) 2147483647) 32)))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/Filter;"
  (:super "Ljava/lang/Object;" :access (:public :abstract) :source "android/widget/Filter.java")
  (:field "lock" "Ljava/lang/Object;" (:private :final))
  (:field "generation" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "lock" "Ljava/lang/Object;" (java-new "Ljava/lang/Object;" "()V")))
  (:method "filter" "(Ljava/lang/CharSequence;)V" (constraint) (:public :final)
    (dex-invoke-virtual this :self "filter"
      "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterListener;)V" constraint 0))
  (:method "filter" "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterListener;)V" (constraint listener)
      (:public :final)
    (let ((looper (dex-invoke-static "Landroid/os/Looper;" "myLooper" "()Landroid/os/Looper;")))
      (let ((handler (java-new "Landroid/os/Handler;" "(Landroid/os/Looper;)V"
                       (if (dex-if-nez looper)
                         looper
                         (dex-invoke-static "Landroid/os/Looper;" "getMainLooper" "()Landroid/os/Looper;")))))
        (let ((id 0))
          (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
            (dex-monitor-enter %monitor-1)
            (unwind-protect
              (setq id (let* ((%old-2 (java-field "generation" "I")) (%new-3 (dex-add-int %old-2 1)))
                         (java-set-field "generation" "I" %new-3)
                         %new-3))
              (dex-monitor-exit %monitor-1)))
          (let ((t% (java-new "Ljava/lang/Thread;" "(Ljava/lang/Runnable;Ljava/lang/String;)V"
                      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
                        (:invoke-direct :self "lambda$filter$0"
                          "(Ljava/lang/CharSequence;Landroid/os/Handler;ILandroid/widget/Filter$FilterListener;)V")
                        this constraint handler id listener) (dex-const-string "Filter"))))
            (dex-invoke-virtual t% "Ljava/lang/Thread;" "setDaemon" "(Z)V" 1)
            (dex-invoke-virtual t% "Ljava/lang/Thread;" "start" "()V"))))))
  (:method "performFiltering" "(Ljava/lang/CharSequence;)Landroid/widget/Filter$FilterResults;" (constraint)
      (:protected :abstract))
  (:method "publishResults" "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterResults;)V"
      (constraint results) (:protected :abstract))
  (:method "convertResultToString" "(Ljava/lang/Object;)Ljava/lang/CharSequence;" (result-value) (:public)
    (java-return (if (dex-if-eqz result-value)
                   (dex-const-string "")
                   (dex-invoke-virtual result-value "Ljava/lang/Object;" "toString" "()Ljava/lang/String;"))))
  (:method "lambda$static$1"
      "(ILjava/lang/CharSequence;Landroid/widget/Filter$FilterResults;Landroid/widget/Filter$FilterListener;)V"
      (id constraint r listener) (:private :synthetic)
    (let ((%monitor-1 (java-field "lock" "Ljava/lang/Object;")))
      (dex-monitor-enter %monitor-1)
      (unwind-protect
        (when (dex-if-ne id (java-field "generation" "I")) (java-return))
        (dex-monitor-exit %monitor-1)))
    (dex-invoke-virtual this :self "publishResults"
      "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterResults;)V" constraint r)
    (when (dex-if-nez listener)
      (dex-invoke-interface listener "Landroid/widget/Filter$FilterListener;" "onFilterComplete" "(I)V"
        (if (dex-if-nez r) (dex-iget r "Landroid/widget/Filter$FilterResults;" "count" "I") -1))))
  (:method "lambda$filter$0"
      "(Ljava/lang/CharSequence;Landroid/os/Handler;ILandroid/widget/Filter$FilterListener;)V"
      (constraint handler id listener) (:private :synthetic)
    (let ((results 0))
      (dex-try
        (setq results (dex-invoke-virtual this :self "performFiltering"
                        "(Ljava/lang/CharSequence;)Landroid/widget/Filter$FilterResults;" constraint))
        (:catch ("Ljava/lang/RuntimeException;") e
          (dex-invoke-static "Landroid/util/Log;" "w"
            "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-const-string "Filter")
            (dex-const-string "An exception occurred during performFiltering()!") e)
          (setq results 0)))
      (let ((r results))
        (dex-invoke-virtual handler "Landroid/os/Handler;" "post" "(Ljava/lang/Runnable;)Z"
          (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V"
            (:invoke-direct :self "lambda$static$1"
              "(ILjava/lang/CharSequence;Landroid/widget/Filter$FilterResults;Landroid/widget/Filter$FilterListener;)V")
            this id constraint r listener))))))
(java-class "Landroid/widget/Filter$FilterResults;"
  (:super "Ljava/lang/Object;" :access (:public :static) :source "android/widget/Filter.java"
    :outer "Landroid/widget/Filter;")
  (:field "values" "Ljava/lang/Object;" (:public))
  (:field "count" "I" (:public))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/widget/Filter$FilterListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/Filter.java" :outer "Landroid/widget/Filter;")
  (:method "onFilterComplete" "(I)V" (count) (:public :abstract)))
(java-class "Landroid/widget/FilterQueryProvider;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface)
    :source "android/widget/FilterQueryProvider.java")
  (:method "runQuery" "(Ljava/lang/CharSequence;)Landroid/database/Cursor;" (constraint) (:public :abstract)))
(java-class "Landroid/widget/Filterable;"
  (:super "Ljava/lang/Object;" :access (:public :abstract :interface) :source "android/widget/Filterable.java")
  (:method "getFilter" "()Landroid/widget/Filter;" () (:public :abstract)))
(java-class "Landroid/widget/FrameLayout;"
  (:super "Landroid/view/ViewGroup;" :access (:public) :source "android/widget/FrameLayout.java")
  (:field "measureAllChildren" "Z" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>" "(Landroid/content/Context;)V" context))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "setMeasureAllChildren" "(Z)V" (measure-all) (:public)
    (java-set-field "measureAllChildren" "Z" measure-all))
  (:method "getMeasureAllChildren" "()Z" () (:public) (java-return (java-field "measureAllChildren" "Z")))
  (:method "setForegroundGravity" "(I)V" (foreground-gravity) (:public))
  (:method "generateDefaultLayoutParams" "()Landroid/widget/FrameLayout$LayoutParams;" () (:protected)
    (java-return (java-new "Landroid/widget/FrameLayout$LayoutParams;" "(II)V"
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))))
  (:method "checkLayoutParams" "(Landroid/view/ViewGroup$LayoutParams;)Z" (p) (:protected)
    (java-return (b2i (dex-if-nez (dex-instance-of p "Landroid/widget/FrameLayout$LayoutParams;")))))
  (:method "generateLayoutParams"
      "(Landroid/view/ViewGroup$LayoutParams;)Landroid/view/ViewGroup$LayoutParams;" (lp) (:protected)
    :form
    (let ((l 0) (m 0))
      (block method
        (when (java-instance l "Landroid/widget/FrameLayout$LayoutParams;" lp)
          (java-return (java-new "Landroid/widget/FrameLayout$LayoutParams;"
                         "(Landroid/widget/FrameLayout$LayoutParams;)V" l)))
        (when (java-instance m "Landroid/view/ViewGroup$MarginLayoutParams;" lp)
          (java-return (java-new "Landroid/widget/FrameLayout$LayoutParams;"
                         "(Landroid/view/ViewGroup$MarginLayoutParams;)V" m)))
        (java-return (java-new "Landroid/widget/FrameLayout$LayoutParams;"
                       "(Landroid/view/ViewGroup$LayoutParams;)V" lp)))))
  (:method "generateLayoutParams" "(Landroid/util/AttributeSet;)Landroid/widget/FrameLayout$LayoutParams;"
      (attrs) (:public)
    (java-return (java-new "Landroid/widget/FrameLayout$LayoutParams;"
                   "(Landroid/content/Context;Landroid/util/AttributeSet;)V"
                   (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;") attrs)))
  (:method "shouldDelayChildPressedState" "()Z" () (:public) (java-return 0))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((count (dex-invoke-virtual this :self "getChildCount" "()I")))
      (let ((max-width 0))
        (let ((max-height 0))
          (let ((state 0))
            (let* ((i 0))
              (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
                (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
                  (when (and
                          (not (dex-if-nez (java-field "measureAllChildren" "Z")))
                          (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                            (dex-sget "Landroid/view/View;" "GONE" "I")))
                    (return-from continue))
                  (dex-invoke-virtual this :self "measureChildWithMargins" "(Landroid/view/View;IIII)V" c
                    width-measure-spec 0 height-measure-spec 0)
                  (let ((lp (dex-check-cast "Landroid/widget/FrameLayout$LayoutParams;"
                              (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                                "()Landroid/view/ViewGroup$LayoutParams;"))))
                    (setq max-width (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-width
                                      (dex-add-int
                                        (dex-add-int
                                          (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")
                                          (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                            "leftMargin" "I")) (dex-iget lp
                                                                 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                 "rightMargin" "I"))))
                    (setq max-height (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-height
                                       (dex-add-int
                                         (dex-add-int
                                           (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight"
                                             "()I") (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                      "topMargin" "I"))
                                         (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                           "bottomMargin" "I"))))
                    (setq state (dex-invoke-static "Landroid/view/View;" "combineMeasuredStates" "(II)I" state
                                  (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredState" "()I")))))))
            (setq max-width (dex-add-int max-width (dex-add-int
                                                     (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                                                     (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
            (setq max-height (dex-add-int max-height (dex-add-int
                                                       (dex-invoke-virtual this :self "getPaddingTop" "()I")
                                                       (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
            (setq max-width (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-width
                              (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")))
            (setq max-height (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-height
                               (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
            (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
              (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" max-width
                width-measure-spec state)
              (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" max-height
                height-measure-spec (dex-shl-int state (dex-sget "Landroid/view/View;"
                                                         "MEASURED_HEIGHT_STATE_SHIFT" "I"))))
            (let* ((i-2 0))
              (java-loop ((dex-if-lt i-2 count) (setq i-2 (dex-add-int i-2 1)))
                (let ((c-2 (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i-2)))
                  (when (dex-if-eq (dex-invoke-virtual c-2 "Landroid/view/View;" "getVisibility" "()I")
                          (dex-sget "Landroid/view/View;" "GONE" "I"))
                    (return-from continue))
                  (let ((lp-2 (dex-check-cast "Landroid/widget/FrameLayout$LayoutParams;"
                                (dex-invoke-virtual c-2 "Landroid/view/View;" "getLayoutParams"
                                  "()Landroid/view/ViewGroup$LayoutParams;"))))
                    (when (and
                            (dex-if-ne (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "width" "I")
                              (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))
                            (dex-if-ne (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "height" "I")
                              (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")))
                      (return-from continue))
                    (let ((w (if (dex-if-eq
                                   (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "width" "I")
                                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))
                               (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                                 (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                   (dex-sub-int
                                     (dex-sub-int
                                       (dex-sub-int
                                         (dex-sub-int (dex-invoke-virtual this :self "getMeasuredWidth" "()I")
                                           (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                                         (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                                       (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                         "leftMargin" "I")) (dex-iget lp-2
                                                              "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                              "rightMargin" "I")))
                                 (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                               (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I"
                                 width-measure-spec
                                 (dex-add-int
                                   (dex-add-int
                                     (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                                       (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                                     (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin"
                                       "I")) (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                               "rightMargin" "I"))
                                 (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "width" "I")))))
                      (let ((h (if (dex-if-eq
                                     (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "height" "I")
                                     (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))
                                 (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec"
                                   "(II)I"
                                   (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                     (dex-sub-int
                                       (dex-sub-int
                                         (dex-sub-int
                                           (dex-sub-int
                                             (dex-invoke-virtual this :self "getMeasuredHeight" "()I")
                                             (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                                           (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                                         (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                           "topMargin" "I")) (dex-iget lp-2
                                                               "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                               "bottomMargin" "I")))
                                   (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                                 (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I"
                                   height-measure-spec
                                   (dex-add-int
                                     (dex-add-int
                                       (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                                         (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                                       (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                         "topMargin" "I")) (dex-iget lp-2
                                                             "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                             "bottomMargin" "I"))
                                   (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "height" "I")))))
                        (dex-invoke-virtual c-2 "Landroid/view/View;" "measure" "(II)V" w h))))))))))))
  (:method "onLayout" "(ZIIII)V" (changed left top right bottom) (:protected)
    (let ((parent-left (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
      (let ((parent-right (dex-sub-int (dex-sub-int right left)
                            (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
        (let ((parent-top (dex-invoke-virtual this :self "getPaddingTop" "()I")))
          (let ((parent-bottom (dex-sub-int (dex-sub-int bottom top)
                                 (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
            (let* ((i 0))
              (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                          (setq i (dex-add-int i 1)))
                (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
                  (when (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                          (dex-sget "Landroid/view/View;" "GONE" "I"))
                    (return-from continue))
                  (let ((lp (dex-check-cast "Landroid/widget/FrameLayout$LayoutParams;"
                              (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                                "()Landroid/view/ViewGroup$LayoutParams;"))))
                    (let ((w (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")))
                      (let ((h (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I")))
                        (let ((gravity (if (dex-if-eq
                                             (dex-iget lp "Landroid/widget/FrameLayout$LayoutParams;"
                                               "gravity" "I") -1)
                                         (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
                                           (dex-sget "Landroid/view/Gravity;" "START" "I"))
                                         (dex-iget lp "Landroid/widget/FrameLayout$LayoutParams;" "gravity"
                                           "I"))))
                          (let ((g (dex-invoke-static "Landroid/view/Gravity;" "getAbsoluteGravity" "(II)I"
                                     gravity (dex-invoke-virtual this :self "getLayoutDirection" "()I"))))
                            (let ((x 0))
                              (let ((y 0))
                                (block break-3
                                  (let ((%switch-4 (dex-and-int g (dex-sget "Landroid/view/Gravity;"
                                                                    "HORIZONTAL_GRAVITY_MASK" "I"))))
                                    (tagbody
                                      (dex-sparse-switch %switch-4 ((1) case-5) ((5) case-6) (:default case-7))
                                      case-5
                                      (setq x (dex-sub-int
                                                (dex-add-int
                                                  (dex-add-int parent-left (dex-div-int
                                                                             (dex-sub-int
                                                                               (dex-sub-int parent-right
                                                                                 parent-left) w) 2))
                                                  (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                    "leftMargin" "I")) (dex-iget lp
                                                                         "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                         "rightMargin" "I")))
                                      (return-from break-3)
                                      case-6
                                      (setq x (dex-sub-int (dex-sub-int parent-right w)
                                                (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                  "rightMargin" "I")))
                                      (return-from break-3)
                                      case-7
                                      (setq x (dex-add-int parent-left (dex-iget lp
                                                                         "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                         "leftMargin" "I")))
                                      (return-from break-3))))
                                (block break-8
                                  (let ((%switch-9 (dex-and-int gravity (dex-sget "Landroid/view/Gravity;"
                                                                          "VERTICAL_GRAVITY_MASK" "I"))))
                                    (tagbody
                                      (dex-sparse-switch %switch-9 ((16) case-10) ((80) case-11)
                                        (:default case-12))
                                      case-10
                                      (setq y (dex-sub-int
                                                (dex-add-int
                                                  (dex-add-int parent-top (dex-div-int
                                                                            (dex-sub-int
                                                                              (dex-sub-int parent-bottom
                                                                                parent-top) h) 2))
                                                  (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                    "topMargin" "I")) (dex-iget lp
                                                                        "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                        "bottomMargin" "I")))
                                      (return-from break-8)
                                      case-11
                                      (setq y (dex-sub-int (dex-sub-int parent-bottom h)
                                                (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                  "bottomMargin" "I")))
                                      (return-from break-8)
                                      case-12
                                      (setq y (dex-add-int parent-top (dex-iget lp
                                                                        "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                        "topMargin" "I")))
                                      (return-from break-8))))
                                (dex-invoke-virtual c "Landroid/view/View;" "layout" "(IIII)V" x y
                                  (dex-add-int x w) (dex-add-int y h)))))))))))))))))
  (:method "computeHorizontalScrollRange" "()I" () (:protected)
    (java-return (dex-invoke-virtual this :self "getWidth" "()I")))
  (:method "computeHorizontalScrollOffset" "()I" () (:protected)
    (java-return (dex-invoke-virtual this :self "getScrollX" "()I")))
  (:method "computeHorizontalScrollExtent" "()I" () (:protected)
    (java-return (dex-invoke-virtual this :self "getWidth" "()I")))
  (:method "computeVerticalScrollRange" "()I" () (:protected)
    (java-return (dex-invoke-virtual this :self "getHeight" "()I")))
  (:method "computeVerticalScrollOffset" "()I" () (:protected)
    (java-return (dex-invoke-virtual this :self "getScrollY" "()I")))
  (:method "computeVerticalScrollExtent" "()I" () (:protected)
    (java-return (dex-invoke-virtual this :self "getHeight" "()I")))
  (:method "onFinishInflate" "()V" () (:protected))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/FrameLayout$LayoutParams;"
  (:super "Landroid/view/ViewGroup$MarginLayoutParams;" :access (:public :static)
    :source "android/widget/FrameLayout.java" :outer "Landroid/widget/FrameLayout;")
  (:field "UNSPECIFIED_GRAVITY" "I" (:public :static :final) -1)
  (:field "gravity" "I" (:public))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (c attrs) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" c attrs)
    (java-set-field "gravity" "I" (dex-sget :self "UNSPECIFIED_GRAVITY" "I")))
  (:method "<init>" "(II)V" (width height) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>" "(II)V" width height)
    (java-set-field "gravity" "I" (dex-sget :self "UNSPECIFIED_GRAVITY" "I")))
  (:method "<init>" "(III)V" (width height gravity) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>" "(II)V" width height)
    (java-set-field "gravity" "I" (dex-sget :self "UNSPECIFIED_GRAVITY" "I"))
    (java-set-field "gravity" "I" gravity))
  (:method "<init>" "(Landroid/view/ViewGroup$LayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$LayoutParams;)V" source)
    (java-set-field "gravity" "I" (dex-sget :self "UNSPECIFIED_GRAVITY" "I")))
  (:method "<init>" "(Landroid/view/ViewGroup$MarginLayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$MarginLayoutParams;)V" source)
    (java-set-field "gravity" "I" (dex-sget :self "UNSPECIFIED_GRAVITY" "I")))
  (:method "<init>" "(Landroid/widget/FrameLayout$LayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$MarginLayoutParams;)V" source)
    (java-set-field "gravity" "I" (dex-sget :self "UNSPECIFIED_GRAVITY" "I"))
    (java-set-field "gravity" "I" (dex-iget source :self "gravity" "I"))))
(java-class "Landroid/widget/HeaderViewListAdapter;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/widget/WrapperListAdapter;" "Landroid/widget/Filterable;") :access (:public)
    :source "android/widget/HeaderViewListAdapter.java")
  (:field "adapter" "Landroid/widget/ListAdapter;" (:private :final))
  (:field "headers" "Ljava/util/ArrayList;" (:private :final))
  (:field "footers" "Ljava/util/ArrayList;" (:private :final))
  (:field "isFilterable" "Z" (:private :final))
  (:method "<init>" "(Ljava/util/ArrayList;Ljava/util/ArrayList;Landroid/widget/ListAdapter;)V"
      (header-view-infos footer-view-infos adapter) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "adapter" "Landroid/widget/ListAdapter;" adapter)
    (java-set-field "isFilterable" "Z"
      (b2i (dex-if-nez (dex-instance-of adapter "Landroid/widget/Filterable;"))))
    (java-set-field "headers" "Ljava/util/ArrayList;"
      (if (dex-if-nez header-view-infos) header-view-infos (java-new "Ljava/util/ArrayList;" "()V")))
    (java-set-field "footers" "Ljava/util/ArrayList;"
      (if (dex-if-nez footer-view-infos) footer-view-infos (java-new "Ljava/util/ArrayList;" "()V"))))
  (:method "getHeadersCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "getFootersCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "inner" "()I" () (:private)
    (java-return (if (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;"))
                   (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                     "Landroid/widget/ListAdapter;" "getCount" "()I")
                   0)))
  (:method "isEmpty" "()Z" () (:public)
    (java-return (b2i (or
                        (dex-if-eqz (java-field "adapter" "Landroid/widget/ListAdapter;"))
                        (dex-if-nez (dex-invoke-interface
                                      (java-field "adapter" "Landroid/widget/ListAdapter;")
                                      "Landroid/widget/ListAdapter;" "isEmpty" "()Z"))))))
  (:method "removeHeader" "(Landroid/view/View;)Z" (v) (:public)
    (java-return (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "removeIf" "(Ljava/util/function/Predicate;)Z"
                   (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
                     (:invoke-static :self "lambda$removeHeader$0"
                       "(Landroid/view/View;Landroid/widget/ListView$FixedViewInfo;)Z") v))))
  (:method "removeFooter" "(Landroid/view/View;)Z" (v) (:public)
    (java-return (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "removeIf" "(Ljava/util/function/Predicate;)Z"
                   (dex-invoke-custom "Ljava/util/function/Predicate;" "test" "(Ljava/lang/Object;)Z"
                     (:invoke-static :self "lambda$removeFooter$1"
                       "(Landroid/view/View;Landroid/widget/ListView$FixedViewInfo;)Z") v))))
  (:method "getCount" "()I" () (:public)
    (java-return (dex-add-int
                   (dex-add-int
                     (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "size" "()I") (dex-invoke-direct this :self "inner" "()I"))
                   (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                     "size" "()I"))))
  (:method "areAllItemsEnabled" "()Z" () (:public)
    (java-for-each (i "Ljava/util/ArrayList;" (java-field "headers" "Ljava/util/ArrayList;")
                     :as "Landroid/widget/ListView$FixedViewInfo;" :by dex-invoke-virtual)
      (when (not (dex-if-nez (dex-iget-boolean i "Landroid/widget/ListView$FixedViewInfo;" "isSelectable" "Z")))
        (java-return 0)))
    (java-for-each (i-2 "Ljava/util/ArrayList;" (java-field "footers" "Ljava/util/ArrayList;")
                     :as "Landroid/widget/ListView$FixedViewInfo;" :by dex-invoke-virtual)
      (when (not (dex-if-nez (dex-iget-boolean i-2 "Landroid/widget/ListView$FixedViewInfo;" "isSelectable"
                               "Z")))
        (java-return 0)))
    (java-return (b2i (or
                        (dex-if-eqz (java-field "adapter" "Landroid/widget/ListAdapter;"))
                        (dex-if-nez (dex-invoke-interface
                                      (java-field "adapter" "Landroid/widget/ListAdapter;")
                                      "Landroid/widget/ListAdapter;" "areAllItemsEnabled" "()Z"))))))
  (:method "isEnabled" "(I)Z" (position) (:public)
    (let ((h (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
               "()I")))
      (when (dex-if-lt position h)
        (java-return (dex-iget-boolean
                       (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                         (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" position))
                       "Landroid/widget/ListView$FixedViewInfo;" "isSelectable" "Z")))
      (let ((p (dex-sub-int position h)))
        (when (dex-if-lt p (dex-invoke-direct this :self "inner" "()I"))
          (java-return (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                         "Landroid/widget/ListAdapter;" "isEnabled" "(I)Z" p)))
        (java-return (dex-iget-boolean
                       (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                         (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                           (dex-sub-int p (dex-invoke-direct this :self "inner" "()I"))))
                       "Landroid/widget/ListView$FixedViewInfo;" "isSelectable" "Z")))))
  (:method "getItem" "(I)Ljava/lang/Object;" (position) (:public)
    (let ((h (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
               "()I")))
      (when (dex-if-lt position h)
        (java-return (dex-iget-object
                       (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                         (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" position))
                       "Landroid/widget/ListView$FixedViewInfo;" "data" "Ljava/lang/Object;")))
      (let ((p (dex-sub-int position h)))
        (when (dex-if-lt p (dex-invoke-direct this :self "inner" "()I"))
          (java-return (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                         "Landroid/widget/ListAdapter;" "getItem" "(I)Ljava/lang/Object;" p)))
        (java-return (dex-iget-object
                       (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                         (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                           (dex-sub-int p (dex-invoke-direct this :self "inner" "()I"))))
                       "Landroid/widget/ListView$FixedViewInfo;" "data" "Ljava/lang/Object;")))))
  (:method "getItemId" "(I)J" (position) (:public)
    (let ((p (dex-sub-int position (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                                     "Ljava/util/ArrayList;" "size" "()I"))))
      (java-return (if (and (dex-if-gez p) (dex-if-lt p (dex-invoke-direct this :self "inner" "()I")))
                     (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                       "Landroid/widget/ListAdapter;" "getItemId" "(I)J" p)
                     (dex-int-to-long -1)))))
  (:method "hasStableIds" "()Z" () (:public)
    (java-return (b2i (and
                        (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;"))
                        (dex-if-nez (dex-invoke-interface
                                      (java-field "adapter" "Landroid/widget/ListAdapter;")
                                      "Landroid/widget/ListAdapter;" "hasStableIds" "()Z"))))))
  (:method "getView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public)
    (let ((h (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "size"
               "()I")))
      (when (dex-if-lt position h)
        (java-return (dex-iget-object
                       (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                         (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" position))
                       "Landroid/widget/ListView$FixedViewInfo;" "view" "Landroid/view/View;")))
      (let ((p (dex-sub-int position h)))
        (when (dex-if-lt p (dex-invoke-direct this :self "inner" "()I"))
          (java-return (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                         "Landroid/widget/ListAdapter;" "getView"
                         "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;" p convert-view
                         parent)))
        (java-return (dex-iget-object
                       (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                         (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;"
                           (dex-sub-int p (dex-invoke-direct this :self "inner" "()I"))))
                       "Landroid/widget/ListView$FixedViewInfo;" "view" "Landroid/view/View;")))))
  (:method "getItemViewType" "(I)I" (position) (:public)
    (let ((p (dex-sub-int position (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                                     "Ljava/util/ArrayList;" "size" "()I"))))
      (java-return (if (and (dex-if-gez p) (dex-if-lt p (dex-invoke-direct this :self "inner" "()I")))
                     (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                       "Landroid/widget/ListAdapter;" "getItemViewType" "(I)I" p)
                     (dex-sget "Landroid/widget/AdapterView;" "ITEM_VIEW_TYPE_HEADER_OR_FOOTER" "I")))))
  (:method "getViewTypeCount" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;"))
                   (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                     "Landroid/widget/ListAdapter;" "getViewTypeCount" "()I")
                   1)))
  (:method "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (when (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;"))
      (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
        "Landroid/widget/ListAdapter;" "registerDataSetObserver" "(Landroid/database/DataSetObserver;)V"
        observer)))
  (:method "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V" (observer) (:public)
    (when (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;"))
      (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
        "Landroid/widget/ListAdapter;" "unregisterDataSetObserver" "(Landroid/database/DataSetObserver;)V"
        observer)))
  (:method "getFilter" "()Landroid/widget/Filter;" () (:public)
    (java-return (if (dex-if-nez (java-field "isFilterable" "Z"))
                   (dex-invoke-interface
                     (dex-check-cast "Landroid/widget/Filterable;"
                       (java-field "adapter" "Landroid/widget/ListAdapter;")) "Landroid/widget/Filterable;"
                     "getFilter" "()Landroid/widget/Filter;")
                   0)))
  (:method "getWrappedAdapter" "()Landroid/widget/ListAdapter;" () (:public)
    (java-return (java-field "adapter" "Landroid/widget/ListAdapter;")))
  (:method "lambda$removeHeader$0" "(Landroid/view/View;Landroid/widget/ListView$FixedViewInfo;)Z" (v i)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq
                        (dex-iget-object i "Landroid/widget/ListView$FixedViewInfo;" "view"
                          "Landroid/view/View;") v))))
  (:method "lambda$removeFooter$1" "(Landroid/view/View;Landroid/widget/ListView$FixedViewInfo;)Z" (v i)
      (:private :static :synthetic)
    (java-return (b2i (dex-if-eq
                        (dex-iget-object i "Landroid/widget/ListView$FixedViewInfo;" "view"
                          "Landroid/view/View;") v)))))
(java-class "Landroid/widget/HorizontalScrollView;"
  (:super "Landroid/widget/FrameLayout;" :access (:public) :source "android/widget/HorizontalScrollView.java")
  (:field "fillViewport" "Z" (:private))
  (:field "smoothScrolling" "Z" (:private))
  (:field "drag" "Landroid/widget/ScrollDrag;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "smoothScrolling" "Z" 1)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setDescendantFocusability" "(I)V"
      (dex-sget "Landroid/view/ViewGroup;" "FOCUS_AFTER_DESCENDANTS" "I"))
    (dex-invoke-virtual this :self "setWillNotDraw" "(Z)V" 0)
    (when (dex-if-nez attrs)
      (java-set-field "fillViewport" "Z"
        (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
          "(Ljava/lang/String;Ljava/lang/String;Z)Z"
          (dex-const-string "http://schemas.android.com/apk/res/android") (dex-const-string "fillViewport") 0)))
    (java-set-field "drag" "Landroid/widget/ScrollDrag;"
      (java-new "Landroid/widget/ScrollDrag;" "(Landroid/view/View;Landroid/widget/ScrollDrag$Target;Z)V" this
        (java-new "Landroid/widget/HorizontalScrollView$1;" "(Landroid/widget/HorizontalScrollView;)V" this) 0)))
  (:method "one" "(Landroid/view/ViewGroup;)V" (g) (:private :static)
    (when (dex-if-gtz (dex-invoke-virtual g "Landroid/view/ViewGroup;" "getChildCount" "()I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "HorizontalScrollView can host only one direct child")))))
  (:method "addView" "(Landroid/view/View;)V" (child) (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView" "(Landroid/view/View;)V" child))
  (:method "addView" "(Landroid/view/View;I)V" (child index) (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView" "(Landroid/view/View;I)V" child index))
  (:method "addView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (child params) (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView"
      "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" child params))
  (:method "addView" "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;)V" (child index params)
      (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView"
      "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;)V" child index params))
  (:method "isFillViewport" "()Z" () (:public) (java-return (java-field "fillViewport" "Z")))
  (:method "setFillViewport" "(Z)V" (fill-viewport) (:public)
    (when (dex-if-ne (java-field "fillViewport" "Z") fill-viewport)
      (progn
        (java-set-field "fillViewport" "Z" fill-viewport)
        (dex-invoke-virtual this :self "requestLayout" "()V"))))
  (:method "isSmoothScrollingEnabled" "()Z" () (:public) (java-return (java-field "smoothScrolling" "Z")))
  (:method "setSmoothScrollingEnabled" "(Z)V" (smooth-scrolling-enabled) (:public)
    (java-set-field "smoothScrolling" "Z" smooth-scrolling-enabled))
  (:method "getMaxScrollAmount" "()I" () (:public)
    (java-return (dex-float-to-int (dex-mul-float (dex-const-float #x3F000000)
                                     (dex-int-to-float (dex-invoke-virtual this :self "getWidth" "()I"))))))
  (:method "viewport" "()I" () (:private)
    (java-return (dex-sub-int
                   (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
                     (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                   (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
  (:method "getScrollRange" "()I" () (:private)
    (when (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I")) (java-return 0))
    (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)))
      (let ((lp (dex-check-cast "Landroid/view/ViewGroup$MarginLayoutParams;"
                  (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                    "()Landroid/view/ViewGroup$LayoutParams;"))))
        (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                       (dex-sub-int
                         (dex-add-int
                           (dex-add-int (dex-invoke-virtual c "Landroid/view/View;" "getWidth" "()I")
                             (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I"))
                           (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I"))
                         (dex-invoke-direct this :self "viewport" "()I")))))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((w 0))
      (let ((h 0))
        (let ((state 0))
          (let ((c (if (dex-if-gtz (dex-invoke-virtual this :self "getChildCount" "()I"))
                     (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                     0)))
            (when (and
                    (dex-if-nez c)
                    (dex-if-ne (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                      (dex-sget "Landroid/view/View;" "GONE" "I")))
              (let ((lp (dex-check-cast "Landroid/view/ViewGroup$MarginLayoutParams;"
                          (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                            "()Landroid/view/ViewGroup$LayoutParams;"))))
                (let ((hs (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I"
                            height-measure-spec
                            (dex-add-int
                              (dex-add-int
                                (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                                  (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                                (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I"))
                              (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I"))
                            (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "height" "I"))))
                  (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V"
                    (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" 0
                      (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")) hs)
                  (setq w (dex-add-int
                            (dex-add-int (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")
                              (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I"))
                            (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I")))
                  (setq h (dex-add-int
                            (dex-add-int
                              (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I")
                              (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I"))
                            (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I")))
                  (setq state (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredState" "()I")))))
            (setq w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                      (dex-add-int (dex-add-int w (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                        (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                      (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")))
            (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                      (dex-add-int (dex-add-int h (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                        (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                      (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
            (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
              (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" w width-measure-spec 0)
              (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" h height-measure-spec
                (dex-shl-int state (dex-sget "Landroid/view/View;" "MEASURED_HEIGHT_STATE_SHIFT" "I"))))
            (when (or
                    (or (dex-if-eqz c) (not (dex-if-nez (java-field "fillViewport" "Z"))))
                    (dex-if-eq
                      (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" width-measure-spec)
                      (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")))
              (java-return))
            (let ((lp-2 (dex-check-cast "Landroid/view/ViewGroup$MarginLayoutParams;"
                          (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                            "()Landroid/view/ViewGroup$LayoutParams;"))))
              (let ((width (dex-sub-int
                             (dex-sub-int
                               (dex-sub-int
                                 (dex-sub-int (dex-invoke-virtual this :self "getMeasuredWidth" "()I")
                                   (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                                 (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                               (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I"))
                             (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I"))))
                (when (dex-if-lt (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I") width)
                  (let ((hs-2 (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I"
                                height-measure-spec
                                (dex-add-int
                                  (dex-add-int
                                    (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                                      (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                                    (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin"
                                      "I")) (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                              "bottomMargin" "I"))
                                (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "height" "I"))))
                    (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V"
                      (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" width
                        (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I")) hs-2))))))))))
  (:method "onLayout" "(ZIIII)V" (changed l t% r b) (:protected)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "onLayout" "(ZIIII)V" changed l t% r b)
    (dex-invoke-virtual this :self "scrollTo" "(II)V" (dex-invoke-virtual this :self "getScrollX" "()I")
      (dex-invoke-virtual this :self "getScrollY" "()I")))
  (:method "scrollTo" "(II)V" (x y) (:public)
    (when (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I"))
      (progn (dex-invoke-super this "Landroid/widget/FrameLayout;" "scrollTo" "(II)V" x y) (java-return)))
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "scrollTo" "(II)V"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
        (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
          (dex-invoke-direct this :self "getScrollRange" "()I") x)) y))
  (:method "smoothScrollBy" "(II)V" (dx dy) (:public :final)
    (if (dex-if-nez (java-field "smoothScrolling" "Z"))
      (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;") "Landroid/widget/ScrollDrag;"
        "smoothScrollBy" "(I)V" dx)
      (dex-invoke-virtual this :self "scrollBy" "(II)V" dx dy)))
  (:method "smoothScrollTo" "(II)V" (x y) (:public :final)
    (dex-invoke-virtual this :self "smoothScrollBy" "(II)V"
      (dex-sub-int x (dex-invoke-virtual this :self "getScrollX" "()I"))
      (dex-sub-int y (dex-invoke-virtual this :self "getScrollY" "()I"))))
  (:method "fling" "(I)V" (velocity-x) (:public)
    (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;") "Landroid/widget/ScrollDrag;"
      "fling" "(I)V" velocity-x))
  (:method "fullScroll" "(I)Z" (direction) (:public)
    (java-return (dex-invoke-direct this :self "scrollToEdge" "(I)Z"
                   (if (dex-if-eq direction (dex-sget "Landroid/view/View;" "FOCUS_RIGHT" "I"))
                     (dex-invoke-direct this :self "getScrollRange" "()I")
                     0))))
  (:method "pageScroll" "(I)Z" (direction) (:public)
    (java-return (dex-invoke-direct this :self "scrollToEdge" "(I)Z"
                   (dex-add-int (dex-invoke-virtual this :self "getScrollX" "()I")
                     (if (dex-if-eq direction (dex-sget "Landroid/view/View;" "FOCUS_RIGHT" "I"))
                       (dex-invoke-direct this :self "viewport" "()I")
                       (dex-neg-int (dex-invoke-direct this :self "viewport" "()I")))))))
  (:method "arrowScroll" "(I)Z" (direction) (:public)
    (java-return (dex-invoke-direct this :self "scrollToEdge" "(I)Z"
                   (dex-add-int (dex-invoke-virtual this :self "getScrollX" "()I")
                     (if (dex-if-eq direction (dex-sget "Landroid/view/View;" "FOCUS_RIGHT" "I"))
                       (dex-div-int (dex-invoke-virtual this :self "getMaxScrollAmount" "()I") 5)
                       (dex-div-int (dex-neg-int (dex-invoke-virtual this :self "getMaxScrollAmount" "()I")) 5))))))
  (:method "scrollToEdge" "(I)Z" (x) (:private)
    (let ((target (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                    (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                      (dex-invoke-direct this :self "getScrollRange" "()I") x))))
      (when (dex-if-eq target (dex-invoke-virtual this :self "getScrollX" "()I")) (java-return 0))
      (dex-invoke-virtual this :self "smoothScrollTo" "(II)V" target
        (dex-invoke-virtual this :self "getScrollY" "()I"))
      (java-return 1)))
  (:method "dispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-super this "Landroid/widget/FrameLayout;" "dispatchKeyEvent"
                                      "(Landroid/view/KeyEvent;)Z" event))
                        (dex-if-nez (dex-invoke-virtual this :self "executeKeyEvent"
                                      "(Landroid/view/KeyEvent;)Z" event))))))
  (:method "executeKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (when (dex-if-ne (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getAction" "()I")
            (dex-sget "Landroid/view/KeyEvent;" "ACTION_DOWN" "I"))
      (java-return 0))
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getKeyCode" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((21) case-3) ((22) case-4) ((62) case-5) (:default case-6))
          case-3
          (java-return (if (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isAltPressed"
                                         "()Z"))
                         (dex-invoke-virtual this :self "fullScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_LEFT" "I"))
                         (dex-invoke-virtual this :self "arrowScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_LEFT" "I"))))
          case-4
          (java-return (if (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isAltPressed"
                                         "()Z"))
                         (dex-invoke-virtual this :self "fullScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_RIGHT" "I"))
                         (dex-invoke-virtual this :self "arrowScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_RIGHT" "I"))))
          case-5
          (java-return (dex-invoke-virtual this :self "pageScroll" "(I)Z"
                         (if (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isShiftPressed"
                                           "()Z"))
                           (dex-sget "Landroid/view/View;" "FOCUS_LEFT" "I")
                           (dex-sget "Landroid/view/View;" "FOCUS_RIGHT" "I"))))
          case-6
          (java-return 0)))))
  (:method "onInterceptTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;")
                   "Landroid/widget/ScrollDrag;" "intercept" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;")
                   "Landroid/widget/ScrollDrag;" "touch" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "computeHorizontalScrollRange" "()I" () (:protected)
    (when (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I"))
      (java-return (dex-invoke-direct this :self "viewport" "()I")))
    (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                   (dex-invoke-direct this :self "viewport" "()I")
                   (dex-invoke-virtual (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                     "Landroid/view/View;" "getRight" "()I"))))
  (:method "computeHorizontalScrollOffset" "()I" () (:protected)
    (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                   (dex-invoke-super this "Landroid/widget/FrameLayout;" "computeHorizontalScrollOffset" "()I"))))
  (:method "requestChildRectangleOnScreen" "(Landroid/view/View;Landroid/graphics/Rect;Z)Z"
      (child rectangle immediate) (:public)
    (let ((left (dex-sub-int
                  (dex-add-int (dex-invoke-virtual child "Landroid/view/View;" "getLeft" "()I")
                    (dex-iget rectangle "Landroid/graphics/Rect;" "left" "I"))
                  (dex-invoke-virtual this :self "getScrollX" "()I"))))
      (let ((right (dex-sub-int
                     (dex-add-int (dex-invoke-virtual child "Landroid/view/View;" "getLeft" "()I")
                       (dex-iget rectangle "Landroid/graphics/Rect;" "right" "I"))
                     (dex-invoke-virtual this :self "getScrollX" "()I"))))
        (let ((delta (if (dex-if-ltz left)
                       left
                       (if (dex-if-gt right (dex-invoke-direct this :self "viewport" "()I"))
                         (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                           (dex-sub-int right (dex-invoke-direct this :self "viewport" "()I")) left)
                         0))))
          (when (dex-if-eqz delta) (java-return 0))
          (if (dex-if-nez immediate)
            (dex-invoke-virtual this :self "scrollBy" "(II)V" delta 0)
            (dex-invoke-virtual this :self "smoothScrollBy" "(II)V" delta 0))
          (java-return 1)))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/HorizontalScrollView$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/ScrollDrag$Target;")
    :source "android/widget/HorizontalScrollView.java")
  (:field "this$0" "Landroid/widget/HorizontalScrollView;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/HorizontalScrollView;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/HorizontalScrollView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "position" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "this$0" "Landroid/widget/HorizontalScrollView;")
                   "Landroid/widget/HorizontalScrollView;" "getScrollX" "()I")))
  (:method "range" "()I" () (:public)
    (java-return (dex-invoke-direct (java-field "this$0" "Landroid/widget/HorizontalScrollView;")
                   "Landroid/widget/HorizontalScrollView;" "getScrollRange" "()I")))
  (:method "scrollToPosition" "(I)V" (position) (:public)
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/HorizontalScrollView;")
      "Landroid/widget/HorizontalScrollView;" "scrollTo" "(II)V" position
      (dex-invoke-virtual (java-field "this$0" "Landroid/widget/HorizontalScrollView;")
        "Landroid/widget/HorizontalScrollView;" "getScrollY" "()I"))))
(java-class "Landroid/widget/ImageButton;"
  (:super "Landroid/widget/ImageView;" :access (:public) :source "android/widget/ImageButton.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ImageView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setClickable" "(Z)V" 1))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/ImageView;"
  (:super "Landroid/view/View;" :access (:public) :source "android/widget/ImageView.java")
  (:field "drawable" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "scaleType" "Landroid/widget/ImageView$ScaleType;" (:private))
  (:field "matrix" "Landroid/graphics/Matrix;" (:private :final))
  (:field "level" "I" (:private))
  (:field "tint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "tintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:field "colorFilter" "Landroid/graphics/ColorFilter;" (:private))
  (:field "adjustViewBounds" "Z" (:private))
  (:field "maxWidth" "I" (:private))
  (:field "maxHeight" "I" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "scaleType" "Landroid/widget/ImageView$ScaleType;"
      (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_CENTER"
        "Landroid/widget/ImageView$ScaleType;"))
    (java-set-field "matrix" "Landroid/graphics/Matrix;" (java-new "Landroid/graphics/Matrix;" "()V"))
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxHeight" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "scaleType" "Landroid/widget/ImageView$ScaleType;"
      (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_CENTER"
        "Landroid/widget/ImageView$ScaleType;"))
    (java-set-field "matrix" "Landroid/graphics/Matrix;" (java-new "Landroid/graphics/Matrix;" "()V"))
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxHeight" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "scaleType" "Landroid/widget/ImageView$ScaleType;"
      (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_CENTER"
        "Landroid/widget/ImageView$ScaleType;"))
    (java-set-field "matrix" "Landroid/graphics/Matrix;" (java-new "Landroid/graphics/Matrix;" "()V"))
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxHeight" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "scaleType" "Landroid/widget/ImageView$ScaleType;"
      (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_CENTER"
        "Landroid/widget/ImageView$ScaleType;"))
    (java-set-field "matrix" "Landroid/graphics/Matrix;" (java-new "Landroid/graphics/Matrix;" "()V"))
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxHeight" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I")))
  (:method "setImageDrawable" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public)
    (when (and
            (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
            (dex-if-ne (java-field "drawable" "Landroid/graphics/drawable/Drawable;") drawable))
      (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setCallback"
        "(Landroid/graphics/drawable/Drawable$Callback;)V" 0))
    (java-set-field "drawable" "Landroid/graphics/drawable/Drawable;" drawable)
    (when (dex-if-nez drawable)
      (progn
        (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
        (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setLevel" "(I)Z"
          (java-field "level" "I"))
        (when (dex-if-nez (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "isStateful"
                            "()Z"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
            (dex-invoke-virtual this :self "getDrawableState" "()[I")))
        (when (dex-if-nez (java-field "tint" "Landroid/content/res/ColorStateList;"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setTintList"
            "(Landroid/content/res/ColorStateList;)V"
            (java-field "tint" "Landroid/content/res/ColorStateList;")))
        (when (dex-if-nez (java-field "tintMode" "Landroid/graphics/PorterDuff$Mode;"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setTintMode"
            "(Landroid/graphics/PorterDuff$Mode;)V"
            (java-field "tintMode" "Landroid/graphics/PorterDuff$Mode;")))
        (when (dex-if-nez (java-field "colorFilter" "Landroid/graphics/ColorFilter;"))
          (dex-invoke-virtual drawable "Landroid/graphics/drawable/Drawable;" "setColorFilter"
            "(Landroid/graphics/ColorFilter;)V" (java-field "colorFilter" "Landroid/graphics/ColorFilter;")))))
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "drawable" "Landroid/graphics/drawable/Drawable;")))
  (:method "setImageResource" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setImageDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (if (dex-if-nez res-id)
        (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
          "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)
        0)))
  (:method "setImageBitmap" "(Landroid/graphics/Bitmap;)V" (bm) (:public)
    (dex-invoke-virtual this :self "setImageDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (if (dex-if-nez bm)
        (java-new "Landroid/graphics/drawable/BitmapDrawable;"
          "(Landroid/content/res/Resources;Landroid/graphics/Bitmap;)V"
          (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;") bm)
        0)))
  (:method "setImageURI" "(Landroid/net/Uri;)V" (uri) (:public)
    (let ((d 0))
      (when (dex-if-nez uri)
        (dex-try-with ((in (dex-invoke-virtual
                             (dex-invoke-virtual
                               (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
                               "Landroid/content/Context;" "getContentResolver"
                               "()Landroid/content/ContentResolver;") "Landroid/content/ContentResolver;"
                             "openInputStream" "(Landroid/net/Uri;)Ljava/io/InputStream;" uri)))
          (let ((bm (if (dex-if-nez in)
                      (dex-invoke-static "Landroid/graphics/BitmapFactory;" "decodeStream"
                        "(Ljava/io/InputStream;)Landroid/graphics/Bitmap;" in)
                      0)))
            (when (dex-if-nez bm)
              (setq d (java-new "Landroid/graphics/drawable/BitmapDrawable;"
                        "(Landroid/content/res/Resources;Landroid/graphics/Bitmap;)V"
                        (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;") bm))))
          (:catch ("Ljava/lang/Exception;") e
            (dex-invoke-static "Landroid/util/Log;" "w"
              "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-const-string "ImageView")
              (java-string "Unable to open content: " ("Ljava/lang/Object;" uri)) e))))
      (dex-invoke-virtual this :self "setImageDrawable" "(Landroid/graphics/drawable/Drawable;)V" d)))
  (:method "setImageLevel" "(I)V" (level) (:public)
    (java-set-field "level" "I" level)
    (when (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
      (progn
        (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
          "Landroid/graphics/drawable/Drawable;" "setLevel" "(I)Z" level)
        (dex-invoke-virtual this :self "invalidate" "()V"))))
  (:method "setScaleType" "(Landroid/widget/ImageView$ScaleType;)V" (scale-type) (:public)
    (when (dex-if-eqz scale-type) (dex-throw (java-new "Ljava/lang/NullPointerException;" "()V")))
    (java-set-field "scaleType" "Landroid/widget/ImageView$ScaleType;" scale-type)
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getScaleType" "()Landroid/widget/ImageView$ScaleType;" () (:public)
    (java-return (java-field "scaleType" "Landroid/widget/ImageView$ScaleType;")))
  (:method "getImageMatrix" "()Landroid/graphics/Matrix;" () (:public)
    (java-return (java-field "matrix" "Landroid/graphics/Matrix;")))
  (:method "setImageMatrix" "(Landroid/graphics/Matrix;)V" (matrix) (:public)
    (dex-invoke-virtual (java-field "matrix" "Landroid/graphics/Matrix;") "Landroid/graphics/Matrix;" "set"
      "(Landroid/graphics/Matrix;)V" matrix)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setImageTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "tint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getImageTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "tint" "Landroid/content/res/ColorStateList;")))
  (:method "setImageTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (tint-mode) (:public)
    (java-set-field "tintMode" "Landroid/graphics/PorterDuff$Mode;" tint-mode)
    (when (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" tint-mode)))
  (:method "getImageTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "tintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "setColorFilter" "(I)V" (color) (:public :final)
    (dex-invoke-virtual this :self "setColorFilter" "(ILandroid/graphics/PorterDuff$Mode;)V" color
      (dex-sget-object "Landroid/graphics/PorterDuff$Mode;" "SRC_ATOP" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "setColorFilter" "(ILandroid/graphics/PorterDuff$Mode;)V" (color mode) (:public :final)
    (dex-invoke-virtual this :self "setColorFilter" "(Landroid/graphics/ColorFilter;)V"
      (java-new "Landroid/graphics/PorterDuffColorFilter;" "(ILandroid/graphics/PorterDuff$Mode;)V" color mode)))
  (:method "setColorFilter" "(Landroid/graphics/ColorFilter;)V" (cf) (:public)
    (java-set-field "colorFilter" "Landroid/graphics/ColorFilter;" cf)
    (when (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setColorFilter" "(Landroid/graphics/ColorFilter;)V" cf))
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "clearColorFilter" "()V" () (:public :final)
    (dex-invoke-virtual this :self "setColorFilter" "(Landroid/graphics/ColorFilter;)V" 0))
  (:method "getColorFilter" "()Landroid/graphics/ColorFilter;" () (:public)
    (java-return (java-field "colorFilter" "Landroid/graphics/ColorFilter;")))
  (:method "onAnimationStart" "()V" () (:protected))
  (:method "onAnimationEnd" "()V" () (:protected))
  (:method "drawableStateChanged" "()V" () (:protected)
    (dex-invoke-super this "Landroid/view/View;" "drawableStateChanged" "()V")
    (when (and
            (and
              (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
              (dex-if-nez (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                            "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
            (dex-if-nez (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                          "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z"
                          (dex-invoke-virtual this :self "getDrawableState" "()[I"))))
      (dex-invoke-virtual this :self "invalidateDrawable" "(Landroid/graphics/drawable/Drawable;)V"
        (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))))
  (:method "verifyDrawable" "(Landroid/graphics/drawable/Drawable;)Z" (dr) (:protected)
    (java-return (b2i (or
                        (dex-if-eq (java-field "drawable" "Landroid/graphics/drawable/Drawable;") dr)
                        (dex-if-nez (dex-invoke-super this "Landroid/view/View;" "verifyDrawable"
                                      "(Landroid/graphics/drawable/Drawable;)Z" dr))))))
  (:method "setAdjustViewBounds" "(Z)V" (adjust-view-bounds) (:public)
    (java-set-field "adjustViewBounds" "Z" adjust-view-bounds)
    (when (dex-if-nez adjust-view-bounds)
      (dex-invoke-virtual this :self "setScaleType" "(Landroid/widget/ImageView$ScaleType;)V"
        (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_CENTER"
          "Landroid/widget/ImageView$ScaleType;")))
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getAdjustViewBounds" "()Z" () (:public) (java-return (java-field "adjustViewBounds" "Z")))
  (:method "setMaxWidth" "(I)V" (max-width) (:public)
    (java-set-field "maxWidth" "I" max-width)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getMaxWidth" "()I" () (:public) (java-return (java-field "maxWidth" "I")))
  (:method "setMaxHeight" "(I)V" (max-height) (:public)
    (java-set-field "maxHeight" "I" max-height)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getMaxHeight" "()I" () (:public) (java-return (java-field "maxHeight" "I")))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((w (if (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
               (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
                 (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                   "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I"))
               0)))
      (let ((h (if (dex-if-nez (java-field "drawable" "Landroid/graphics/drawable/Drawable;"))
                 (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
                   (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                     "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I"))
                 0)))
        (let ((pad-w (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                       (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
          (let ((pad-h (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                         (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
            (let ((wmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I"
                           width-measure-spec)))
              (let ((hmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I"
                             height-measure-spec)))
                (when (and
                        (and
                          (and (dex-if-nez (java-field "adjustViewBounds" "Z")) (dex-if-gtz w))
                          (dex-if-gtz h))
                        (or
                          (dex-if-ne wmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                          (dex-if-ne hmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
                  (let ((ratio (dex-div-float (dex-int-to-float w) (dex-int-to-float h))))
                    (let ((ws (dex-invoke-static :self "resolveAdjusted" "(III)I" (dex-add-int w pad-w)
                                (java-field "maxWidth" "I") width-measure-spec)))
                      (let ((hs (dex-invoke-static :self "resolveAdjusted" "(III)I" (dex-add-int h pad-h)
                                  (java-field "maxHeight" "I") height-measure-spec)))
                        (when (dex-if-ne wmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                          (let ((nw (dex-add-int
                                      (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                        (dex-mul-float (dex-int-to-float (dex-sub-int hs pad-h)) ratio)) pad-w)))
                            (when (or
                                    (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                                    (dex-if-le nw ws))
                              (setq ws (dex-invoke-static :self "resolveAdjusted" "(III)I" nw
                                         (java-field "maxWidth" "I") width-measure-spec)))))
                        (when (and
                                (dex-if-ne hmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                                (dex-if-gtz (dex-cmpl-float
                                              (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F"
                                                (dex-sub-float
                                                  (dex-div-float (dex-int-to-float (dex-sub-int ws pad-w))
                                                    (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;"
                                                                        "max" "(II)I" 1 (dex-sub-int hs pad-h))))
                                                  ratio)) (dex-const-float #x33D6BF95))))
                          (let ((nh (dex-add-int
                                      (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                        (dex-div-float (dex-int-to-float (dex-sub-int ws pad-w)) ratio)) pad-h)))
                            (setq hs (dex-invoke-static :self "resolveAdjusted" "(III)I" nh
                                       (java-field "maxHeight" "I") height-measure-spec))))
                        (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
                          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" ws
                            (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I"))
                          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" hs
                            (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
                        (java-return)))))
                (setq w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                          (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (dex-add-int w pad-w)
                            (java-field "maxWidth" "I"))
                          (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")))
                (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                          (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (dex-add-int h pad-h)
                            (java-field "maxHeight" "I"))
                          (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
                (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
                  (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" w width-measure-spec
                    0) (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" h
                         height-measure-spec 0)))))))))
  (:method "resolveAdjusted" "(III)I" (desired max spec) (:private :static)
    (let ((size (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I" spec)))
      (java-return (block switch-1
                     (let ((%switch-2 (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I"
                                        spec)))
                       (tagbody
                         (dex-sparse-switch %switch-2 ((1073741824) case-3) ((-2147483648) case-4)
                           (:default case-5))
                         case-3
                         (return-from switch-1 size)
                         case-4
                         (return-from switch-1 (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                                                 (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" desired
                                                   size) max))
                         case-5
                         (return-from switch-1 (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" desired max))))))))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected)
    (when (dex-if-eqz (java-field "drawable" "Landroid/graphics/drawable/Drawable;")) (java-return))
    (let ((vw (dex-sub-int
                (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
                  (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
      (let ((vh (dex-sub-int
                  (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
                    (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                  (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
        (let ((dw (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                    "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I")))
          (let ((dh (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                      "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I")))
            (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "save" "()I")
            (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "clipRect" "(IIII)Z"
              (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                (dex-invoke-virtual this :self "getScrollX" "()I"))
              (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                (dex-invoke-virtual this :self "getScrollY" "()I"))
              (dex-add-int
                (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                  (dex-invoke-virtual this :self "getScrollX" "()I")) vw)
              (dex-add-int
                (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                  (dex-invoke-virtual this :self "getScrollY" "()I")) vh))
            (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "translate" "(FF)V"
              (dex-int-to-float (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
              (dex-int-to-float (dex-invoke-virtual this :self "getPaddingTop" "()I")))
            (if (or
                  (or (dex-if-lez dw) (dex-if-lez dh))
                  (dex-if-eq (java-field "scaleType" "Landroid/widget/ImageView$ScaleType;")
                    (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_XY"
                      "Landroid/widget/ImageView$ScaleType;")))
              (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V" 0 0 vw vh)
              (progn
                (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
                  "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V" 0 0 dw dh)
                (let ((m (java-new "Landroid/graphics/Matrix;" "()V")))
                  (block break-1
                    (let ((%switch-2 (dex-invoke-virtual
                                       (java-field "scaleType" "Landroid/widget/ImageView$ScaleType;")
                                       "Landroid/widget/ImageView$ScaleType;" "ordinal" "()I")))
                      (tagbody
                        (dex-sparse-switch %switch-2 ((0) case-3) ((5) case-4) ((6) case-5) ((7) case-6)
                          (:default case-7))
                        case-3
                        (dex-invoke-virtual m "Landroid/graphics/Matrix;" "set" "(Landroid/graphics/Matrix;)V"
                          (java-field "matrix" "Landroid/graphics/Matrix;"))
                        (return-from break-1)
                        case-4
                        (dex-invoke-virtual m "Landroid/graphics/Matrix;" "setTranslate" "(FF)V"
                          (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                              (dex-mul-float (dex-int-to-float (dex-sub-int vw dw))
                                                (dex-const-float #x3F000000))))
                          (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                              (dex-mul-float (dex-int-to-float (dex-sub-int vh dh))
                                                (dex-const-float #x3F000000)))))
                        (return-from break-1)
                        case-5
                        (let ((s (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F"
                                   (dex-div-float (dex-int-to-float vw) (dex-int-to-float dw))
                                   (dex-div-float (dex-int-to-float vh) (dex-int-to-float dh)))))
                          (dex-invoke-virtual m "Landroid/graphics/Matrix;" "setScale" "(FF)V" s s)
                          (dex-invoke-virtual m "Landroid/graphics/Matrix;" "postTranslate" "(FF)Z"
                            (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                                (dex-mul-float
                                                  (dex-sub-float (dex-int-to-float vw)
                                                    (dex-mul-float (dex-int-to-float dw) s))
                                                  (dex-const-float #x3F000000))))
                            (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                                (dex-mul-float
                                                  (dex-sub-float (dex-int-to-float vh)
                                                    (dex-mul-float (dex-int-to-float dh) s))
                                                  (dex-const-float #x3F000000))))))
                        (return-from break-1)
                        case-6
                        (let ((s-2 (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F"
                                     (dex-const-float #x3F800000)
                                     (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F"
                                       (dex-div-float (dex-int-to-float vw) (dex-int-to-float dw))
                                       (dex-div-float (dex-int-to-float vh) (dex-int-to-float dh))))))
                          (dex-invoke-virtual m "Landroid/graphics/Matrix;" "setScale" "(FF)V" s-2 s-2)
                          (dex-invoke-virtual m "Landroid/graphics/Matrix;" "postTranslate" "(FF)Z"
                            (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                                (dex-mul-float
                                                  (dex-sub-float (dex-int-to-float vw)
                                                    (dex-mul-float (dex-int-to-float dw) s-2))
                                                  (dex-const-float #x3F000000))))
                            (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                                                (dex-mul-float
                                                  (dex-sub-float (dex-int-to-float vh)
                                                    (dex-mul-float (dex-int-to-float dh) s-2))
                                                  (dex-const-float #x3F000000))))))
                        (return-from break-1)
                        case-7
                        (dex-invoke-virtual m "Landroid/graphics/Matrix;" "setRectToRect"
                          "(Landroid/graphics/RectF;Landroid/graphics/RectF;Landroid/graphics/Matrix$ScaleToFit;)Z"
                          (java-new "Landroid/graphics/RectF;" "(FFFF)V" (dex-int-to-float 0)
                            (dex-int-to-float 0) (dex-int-to-float dw) (dex-int-to-float dh))
                          (java-new "Landroid/graphics/RectF;" "(FFFF)V" (dex-int-to-float 0)
                            (dex-int-to-float 0) (dex-int-to-float vw) (dex-int-to-float vh))
                          (if (dex-if-eq (java-field "scaleType" "Landroid/widget/ImageView$ScaleType;")
                                (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_START"
                                  "Landroid/widget/ImageView$ScaleType;"))
                            (dex-sget-object "Landroid/graphics/Matrix$ScaleToFit;" "START"
                              "Landroid/graphics/Matrix$ScaleToFit;")
                            (if (dex-if-eq (java-field "scaleType" "Landroid/widget/ImageView$ScaleType;")
                                  (dex-sget-object "Landroid/widget/ImageView$ScaleType;" "FIT_END"
                                    "Landroid/widget/ImageView$ScaleType;"))
                              (dex-sget-object "Landroid/graphics/Matrix$ScaleToFit;" "END"
                                "Landroid/graphics/Matrix$ScaleToFit;")
                              (dex-sget-object "Landroid/graphics/Matrix$ScaleToFit;" "CENTER"
                                "Landroid/graphics/Matrix$ScaleToFit;"))))
                        (return-from break-1))))
                  (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "concat"
                    "(Landroid/graphics/Matrix;)V" m))))
            (dex-invoke-virtual (java-field "drawable" "Landroid/graphics/drawable/Drawable;")
              "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V" canvas)
            (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "restore" "()V"))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/ImageView$ScaleType;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/widget/ImageView.java"
    :outer "Landroid/widget/ImageView;")
  (:field "MATRIX" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "FIT_XY" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "FIT_START" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "FIT_CENTER" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "FIT_END" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "CENTER" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "CENTER_CROP" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "CENTER_INSIDE" "Landroid/widget/ImageView$ScaleType;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/widget/ImageView$ScaleType;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/widget/ImageView$ScaleType;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/widget/ImageView$ScaleType;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/widget/ImageView$ScaleType;")
        "[Landroid/widget/ImageView$ScaleType;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/widget/ImageView$ScaleType;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "MATRIX"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "MATRIX") 0))
    (dex-sput-object :self "FIT_XY"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FIT_XY") 1))
    (dex-sput-object :self "FIT_START"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FIT_START") 2))
    (dex-sput-object :self "FIT_CENTER"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FIT_CENTER") 3))
    (dex-sput-object :self "FIT_END"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "FIT_END") 4))
    (dex-sput-object :self "CENTER"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CENTER") 5))
    (dex-sput-object :self "CENTER_CROP"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CENTER_CROP") 6))
    (dex-sput-object :self "CENTER_INSIDE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "CENTER_INSIDE") 7))
    (let ((%values (dex-new-array "[Landroid/widget/ImageView$ScaleType;" 8)))
      (dex-aput-object %values 0 (dex-sget-object :self "MATRIX" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "FIT_XY" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "FIT_START" :self))
      (dex-aput-object %values 3 (dex-sget-object :self "FIT_CENTER" :self))
      (dex-aput-object %values 4 (dex-sget-object :self "FIT_END" :self))
      (dex-aput-object %values 5 (dex-sget-object :self "CENTER" :self))
      (dex-aput-object %values 6 (dex-sget-object :self "CENTER_CROP" :self))
      (dex-aput-object %values 7 (dex-sget-object :self "CENTER_INSIDE" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/widget/ImageView$ScaleType;" %values))))
(java-class "Landroid/widget/LinearLayout;"
  (:super "Landroid/view/ViewGroup;" :access (:public) :source "android/widget/LinearLayout.java")
  (:field "HORIZONTAL" "I" (:public :static :final) 0)
  (:field "VERTICAL" "I" (:public :static :final) 1)
  (:field "SHOW_DIVIDER_NONE" "I" (:public :static :final) 0)
  (:field "SHOW_DIVIDER_BEGINNING" "I" (:public :static :final) 1)
  (:field "SHOW_DIVIDER_MIDDLE" "I" (:public :static :final) 2)
  (:field "SHOW_DIVIDER_END" "I" (:public :static :final) 4)
  (:field "NS" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "http://schemas.android.com/apk/res/android"))
  (:field "orientation" "I" (:private))
  (:field "gravity" "I" (:private))
  (:field "weightSum" "F" (:private))
  (:field "baselineAligned" "Z" (:private))
  (:field "measureWithLargestChild" "Z" (:private))
  (:field "baselineAlignedChildIndex" "I" (:private))
  (:field "showDividers" "I" (:private))
  (:field "dividerPadding" "I" (:private))
  (:field "divider" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "totalLength" "I" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "orientation" "I" (dex-sget :self "HORIZONTAL" "I"))
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "weightSum" "F" (dex-int-to-float -1))
    (java-set-field "baselineAligned" "Z" 1)
    (java-set-field "baselineAlignedChildIndex" "I" -1))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "orientation" "I" (dex-sget :self "HORIZONTAL" "I"))
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "weightSum" "F" (dex-int-to-float -1))
    (java-set-field "baselineAligned" "Z" 1)
    (java-set-field "baselineAlignedChildIndex" "I" -1)
    (dex-invoke-direct this :self "init" "(Landroid/util/AttributeSet;)V" attrs))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "orientation" "I" (dex-sget :self "HORIZONTAL" "I"))
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "weightSum" "F" (dex-int-to-float -1))
    (java-set-field "baselineAligned" "Z" 1)
    (java-set-field "baselineAlignedChildIndex" "I" -1)
    (dex-invoke-direct this :self "init" "(Landroid/util/AttributeSet;)V" attrs))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "orientation" "I" (dex-sget :self "HORIZONTAL" "I"))
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "weightSum" "F" (dex-int-to-float -1))
    (java-set-field "baselineAligned" "Z" 1)
    (java-set-field "baselineAlignedChildIndex" "I" -1)
    (dex-invoke-direct this :self "init" "(Landroid/util/AttributeSet;)V" attrs))
  (:method "init" "(Landroid/util/AttributeSet;)V" (attrs) (:private)
    (when (dex-if-eqz attrs) (java-return))
    (java-set-field "orientation" "I"
      (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
        "(Ljava/lang/String;Ljava/lang/String;I)I" (dex-sget-object :self "NS" "Ljava/lang/String;")
        (dex-const-string "orientation") (java-field "orientation" "I")))
    (let ((g (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
               "(Ljava/lang/String;Ljava/lang/String;I)I" (dex-sget-object :self "NS" "Ljava/lang/String;")
               (dex-const-string "gravity") -1)))
      (when (dex-if-ne g -1) (dex-invoke-virtual this :self "setGravity" "(I)V" g))
      (java-set-field "weightSum" "F"
        (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeFloatValue"
          "(Ljava/lang/String;Ljava/lang/String;F)F" (dex-sget-object :self "NS" "Ljava/lang/String;")
          (dex-const-string "weightSum") (dex-int-to-float -1)))
      (java-set-field "baselineAligned" "Z"
        (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
          "(Ljava/lang/String;Ljava/lang/String;Z)Z" (dex-sget-object :self "NS" "Ljava/lang/String;")
          (dex-const-string "baselineAligned") 1))))
  (:method "setOrientation" "(I)V" (orientation) (:public)
    (when (dex-if-ne (java-field "orientation" "I") orientation)
      (progn
        (java-set-field "orientation" "I" orientation)
        (dex-invoke-virtual this :self "requestLayout" "()V"))))
  (:method "getOrientation" "()I" () (:public) (java-return (java-field "orientation" "I")))
  (:method "setGravity" "(I)V" (gravity) (:public)
    (when (dex-if-eqz (dex-and-int gravity (dex-sget "Landroid/view/Gravity;"
                                             "RELATIVE_HORIZONTAL_GRAVITY_MASK" "I")))
      (setq gravity (dex-or-int gravity (dex-sget "Landroid/view/Gravity;" "START" "I"))))
    (when (dex-if-eqz (dex-and-int gravity (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I")))
      (setq gravity (dex-or-int gravity (dex-sget "Landroid/view/Gravity;" "TOP" "I"))))
    (when (dex-if-ne (java-field "gravity" "I") gravity)
      (progn (java-set-field "gravity" "I" gravity) (dex-invoke-virtual this :self "requestLayout" "()V"))))
  (:method "getGravity" "()I" () (:public) (java-return (java-field "gravity" "I")))
  (:method "setHorizontalGravity" "(I)V" (horizontal-gravity) (:public)
    (dex-invoke-virtual this :self "setGravity" "(I)V"
      (dex-or-int
        (dex-and-int (java-field "gravity" "I")
          (dex-not-int (dex-sget "Landroid/view/Gravity;" "RELATIVE_HORIZONTAL_GRAVITY_MASK" "I")))
        (dex-and-int horizontal-gravity
          (dex-sget "Landroid/view/Gravity;" "RELATIVE_HORIZONTAL_GRAVITY_MASK" "I")))))
  (:method "setVerticalGravity" "(I)V" (vertical-gravity) (:public)
    (dex-invoke-virtual this :self "setGravity" "(I)V"
      (dex-or-int
        (dex-and-int (java-field "gravity" "I")
          (dex-not-int (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I")))
        (dex-and-int vertical-gravity (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I")))))
  (:method "setWeightSum" "(F)V" (weight-sum) (:public)
    (java-set-field "weightSum" "F"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0) weight-sum)))
  (:method "getWeightSum" "()F" () (:public) (java-return (java-field "weightSum" "F")))
  (:method "setBaselineAligned" "(Z)V" (baseline-aligned) (:public)
    (java-set-field "baselineAligned" "Z" baseline-aligned))
  (:method "isBaselineAligned" "()Z" () (:public) (java-return (java-field "baselineAligned" "Z")))
  (:method "setBaselineAlignedChildIndex" "(I)V" (i) (:public)
    (java-set-field "baselineAlignedChildIndex" "I" i))
  (:method "getBaselineAlignedChildIndex" "()I" () (:public)
    (java-return (java-field "baselineAlignedChildIndex" "I")))
  (:method "setMeasureWithLargestChildEnabled" "(Z)V" (enabled) (:public)
    (java-set-field "measureWithLargestChild" "Z" enabled))
  (:method "isMeasureWithLargestChildEnabled" "()Z" () (:public)
    (java-return (java-field "measureWithLargestChild" "Z")))
  (:method "setDividerDrawable" "(Landroid/graphics/drawable/Drawable;)V" (divider) (:public)
    (java-set-field "divider" "Landroid/graphics/drawable/Drawable;" divider)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getDividerDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "divider" "Landroid/graphics/drawable/Drawable;")))
  (:method "setShowDividers" "(I)V" (show-dividers) (:public)
    (java-set-field "showDividers" "I" show-dividers)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getShowDividers" "()I" () (:public) (java-return (java-field "showDividers" "I")))
  (:method "setDividerPadding" "(I)V" (padding) (:public) (java-set-field "dividerPadding" "I" padding))
  (:method "getDividerPadding" "()I" () (:public) (java-return (java-field "dividerPadding" "I")))
  (:method "onFinishInflate" "()V" () (:protected))
  (:method "generateDefaultLayoutParams" "()Landroid/widget/LinearLayout$LayoutParams;" () (:protected)
    (java-return (if (dex-if-eq (java-field "orientation" "I") (dex-sget :self "HORIZONTAL" "I"))
                   (java-new "Landroid/widget/LinearLayout$LayoutParams;" "(II)V"
                     (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I")
                     (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I"))
                   (java-new "Landroid/widget/LinearLayout$LayoutParams;" "(II)V"
                     (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")
                     (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I")))))
  (:method "generateLayoutParams" "(Landroid/util/AttributeSet;)Landroid/widget/LinearLayout$LayoutParams;"
      (attrs) (:public)
    (java-return (java-new "Landroid/widget/LinearLayout$LayoutParams;"
                   "(Landroid/content/Context;Landroid/util/AttributeSet;)V"
                   (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;") attrs)))
  (:method "generateLayoutParams"
      "(Landroid/view/ViewGroup$LayoutParams;)Landroid/view/ViewGroup$LayoutParams;" (lp) (:protected)
    :form
    (let ((l 0) (m 0))
      (block method
        (when (java-instance l "Landroid/widget/LinearLayout$LayoutParams;" lp)
          (java-return (java-new "Landroid/widget/LinearLayout$LayoutParams;"
                         "(Landroid/widget/LinearLayout$LayoutParams;)V" l)))
        (when (java-instance m "Landroid/view/ViewGroup$MarginLayoutParams;" lp)
          (java-return (java-new "Landroid/widget/LinearLayout$LayoutParams;"
                         "(Landroid/view/ViewGroup$MarginLayoutParams;)V" m)))
        (java-return (java-new "Landroid/widget/LinearLayout$LayoutParams;"
                       "(Landroid/view/ViewGroup$LayoutParams;)V" lp)))))
  (:method "checkLayoutParams" "(Landroid/view/ViewGroup$LayoutParams;)Z" (p) (:protected)
    (java-return (b2i (dex-if-nez (dex-instance-of p "Landroid/widget/LinearLayout$LayoutParams;")))))
  (:method "vertical" "()Z" () (:private)
    (java-return (b2i (dex-if-eq (java-field "orientation" "I") (dex-sget :self "VERTICAL" "I")))))
  (:method "main" "(Landroid/view/View;)I" (c) (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I")
                   (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I"))))
  (:method "cross" "(Landroid/view/View;)I" (c) (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")
                   (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I"))))
  (:method "mainMargins" "(Landroid/widget/LinearLayout$LayoutParams;)I" (lp) (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-add-int (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I")
                     (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I"))
                   (dex-add-int (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I")
                     (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I")))))
  (:method "crossMargins" "(Landroid/widget/LinearLayout$LayoutParams;)I" (lp) (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-add-int (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I")
                     (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I"))
                   (dex-add-int (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I")
                     (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I")))))
  (:method "mainPadding" "()I" () (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                     (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                   (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                     (dex-invoke-virtual this :self "getPaddingRight" "()I")))))
  (:method "crossPadding" "()I" () (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                     (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                   (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                     (dex-invoke-virtual this :self "getPaddingBottom" "()I")))))
  (:method "mainDim" "(Landroid/widget/LinearLayout$LayoutParams;)I" (lp) (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "height" "I")
                   (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "width" "I"))))
  (:method "crossDim" "(Landroid/widget/LinearLayout$LayoutParams;)I" (lp) (:private)
    (java-return (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                   (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "width" "I")
                   (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "height" "I"))))
  (:method "measure" "(Landroid/view/View;III)V" (c main-spec main-used cross-spec) (:private)
    (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
      (dex-invoke-virtual this :self "measureChildWithMargins" "(Landroid/view/View;IIII)V" c cross-spec 0
        main-spec main-used)
      (dex-invoke-virtual this :self "measureChildWithMargins" "(Landroid/view/View;IIII)V" c main-spec
        main-used cross-spec 0)))
  (:method "measureExact" "(Landroid/view/View;II)V" (c main-size cross-spec) (:private)
    (let ((lp (dex-check-cast "Landroid/widget/LinearLayout$LayoutParams;"
                (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                  "()Landroid/view/ViewGroup$LayoutParams;"))))
      (let ((m (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                 (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 main-size)
                 (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
        (let ((x (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I" cross-spec
                   (dex-add-int (dex-invoke-direct this :self "crossPadding" "()I")
                     (dex-invoke-direct this :self "crossMargins"
                       "(Landroid/widget/LinearLayout$LayoutParams;)I" lp))
                   (dex-invoke-direct this :self "crossDim" "(Landroid/widget/LinearLayout$LayoutParams;)I" lp))))
          (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
            (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V" x m)
            (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V" m x))))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((main-spec (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                       height-measure-spec
                       width-measure-spec)))
      (let ((cross-spec (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                          width-measure-spec
                          height-measure-spec)))
        (let ((main-exact (b2i (dex-if-eq
                                 (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I"
                                   main-spec) (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I")))))
          (let ((count (dex-invoke-virtual this :self "getChildCount" "()I")))
            (let ((max-cross 0))
              (let ((state 0))
                (let ((total-weight (dex-int-to-float 0)))
                  (let ((match-cross 0))
                    (java-set-field "totalLength" "I" 0)
                    (let* ((i 0))
                      (java-loop ((dex-if-lt i count) (setq i (dex-add-int i 1)))
                        (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
                          (when (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                                  (dex-sget "Landroid/view/View;" "GONE" "I"))
                            (return-from continue))
                          (let ((lp (dex-check-cast "Landroid/widget/LinearLayout$LayoutParams;"
                                      (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                                        "()Landroid/view/ViewGroup$LayoutParams;"))))
                            (setq total-weight (dex-add-float total-weight
                                                 (dex-iget lp "Landroid/widget/LinearLayout$LayoutParams;"
                                                   "weight" "F")))
                            (if (and
                                  (and
                                    (dex-if-nez main-exact)
                                    (dex-if-eqz (dex-invoke-direct this :self "mainDim"
                                                  "(Landroid/widget/LinearLayout$LayoutParams;)I" lp)))
                                  (dex-if-gtz (dex-cmpl-float
                                                (dex-iget lp "Landroid/widget/LinearLayout$LayoutParams;"
                                                  "weight" "F") (dex-int-to-float 0))))
                              (java-set-field "totalLength" "I"
                                (dex-add-int (java-field "totalLength" "I")
                                  (dex-invoke-direct this :self "mainMargins"
                                    "(Landroid/widget/LinearLayout$LayoutParams;)I" lp)))
                              (progn
                                (dex-invoke-direct this :self "measure" "(Landroid/view/View;III)V" c
                                  main-spec
                                  (if (dex-if-eqz (dex-cmpl-float total-weight (dex-int-to-float 0)))
                                    (java-field "totalLength" "I")
                                    0) cross-spec)
                                (java-set-field "totalLength" "I"
                                  (dex-add-int (java-field "totalLength" "I")
                                    (dex-add-int
                                      (dex-invoke-direct this :self "main" "(Landroid/view/View;)I" c)
                                      (dex-invoke-direct this :self "mainMargins"
                                        "(Landroid/widget/LinearLayout$LayoutParams;)I" lp))))
                                (setq state (dex-invoke-static "Landroid/view/View;" "combineMeasuredStates"
                                              "(II)I" state (dex-invoke-virtual c "Landroid/view/View;"
                                                              "getMeasuredState" "()I")))))
                            (when (dex-if-eq
                                    (dex-invoke-direct this :self "crossDim"
                                      "(Landroid/widget/LinearLayout$LayoutParams;)I" lp)
                                    (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))
                              (setq match-cross 1))
                            (setq max-cross (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-cross
                                              (dex-add-int
                                                (dex-invoke-direct this :self "cross" "(Landroid/view/View;)I"
                                                  c) (dex-invoke-direct this :self "crossMargins"
                                                       "(Landroid/widget/LinearLayout$LayoutParams;)I" lp))))))))
                    (java-set-field "totalLength" "I"
                      (dex-add-int (java-field "totalLength" "I")
                        (dex-invoke-direct this :self "mainPadding" "()I")))
                    (let ((min-main (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                                      (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")
                                      (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I"))))
                      (let ((main-size (dex-and-int
                                         (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState"
                                           "(III)I"
                                           (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                             (java-field "totalLength" "I") min-main) main-spec 0)
                                         (dex-sget "Landroid/view/View;" "MEASURED_SIZE_MASK" "I"))))
                        (let ((delta (dex-sub-int main-size (java-field "totalLength" "I"))))
                          (when (and
                                  (dex-if-gtz (dex-cmpl-float total-weight (dex-int-to-float 0)))
                                  (dex-if-nez delta))
                            (let ((sum (if (dex-if-gtz (dex-cmpl-float (java-field "weightSum" "F")
                                                         (dex-int-to-float 0)))
                                         (java-field "weightSum" "F")
                                         total-weight)))
                              (java-set-field "totalLength" "I" 0)
                              (setq max-cross 0)
                              (let* ((i-2 0))
                                (java-loop ((dex-if-lt i-2 count) (setq i-2 (dex-add-int i-2 1)))
                                  (let ((c-2 (dex-invoke-virtual this :self "getChildAt"
                                               "(I)Landroid/view/View;" i-2)))
                                    (when (dex-if-eq
                                            (dex-invoke-virtual c-2 "Landroid/view/View;" "getVisibility"
                                              "()I") (dex-sget "Landroid/view/View;" "GONE" "I"))
                                      (return-from continue))
                                    (let ((lp-2 (dex-check-cast "Landroid/widget/LinearLayout$LayoutParams;"
                                                  (dex-invoke-virtual c-2 "Landroid/view/View;"
                                                    "getLayoutParams"
                                                    "()Landroid/view/ViewGroup$LayoutParams;"))))
                                      (when (dex-if-gtz (dex-cmpl-float
                                                          (dex-iget lp-2
                                                            "Landroid/widget/LinearLayout$LayoutParams;"
                                                            "weight" "F") (dex-int-to-float 0)))
                                        (let ((share (dex-float-to-int (dex-div-float
                                                                         (dex-mul-float
                                                                           (dex-iget lp-2
                                                                             "Landroid/widget/LinearLayout$LayoutParams;"
                                                                             "weight" "F") (dex-int-to-float
                                                                                             delta)) sum))))
                                          (setq sum (dex-sub-float sum (dex-iget lp-2
                                                                         "Landroid/widget/LinearLayout$LayoutParams;"
                                                                         "weight" "F")))
                                          (setq delta (dex-sub-int delta share))
                                          (let ((fresh (b2i (and
                                                              (dex-if-nez main-exact)
                                                              (dex-if-eqz (dex-invoke-direct this
                                                                            :self "mainDim"
                                                                            "(Landroid/widget/LinearLayout$LayoutParams;)I"
                                                                            lp-2))))))
                                            (dex-invoke-direct this :self "measureExact"
                                              "(Landroid/view/View;II)V" c-2
                                              (if (dex-if-nez fresh)
                                                share
                                                (dex-add-int
                                                  (dex-invoke-direct this :self "main"
                                                    "(Landroid/view/View;)I" c-2) share)) cross-spec)
                                            (setq state (dex-invoke-static "Landroid/view/View;"
                                                          "combineMeasuredStates" "(II)I" state
                                                          (dex-invoke-virtual c-2 "Landroid/view/View;"
                                                            "getMeasuredState" "()I"))))))
                                      (java-set-field "totalLength" "I"
                                        (dex-add-int (java-field "totalLength" "I")
                                          (dex-add-int
                                            (dex-invoke-direct this :self "main" "(Landroid/view/View;)I" c-2)
                                            (dex-invoke-direct this :self "mainMargins"
                                              "(Landroid/widget/LinearLayout$LayoutParams;)I" lp-2))))
                                      (setq max-cross (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                                        max-cross (dex-add-int
                                                                    (dex-invoke-direct this :self "cross"
                                                                      "(Landroid/view/View;)I" c-2)
                                                                    (dex-invoke-direct this
                                                                      :self "crossMargins"
                                                                      "(Landroid/widget/LinearLayout$LayoutParams;)I"
                                                                      lp-2))))))))
                              (java-set-field "totalLength" "I"
                                (dex-add-int (java-field "totalLength" "I")
                                  (dex-invoke-direct this :self "mainPadding" "()I")))))
                          (setq max-cross (dex-add-int max-cross (dex-invoke-direct this :self "crossPadding"
                                                                   "()I")))
                          (let ((min-cross (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                                             (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")
                                             (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I"))))
                            (let ((cross-size (dex-and-int
                                                (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState"
                                                  "(III)I"
                                                  (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                                    max-cross min-cross) cross-spec 0)
                                                (dex-sget "Landroid/view/View;" "MEASURED_SIZE_MASK" "I"))))
                              (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                                (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
                                  (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I"
                                    cross-size cross-spec state)
                                  (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I"
                                    main-size main-spec (dex-shl-int state (dex-sget "Landroid/view/View;"
                                                                             "MEASURED_HEIGHT_STATE_SHIFT" "I"))))
                                (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
                                  (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I"
                                    main-size main-spec state)
                                  (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I"
                                    cross-size cross-spec (dex-shl-int state (dex-sget "Landroid/view/View;"
                                                                               "MEASURED_HEIGHT_STATE_SHIFT"
                                                                               "I")))))
                              (when (and
                                      (dex-if-nez match-cross)
                                      (dex-if-ne
                                        (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I"
                                          cross-spec) (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY"
                                                        "I")))
                                (let ((exact (dex-invoke-static "Landroid/view/View$MeasureSpec;"
                                               "makeMeasureSpec" "(II)I"
                                               (if (dex-if-nez (dex-invoke-direct this :self "vertical" "()Z"))
                                                 (dex-invoke-virtual this :self "getMeasuredWidth" "()I")
                                                 (dex-invoke-virtual this :self "getMeasuredHeight" "()I"))
                                               (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
                                  (let* ((i-3 0))
                                    (java-loop ((dex-if-lt i-3 count) (setq i-3 (dex-add-int i-3 1)))
                                      (let ((c-3 (dex-invoke-virtual this :self "getChildAt"
                                                   "(I)Landroid/view/View;" i-3)))
                                        (when (or
                                                (dex-if-eq
                                                  (dex-invoke-virtual c-3 "Landroid/view/View;"
                                                    "getVisibility" "()I")
                                                  (dex-sget "Landroid/view/View;" "GONE" "I"))
                                                (dex-if-ne
                                                  (dex-invoke-direct this :self "crossDim"
                                                    "(Landroid/widget/LinearLayout$LayoutParams;)I"
                                                    (dex-check-cast
                                                      "Landroid/widget/LinearLayout$LayoutParams;"
                                                      (dex-invoke-virtual c-3 "Landroid/view/View;"
                                                        "getLayoutParams"
                                                        "()Landroid/view/ViewGroup$LayoutParams;")))
                                                  (dex-sget "Landroid/view/ViewGroup$LayoutParams;"
                                                    "MATCH_PARENT" "I")))
                                          (return-from continue))
                                        (dex-invoke-direct this :self "measureExact"
                                          "(Landroid/view/View;II)V" c-3
                                          (dex-invoke-direct this :self "main" "(Landroid/view/View;)I" c-3)
                                          exact))))))))))))))))))))
  (:method "onLayout" "(ZIIII)V" (changed l t% r b) (:protected)
    (let ((v (dex-invoke-direct this :self "vertical" "()Z")))
      (let ((abs-gravity (dex-invoke-static "Landroid/view/Gravity;" "getAbsoluteGravity" "(II)I"
                           (java-field "gravity" "I")
                           (dex-invoke-virtual this :self "getLayoutDirection" "()I"))))
        (let ((main-gravity (if (dex-if-nez v)
                              (dex-and-int (java-field "gravity" "I")
                                (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I"))
                              (dex-and-int abs-gravity (dex-sget "Landroid/view/Gravity;"
                                                         "HORIZONTAL_GRAVITY_MASK" "I")))))
          (let ((space (if (dex-if-nez v) (dex-sub-int b t%) (dex-sub-int r l))))
            (let ((pos (if (dex-if-nez v)
                         (dex-invoke-virtual this :self "getPaddingTop" "()I")
                         (dex-invoke-virtual this :self "getPaddingLeft" "()I"))))
              (if (dex-if-eq main-gravity (if (dex-if-nez v)
                                            (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I")
                                            (dex-sget "Landroid/view/Gravity;" "RIGHT" "I")))
                (setq pos (dex-add-int pos (dex-sub-int space (java-field "totalLength" "I"))))
                (when (dex-if-eq main-gravity (if (dex-if-nez v)
                                                (dex-sget "Landroid/view/Gravity;" "CENTER_VERTICAL" "I")
                                                (dex-sget "Landroid/view/Gravity;" "CENTER_HORIZONTAL" "I")))
                  (setq pos (dex-add-int pos (dex-div-int (dex-sub-int space (java-field "totalLength" "I")) 2)))))
              (let ((cross-start (if (dex-if-nez v)
                                   (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                                   (dex-invoke-virtual this :self "getPaddingTop" "()I"))))
                (let ((cross-end (if (dex-if-nez v)
                                   (dex-sub-int (dex-sub-int r l)
                                     (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                                   (dex-sub-int (dex-sub-int b t%)
                                     (dex-invoke-virtual this :self "getPaddingBottom" "()I")))))
                  (let* ((i 0))
                    (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                                (setq i (dex-add-int i 1)))
                      (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
                        (when (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                                (dex-sget "Landroid/view/View;" "GONE" "I"))
                          (return-from continue))
                        (let ((lp (dex-check-cast "Landroid/widget/LinearLayout$LayoutParams;"
                                    (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                                      "()Landroid/view/ViewGroup$LayoutParams;"))))
                          (let ((w (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")))
                            (let ((h (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I")))
                              (let ((g (if (dex-if-ltz (dex-iget lp
                                                         "Landroid/widget/LinearLayout$LayoutParams;"
                                                         "gravity" "I"))
                                         (java-field "gravity" "I")
                                         (dex-iget lp "Landroid/widget/LinearLayout$LayoutParams;" "gravity"
                                           "I"))))
                                (let ((x 0))
                                  (let ((y 0))
                                    (if (dex-if-nez v)
                                      (progn
                                        (block break-3
                                          (let ((%switch-4 (dex-and-int
                                                             (dex-invoke-static "Landroid/view/Gravity;"
                                                               "getAbsoluteGravity" "(II)I" g
                                                               (dex-invoke-virtual this
                                                                 :self "getLayoutDirection" "()I"))
                                                             (dex-sget "Landroid/view/Gravity;"
                                                               "HORIZONTAL_GRAVITY_MASK" "I"))))
                                            (tagbody
                                              (dex-sparse-switch %switch-4 ((1) case-5) ((5) case-6)
                                                (:default case-7))
                                              case-5
                                              (setq x (dex-sub-int
                                                        (dex-add-int
                                                          (dex-add-int cross-start (dex-div-int
                                                                                     (dex-sub-int
                                                                                       (dex-sub-int cross-end
                                                                                         cross-start) w) 2))
                                                          (dex-iget lp
                                                            "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                            "leftMargin" "I")) (dex-iget lp
                                                                                 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                                 "rightMargin" "I")))
                                              (return-from break-3)
                                              case-6
                                              (setq x (dex-sub-int (dex-sub-int cross-end w)
                                                        (dex-iget lp
                                                          "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                          "rightMargin" "I")))
                                              (return-from break-3)
                                              case-7
                                              (setq x (dex-add-int cross-start (dex-iget lp
                                                                                 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                                 "leftMargin" "I")))
                                              (return-from break-3))))
                                        (setq y (dex-add-int pos (dex-iget lp
                                                                   "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                   "topMargin" "I")))
                                        (setq pos (dex-add-int (dex-add-int y h)
                                                    (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                      "bottomMargin" "I"))))
                                      (progn
                                        (block break-8
                                          (let ((%switch-9 (dex-and-int g (dex-sget "Landroid/view/Gravity;"
                                                                            "VERTICAL_GRAVITY_MASK" "I"))))
                                            (tagbody
                                              (dex-sparse-switch %switch-9 ((16) case-10) ((80) case-11)
                                                (:default case-12))
                                              case-10
                                              (setq y (dex-sub-int
                                                        (dex-add-int
                                                          (dex-add-int cross-start (dex-div-int
                                                                                     (dex-sub-int
                                                                                       (dex-sub-int cross-end
                                                                                         cross-start) h) 2))
                                                          (dex-iget lp
                                                            "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                            "topMargin" "I")) (dex-iget lp
                                                                                "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                                "bottomMargin" "I")))
                                              (return-from break-8)
                                              case-11
                                              (setq y (dex-sub-int (dex-sub-int cross-end h)
                                                        (dex-iget lp
                                                          "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                          "bottomMargin" "I")))
                                              (return-from break-8)
                                              case-12
                                              (setq y (dex-add-int cross-start (dex-iget lp
                                                                                 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                                 "topMargin" "I")))
                                              (return-from break-8))))
                                        (setq x (dex-add-int pos (dex-iget lp
                                                                   "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                   "leftMargin" "I")))
                                        (setq pos (dex-add-int (dex-add-int x w)
                                                    (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                      "rightMargin" "I")))))
                                    (dex-invoke-virtual c "Landroid/view/View;" "layout" "(IIII)V" x y
                                      (dex-add-int x w) (dex-add-int y h)))))))))))))))))))
  (:method "shouldDelayChildPressedState" "()Z" () (:public) (java-return 0))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/LinearLayout$LayoutParams;"
  (:super "Landroid/view/ViewGroup$MarginLayoutParams;" :access (:public :static)
    :source "android/widget/LinearLayout.java" :outer "Landroid/widget/LinearLayout;")
  (:field "weight" "F" (:public))
  (:field "gravity" "I" (:public))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (c attrs) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" c attrs)
    (java-set-field "gravity" "I" -1)
    (when (dex-if-nez attrs)
      (progn
        (java-set-field "weight" "F"
          (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeFloatValue"
            "(Ljava/lang/String;Ljava/lang/String;F)F"
            (dex-sget-object "Landroid/widget/LinearLayout;" "NS" "Ljava/lang/String;")
            (dex-const-string "layout_weight") (dex-int-to-float 0)))
        (java-set-field "gravity" "I"
          (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
            "(Ljava/lang/String;Ljava/lang/String;I)I"
            (dex-sget-object "Landroid/widget/LinearLayout;" "NS" "Ljava/lang/String;")
            (dex-const-string "layout_gravity") -1)))))
  (:method "<init>" "(II)V" (width height) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>" "(II)V" width height)
    (java-set-field "gravity" "I" -1))
  (:method "<init>" "(IIF)V" (width height weight) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>" "(II)V" width height)
    (java-set-field "gravity" "I" -1)
    (java-set-field "weight" "F" weight))
  (:method "<init>" "(Landroid/view/ViewGroup$LayoutParams;)V" (p) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$LayoutParams;)V" p)
    (java-set-field "gravity" "I" -1))
  (:method "<init>" "(Landroid/view/ViewGroup$MarginLayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$MarginLayoutParams;)V" source)
    (java-set-field "gravity" "I" -1))
  (:method "<init>" "(Landroid/widget/LinearLayout$LayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$MarginLayoutParams;)V" source)
    (java-set-field "gravity" "I" -1)
    (java-set-field "weight" "F" (dex-iget source :self "weight" "F"))
    (java-set-field "gravity" "I" (dex-iget source :self "gravity" "I"))))
(java-class "Landroid/widget/ListAdapter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/Adapter;") :access (:public :abstract :interface)
    :source "android/widget/ListAdapter.java")
  (:method "areAllItemsEnabled" "()Z" () (:public :abstract))
  (:method "isEnabled" "(I)Z" (position) (:public :abstract)))
(java-class "Landroid/widget/ListPopupWindow;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/ListPopupWindow.java")
  (:field "POSITION_PROMPT_ABOVE" "I" (:public :static :final) 0)
  (:field "POSITION_PROMPT_BELOW" "I" (:public :static :final) 1)
  (:field "MATCH_PARENT" "I" (:public :static :final) -1)
  (:field "WRAP_CONTENT" "I" (:public :static :final) -2)
  (:field "INPUT_METHOD_FROM_FOCUSABLE" "I" (:public :static :final) 0)
  (:field "INPUT_METHOD_NEEDED" "I" (:public :static :final) 1)
  (:field "INPUT_METHOD_NOT_NEEDED" "I" (:public :static :final) 2)
  (:field "popup" "Landroid/widget/PopupWindow;" (:private :final))
  (:field "list" "Landroid/widget/ListView;" (:private :final))
  (:field "adapter" "Landroid/widget/ListAdapter;" (:private))
  (:field "anchor" "Landroid/view/View;" (:private))
  (:field "promptView" "Landroid/view/View;" (:private))
  (:field "width" "I" (:private))
  (:field "height" "I" (:private))
  (:field "horizontalOffset" "I" (:private))
  (:field "verticalOffset" "I" (:private))
  (:field "promptPosition" "I" (:private))
  (:field "gravity" "I" (:private))
  (:field "selection" "I" (:private))
  (:field "modal" "Z" (:private))
  (:field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;" (:private))
  (:field "itemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "width" "I" (dex-sget :self "WRAP_CONTENT" "I"))
    (java-set-field "height" "I" (dex-sget :self "WRAP_CONTENT" "I"))
    (java-set-field "promptPosition" "I" (dex-sget :self "POSITION_PROMPT_ABOVE" "I"))
    (java-set-field "selection" "I" -1)
    (java-set-field "popup" "Landroid/widget/PopupWindow;"
      (java-new "Landroid/widget/PopupWindow;" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
        context attrs def-style-attr def-style-res))
    (java-set-field "list" "Landroid/widget/ListView;"
      (java-new "Landroid/widget/ListView;" "(Landroid/content/Context;)V" context))
    (dex-invoke-virtual (java-field "list" "Landroid/widget/ListView;") "Landroid/widget/ListView;"
      "setOnItemClickListener" "(Landroid/widget/AdapterView$OnItemClickListener;)V"
      (dex-invoke-custom "Landroid/widget/AdapterView$OnItemClickListener;" "onItemClick"
        "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V"
        (:invoke-direct :self "lambda$new$0" "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V") this))
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setContentView" "(Landroid/view/View;)V" (java-field "list" "Landroid/widget/ListView;")))
  (:method "setAdapter" "(Landroid/widget/ListAdapter;)V" (adapter) (:public)
    (java-set-field "adapter" "Landroid/widget/ListAdapter;" adapter)
    (dex-invoke-virtual (java-field "list" "Landroid/widget/ListView;") "Landroid/widget/ListView;"
      "setAdapter" "(Landroid/widget/ListAdapter;)V" adapter))
  (:method "setPromptPosition" "(I)V" (position) (:public) (java-set-field "promptPosition" "I" position))
  (:method "getPromptPosition" "()I" () (:public) (java-return (java-field "promptPosition" "I")))
  (:method "setPromptView" "(Landroid/view/View;)V" (prompt) (:public)
    (java-set-field "promptView" "Landroid/view/View;" prompt))
  (:method "setModal" "(Z)V" (modal) (:public)
    (java-set-field "modal" "Z" modal)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setFocusable" "(Z)V" modal))
  (:method "isModal" "()Z" () (:public) (java-return (java-field "modal" "Z")))
  (:method "setSoftInputMode" "(I)V" (mode) (:public)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setSoftInputMode" "(I)V" mode))
  (:method "getSoftInputMode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                   "Landroid/widget/PopupWindow;" "getSoftInputMode" "()I")))
  (:method "setListSelector" "(Landroid/graphics/drawable/Drawable;)V" (selector) (:public))
  (:method "getBackground" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                   "Landroid/widget/PopupWindow;" "getBackground" "()Landroid/graphics/drawable/Drawable;")))
  (:method "setBackgroundDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setBackgroundDrawable" "(Landroid/graphics/drawable/Drawable;)V" d))
  (:method "setAnimationStyle" "(I)V" (animation-style) (:public)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setAnimationStyle" "(I)V" animation-style))
  (:method "getAnimationStyle" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                   "Landroid/widget/PopupWindow;" "getAnimationStyle" "()I")))
  (:method "getAnchorView" "()Landroid/view/View;" () (:public)
    (java-return (java-field "anchor" "Landroid/view/View;")))
  (:method "setAnchorView" "(Landroid/view/View;)V" (anchor) (:public)
    (java-set-field "anchor" "Landroid/view/View;" anchor))
  (:method "getHorizontalOffset" "()I" () (:public) (java-return (java-field "horizontalOffset" "I")))
  (:method "setHorizontalOffset" "(I)V" (offset) (:public) (java-set-field "horizontalOffset" "I" offset))
  (:method "getVerticalOffset" "()I" () (:public) (java-return (java-field "verticalOffset" "I")))
  (:method "setVerticalOffset" "(I)V" (offset) (:public) (java-set-field "verticalOffset" "I" offset))
  (:method "setDropDownGravity" "(I)V" (gravity) (:public) (java-set-field "gravity" "I" gravity))
  (:method "getWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "setWidth" "(I)V" (width) (:public) (java-set-field "width" "I" width))
  (:method "setContentWidth" "(I)V" (width) (:public)
    (let ((bg (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                "Landroid/widget/PopupWindow;" "getBackground" "()Landroid/graphics/drawable/Drawable;")))
      (when (dex-if-eqz bg) (progn (java-set-field "width" "I" width) (java-return)))
      (let ((pad (java-new "Landroid/graphics/Rect;" "()V")))
        (dex-invoke-virtual bg "Landroid/graphics/drawable/Drawable;" "getPadding"
          "(Landroid/graphics/Rect;)Z" pad)
        (java-set-field "width" "I"
          (dex-add-int
            (dex-add-int (dex-iget pad "Landroid/graphics/Rect;" "left" "I")
              (dex-iget pad "Landroid/graphics/Rect;" "right" "I")) width)))))
  (:method "getHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "setHeight" "(I)V" (height) (:public)
    (when (and
            (and (dex-if-ltz height) (dex-if-ne height (dex-sget :self "WRAP_CONTENT" "I")))
            (dex-if-ne height (dex-sget :self "MATCH_PARENT" "I")))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "Invalid height. Must be a positive value, MATCH_PARENT, or WRAP_CONTENT."))))
    (java-set-field "height" "I" height))
  (:method "setOnItemClickListener" "(Landroid/widget/AdapterView$OnItemClickListener;)V" (l) (:public)
    (java-set-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;" l))
  (:method "setOnItemSelectedListener" "(Landroid/widget/AdapterView$OnItemSelectedListener;)V" (l) (:public)
    (java-set-field "itemSelectedListener" "Landroid/widget/AdapterView$OnItemSelectedListener;" l))
  (:method "show" "()V" () (:public)
    (when (dex-if-eqz (java-field "anchor" "Landroid/view/View;")) (java-return))
    (let ((w (if (dex-if-eq (java-field "width" "I") (dex-sget :self "WRAP_CONTENT" "I"))
               (dex-invoke-virtual (java-field "anchor" "Landroid/view/View;") "Landroid/view/View;"
                 "getWidth" "()I")
               (java-field "width" "I"))))
      (let ((h (java-field "height" "I")))
        (when (dex-if-eq (java-field "height" "I") (dex-sget :self "WRAP_CONTENT" "I"))
          (let ((most (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                        "Landroid/widget/PopupWindow;" "getMaxAvailableHeight" "(Landroid/view/View;I)I"
                        (java-field "anchor" "Landroid/view/View;") (java-field "verticalOffset" "I"))))
            (let ((across (if (dex-if-gtz w)
                            (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" w
                              (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                            (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                              (dex-iget
                                (dex-invoke-static "Lsnx/android/Device;" "metrics"
                                  "()Landroid/util/DisplayMetrics;") "Landroid/util/DisplayMetrics;"
                                "widthPixels" "I") (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I")))))
              (dex-invoke-virtual (java-field "list" "Landroid/widget/ListView;") "Landroid/widget/ListView;"
                "measure" "(II)V" across
                (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                  (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" most 0)
                  (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I")))
              (setq h (dex-invoke-virtual (java-field "list" "Landroid/widget/ListView;")
                        "Landroid/widget/ListView;" "getMeasuredHeight" "()I")))))
        (when (dex-if-nez (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                            "Landroid/widget/PopupWindow;" "isShowing" "()Z"))
          (progn
            (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
              "Landroid/widget/PopupWindow;" "update" "(Landroid/view/View;IIII)V"
              (java-field "anchor" "Landroid/view/View;") (java-field "horizontalOffset" "I")
              (java-field "verticalOffset" "I") w h)
            (java-return)))
        (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
          "setWidth" "(I)V" w)
        (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
          "setHeight" "(I)V" h)
        (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
          "showAsDropDown" "(Landroid/view/View;III)V" (java-field "anchor" "Landroid/view/View;")
          (java-field "horizontalOffset" "I") (java-field "verticalOffset" "I") (java-field "gravity" "I"))
        (when (dex-if-gez (java-field "selection" "I"))
          (dex-invoke-virtual (java-field "list" "Landroid/widget/ListView;") "Landroid/widget/ListView;"
            "setSelection" "(I)V" (java-field "selection" "I"))))))
  (:method "dismiss" "()V" () (:public)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "dismiss" "()V"))
  (:method "setOnDismissListener" "(Landroid/widget/PopupWindow$OnDismissListener;)V" (listener) (:public)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setOnDismissListener" "(Landroid/widget/PopupWindow$OnDismissListener;)V" listener))
  (:method "setInputMethodMode" "(I)V" (mode) (:public)
    (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;") "Landroid/widget/PopupWindow;"
      "setInputMethodMode" "(I)V" mode))
  (:method "getInputMethodMode" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                   "Landroid/widget/PopupWindow;" "getInputMethodMode" "()I")))
  (:method "setSelection" "(I)V" (position) (:public)
    (java-set-field "selection" "I" position)
    (when (dex-if-nez (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                        "Landroid/widget/PopupWindow;" "isShowing" "()Z"))
      (dex-invoke-virtual (java-field "list" "Landroid/widget/ListView;") "Landroid/widget/ListView;"
        "setSelection" "(I)V" position)))
  (:method "clearListSelection" "()V" () (:public) (java-set-field "selection" "I" -1))
  (:method "isShowing" "()Z" () (:public)
    (java-return (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                   "Landroid/widget/PopupWindow;" "isShowing" "()Z")))
  (:method "isInputMethodNotNeeded" "()Z" () (:public)
    (java-return (b2i (dex-if-eq
                        (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                          "Landroid/widget/PopupWindow;" "getInputMethodMode" "()I")
                        (dex-sget :self "INPUT_METHOD_NOT_NEEDED" "I")))))
  (:method "performItemClick" "(I)Z" (position) (:public)
    (when (or
            (or
              (not (dex-if-nez (dex-invoke-virtual this :self "isShowing" "()Z")))
              (dex-if-eqz (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")))
            (dex-if-eqz (java-field "adapter" "Landroid/widget/ListAdapter;")))
      (java-return 0))
    (dex-invoke-interface (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")
      "Landroid/widget/AdapterView$OnItemClickListener;" "onItemClick"
      "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" (java-field "list" "Landroid/widget/ListView;") 0
      position (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                 "Landroid/widget/ListAdapter;" "getItemId" "(I)J" position))
    (java-return 1))
  (:method "getSelectedItem" "()Ljava/lang/Object;" () (:public)
    (java-return (if (and
                       (and
                         (dex-if-nez (dex-invoke-virtual this :self "isShowing" "()Z"))
                         (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;")))
                       (dex-if-gez (java-field "selection" "I")))
                   (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                     "Landroid/widget/ListAdapter;" "getItem" "(I)Ljava/lang/Object;"
                     (java-field "selection" "I"))
                   0)))
  (:method "getSelectedItemPosition" "()I" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual this :self "isShowing" "()Z"))
                   (java-field "selection" "I")
                   -1)))
  (:method "getSelectedItemId" "()J" () (:public)
    (java-return (if (and
                       (and
                         (dex-if-nez (dex-invoke-virtual this :self "isShowing" "()Z"))
                         (dex-if-nez (java-field "adapter" "Landroid/widget/ListAdapter;")))
                       (dex-if-gez (java-field "selection" "I")))
                   (dex-invoke-interface (java-field "adapter" "Landroid/widget/ListAdapter;")
                     "Landroid/widget/ListAdapter;" "getItemId" "(I)J" (java-field "selection" "I"))
                   (dex-sget-wide "Ljava/lang/Long;" "MIN_VALUE" "J"))))
  (:method "getSelectedView" "()Landroid/view/View;" () (:public) (java-return 0))
  (:method "getListView" "()Landroid/widget/ListView;" () (:public)
    (java-return (if (dex-if-nez (dex-invoke-virtual (java-field "popup" "Landroid/widget/PopupWindow;")
                                   "Landroid/widget/PopupWindow;" "isShowing" "()Z"))
                   (java-field "list" "Landroid/widget/ListView;")
                   0)))
  (:method "createDragToOpenListener" "(Landroid/view/View;)Landroid/view/View$OnTouchListener;" (src)
      (:public)
    (java-return (dex-invoke-custom "Landroid/view/View$OnTouchListener;" "onTouch"
                   "(Landroid/view/View;Landroid/view/MotionEvent;)Z"
                   (:invoke-static :self "lambda$createDragToOpenListener$1"
                     "(Landroid/view/View;Landroid/view/MotionEvent;)Z"))))
  (:method "lambda$new$0" "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" (parent view position id)
      (:private :synthetic)
    (when (dex-if-nez (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;"))
      (dex-invoke-interface
        (java-field "itemClickListener" "Landroid/widget/AdapterView$OnItemClickListener;")
        "Landroid/widget/AdapterView$OnItemClickListener;" "onItemClick"
        "(Landroid/widget/AdapterView;Landroid/view/View;IJ)V" parent view position id)))
  (:method "lambda$createDragToOpenListener$1" "(Landroid/view/View;Landroid/view/MotionEvent;)Z" (v event)
      (:private :static :synthetic)
    (java-return 0)))
(java-class "Landroid/widget/ListView;"
  (:super "Landroid/widget/AbsListView;" :access (:public) :source "android/widget/ListView.java")
  (:field "headers" "Ljava/util/ArrayList;" (:private :final))
  (:field "footers" "Ljava/util/ArrayList;" (:private :final))
  (:field "userAdapter" "Landroid/widget/ListAdapter;" (:private))
  (:field "divider" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "dividerHeight" "I" (:private))
  (:field "headerDividers" "Z" (:private))
  (:field "footerDividers" "Z" (:private))
  (:field "itemsCanFocus" "Z" (:private))
  (:field "firstTop" "I" (:private))
  (:field "scrap" "Landroid/util/SparseArray;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsListView;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "headers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "footers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "headerDividers" "Z" 1)
    (java-set-field "footerDividers" "Z" 1)
    (java-set-field "scrap" "Landroid/util/SparseArray;" (java-new "Landroid/util/SparseArray;" "()V")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsListView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "headers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "footers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "headerDividers" "Z" 1)
    (java-set-field "footerDividers" "Z" 1)
    (java-set-field "scrap" "Landroid/util/SparseArray;" (java-new "Landroid/util/SparseArray;" "()V")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsListView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "headers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "footers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "headerDividers" "Z" 1)
    (java-set-field "footerDividers" "Z" 1)
    (java-set-field "scrap" "Landroid/util/SparseArray;" (java-new "Landroid/util/SparseArray;" "()V")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsListView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "headers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "footers" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "headerDividers" "Z" 1)
    (java-set-field "footerDividers" "Z" 1)
    (java-set-field "scrap" "Landroid/util/SparseArray;" (java-new "Landroid/util/SparseArray;" "()V")))
  (:method "addHeaderView" "(Landroid/view/View;Ljava/lang/Object;Z)V" (v data is-selectable) (:public)
    (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-direct this :self "info"
        "(Landroid/view/View;Ljava/lang/Object;Z)Landroid/widget/ListView$FixedViewInfo;" v data is-selectable))
    (dex-invoke-direct this :self "wrap" "()V"))
  (:method "addHeaderView" "(Landroid/view/View;)V" (v) (:public)
    (dex-invoke-virtual this :self "addHeaderView" "(Landroid/view/View;Ljava/lang/Object;Z)V" v 0 1))
  (:method "getHeaderViewsCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "removeHeaderView" "(Landroid/view/View;)Z" (v) (:public)
    (java-return (dex-invoke-direct this :self "remove" "(Ljava/util/ArrayList;Landroid/view/View;)Z"
                   (java-field "headers" "Ljava/util/ArrayList;") v)))
  (:method "addFooterView" "(Landroid/view/View;Ljava/lang/Object;Z)V" (v data is-selectable) (:public)
    (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-direct this :self "info"
        "(Landroid/view/View;Ljava/lang/Object;Z)Landroid/widget/ListView$FixedViewInfo;" v data is-selectable))
    (dex-invoke-direct this :self "wrap" "()V"))
  (:method "addFooterView" "(Landroid/view/View;)V" (v) (:public)
    (dex-invoke-virtual this :self "addFooterView" "(Landroid/view/View;Ljava/lang/Object;Z)V" v 0 1))
  (:method "getFooterViewsCount" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                   "size" "()I")))
  (:method "removeFooterView" "(Landroid/view/View;)Z" (v) (:public)
    (java-return (dex-invoke-direct this :self "remove" "(Ljava/util/ArrayList;Landroid/view/View;)Z"
                   (java-field "footers" "Ljava/util/ArrayList;") v)))
  (:method "info" "(Landroid/view/View;Ljava/lang/Object;Z)Landroid/widget/ListView$FixedViewInfo;"
      (v data selectable) (:private)
    (let ((i (java-new "Landroid/widget/ListView$FixedViewInfo;" "(Landroid/widget/ListView;)V" this)))
      (dex-iput-object i "Landroid/widget/ListView$FixedViewInfo;" "view" "Landroid/view/View;" v)
      (dex-iput-object i "Landroid/widget/ListView$FixedViewInfo;" "data" "Ljava/lang/Object;" data)
      (dex-iput-boolean i "Landroid/widget/ListView$FixedViewInfo;" "isSelectable" "Z" selectable)
      (java-return i)))
  (:method "remove" "(Ljava/util/ArrayList;Landroid/view/View;)Z" (list v) (:private)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual list "Ljava/util/ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-eq
                (dex-iget-object
                  (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
                    (dex-invoke-virtual list "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                  "Landroid/widget/ListView$FixedViewInfo;" "view" "Landroid/view/View;") v)
          (progn
            (dex-check-cast "Landroid/widget/ListView$FixedViewInfo;"
              (dex-invoke-virtual list "Ljava/util/ArrayList;" "remove" "(I)Ljava/lang/Object;" i))
            (dex-invoke-direct this :self "wrap" "()V")
            (java-return 1)))))
    (java-return 0))
  (:method "wrap" "()V" () (:private)
    (when (dex-if-eqz (java-field "userAdapter" "Landroid/widget/ListAdapter;")) (java-return))
    (let ((a (if (and
                   (dex-if-nez (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "isEmpty" "()Z"))
                   (dex-if-nez (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "isEmpty" "()Z")))
               (java-field "userAdapter" "Landroid/widget/ListAdapter;")
               (java-new "Landroid/widget/HeaderViewListAdapter;"
                 "(Ljava/util/ArrayList;Ljava/util/ArrayList;Landroid/widget/ListAdapter;)V"
                 (java-field "headers" "Ljava/util/ArrayList;") (java-field "footers" "Ljava/util/ArrayList;")
                 (java-field "userAdapter" "Landroid/widget/ListAdapter;")))))
      (if (dex-if-ne a (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                         "Landroid/widget/ListAdapter;"))
        (dex-invoke-super this "Landroid/widget/AbsListView;" "setAdapter" "(Landroid/widget/ListAdapter;)V" a)
        (progn
          (dex-invoke-virtual this :self "requestLayout" "()V")
          (dex-invoke-virtual this :self "invalidate" "()V")))))
  (:method "getAdapter" "()Landroid/widget/ListAdapter;" () (:public)
    (java-return (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                   "Landroid/widget/ListAdapter;")))
  (:method "setAdapter" "(Landroid/widget/ListAdapter;)V" (adapter) (:public)
    (java-set-field "userAdapter" "Landroid/widget/ListAdapter;" adapter)
    (dex-invoke-virtual (java-field "scrap" "Landroid/util/SparseArray;") "Landroid/util/SparseArray;" "clear"
      "()V")
    (java-set-field "firstTop" "I" 0)
    (dex-invoke-super this "Landroid/widget/AbsListView;" "setAdapter" "(Landroid/widget/ListAdapter;)V"
      (if (or
            (dex-if-eqz adapter)
            (and
              (dex-if-nez (dex-invoke-virtual (java-field "headers" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "isEmpty" "()Z"))
              (dex-if-nez (dex-invoke-virtual (java-field "footers" "Ljava/util/ArrayList;")
                            "Ljava/util/ArrayList;" "isEmpty" "()Z"))))
        adapter
        (java-new "Landroid/widget/HeaderViewListAdapter;"
          "(Ljava/util/ArrayList;Ljava/util/ArrayList;Landroid/widget/ListAdapter;)V"
          (java-field "headers" "Ljava/util/ArrayList;") (java-field "footers" "Ljava/util/ArrayList;")
          adapter))))
  (:method "setSelection" "(I)V" (position) (:public)
    (when (or
            (or
              (dex-if-eqz (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                            "Landroid/widget/ListAdapter;"))
              (dex-if-ltz position))
            (dex-if-ge position (dex-invoke-interface
                                  (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                                    "Landroid/widget/ListAdapter;") "Landroid/widget/ListAdapter;" "getCount"
                                  "()I")))
      (java-return))
    (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I" position)
    (java-set-field "firstTop" "I" 0)
    (dex-iput this "Landroid/widget/AdapterView;" "selectedPosition" "I" position)
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V")
    (dex-invoke-virtual this :self "fireSelected" "()V"))
  (:method "setDivider" "(Landroid/graphics/drawable/Drawable;)V" (divider) (:public)
    (java-set-field "divider" "Landroid/graphics/drawable/Drawable;" divider)
    (when (and
            (dex-if-nez divider)
            (dex-if-gtz (dex-invoke-virtual divider "Landroid/graphics/drawable/Drawable;"
                          "getIntrinsicHeight" "()I")))
      (java-set-field "dividerHeight" "I"
        (dex-invoke-virtual divider "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I")))
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getDivider" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "divider" "Landroid/graphics/drawable/Drawable;")))
  (:method "setDividerHeight" "(I)V" (height) (:public)
    (java-set-field "dividerHeight" "I" height)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getDividerHeight" "()I" () (:public) (java-return (java-field "dividerHeight" "I")))
  (:method "setHeaderDividersEnabled" "(Z)V" (enabled) (:public)
    (java-set-field "headerDividers" "Z" enabled))
  (:method "areHeaderDividersEnabled" "()Z" () (:public) (java-return (java-field "headerDividers" "Z")))
  (:method "setFooterDividersEnabled" "(Z)V" (enabled) (:public)
    (java-set-field "footerDividers" "Z" enabled))
  (:method "areFooterDividersEnabled" "()Z" () (:public) (java-return (java-field "footerDividers" "Z")))
  (:method "setItemsCanFocus" "(Z)V" (items-can-focus) (:public)
    (java-set-field "itemsCanFocus" "Z" items-can-focus))
  (:method "getItemsCanFocus" "()Z" () (:public) (java-return (java-field "itemsCanFocus" "Z")))
  (:method "obtain" "(I)Landroid/view/View;" (position) (:private)
    :form
    (let ((l 0))
      (block method
        (let ((type (dex-invoke-interface
                      (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                        "Landroid/widget/ListAdapter;") "Landroid/widget/ListAdapter;" "getItemViewType"
                      "(I)I" position)))
          (let ((q (if (dex-if-gez type)
                     (dex-check-cast "Ljava/util/ArrayDeque;"
                       (dex-invoke-virtual (java-field "scrap" "Landroid/util/SparseArray;")
                         "Landroid/util/SparseArray;" "get" "(I)Ljava/lang/Object;" type))
                     0)))
            (let ((v (dex-invoke-interface
                       (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                         "Landroid/widget/ListAdapter;") "Landroid/widget/ListAdapter;" "getView"
                       "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;" position
                       (if (dex-if-nez q)
                         (dex-check-cast "Landroid/view/View;"
                           (dex-invoke-virtual q "Ljava/util/ArrayDeque;" "poll" "()Ljava/lang/Object;"))
                         0) this)))
              (let ((p (dex-invoke-virtual v "Landroid/view/View;" "getLayoutParams"
                         "()Landroid/view/ViewGroup$LayoutParams;")))
                (let ((lp (if (dex-if-eqz p)
                            (dex-check-cast "Landroid/widget/AbsListView$LayoutParams;"
                              (dex-invoke-virtual this :self "generateDefaultLayoutParams"
                                "()Landroid/view/ViewGroup$LayoutParams;"))
                            (if (java-instance l "Landroid/widget/AbsListView$LayoutParams;" p)
                              l
                              (java-new "Landroid/widget/AbsListView$LayoutParams;"
                                "(Landroid/view/ViewGroup$LayoutParams;)V" p)))))
                  (dex-iput lp "Landroid/widget/AbsListView$LayoutParams;" "viewType" "I" type)
                  (dex-invoke-virtual v "Landroid/view/View;" "setLayoutParams"
                    "(Landroid/view/ViewGroup$LayoutParams;)V" lp)
                  (java-return v)))))))))
  (:method "recycle" "(Landroid/view/View;)V" (v) (:private)
    (let ((type (dex-iget
                  (dex-check-cast "Landroid/widget/AbsListView$LayoutParams;"
                    (dex-invoke-virtual v "Landroid/view/View;" "getLayoutParams"
                      "()Landroid/view/ViewGroup$LayoutParams;")) "Landroid/widget/AbsListView$LayoutParams;"
                  "viewType" "I")))
      (when (dex-if-ltz type) (java-return))
      (let ((q (dex-check-cast "Ljava/util/ArrayDeque;"
                 (dex-invoke-virtual (java-field "scrap" "Landroid/util/SparseArray;")
                   "Landroid/util/SparseArray;" "get" "(I)Ljava/lang/Object;" type))))
        (when (dex-if-eqz q)
          (dex-invoke-virtual (java-field "scrap" "Landroid/util/SparseArray;") "Landroid/util/SparseArray;"
            "put" "(ILjava/lang/Object;)V" type (setq q (java-new "Ljava/util/ArrayDeque;" "()V"))))
        (dex-invoke-virtual q "Ljava/util/ArrayDeque;" "add" "(Ljava/lang/Object;)Z" v))))
  (:method "measureItem" "(Landroid/view/View;I)V" (v width-spec) (:private)
    (let ((lp (dex-invoke-virtual v "Landroid/view/View;" "getLayoutParams"
                "()Landroid/view/ViewGroup$LayoutParams;")))
      (let ((ws (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I" width-spec
                  (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                    (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                  (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "width" "I"))))
        (let ((hs (if (dex-if-gtz (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "height" "I"))
                    (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                      (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "height" "I")
                      (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                    (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" 0
                      (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")))))
          (dex-invoke-virtual v "Landroid/view/View;" "measure" "(II)V" ws hs)))))
  (:method "itemHeight" "(I)I" (position) (:private)
    (let ((v (dex-invoke-direct this :self "obtain" "(I)Landroid/view/View;" position)))
      (dex-invoke-direct this :self "measureItem" "(Landroid/view/View;I)V" v
        (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
          (dex-invoke-virtual this :self "getWidth" "()I")
          (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I")))
      (let ((h (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredHeight" "()I")))
        (dex-invoke-direct this :self "recycle" "(Landroid/view/View;)V" v)
        (java-return h))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((count (if (dex-if-nez (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                                   "Landroid/widget/ListAdapter;"))
                   (dex-invoke-interface
                     (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                       "Landroid/widget/ListAdapter;") "Landroid/widget/ListAdapter;" "getCount" "()I")
                   0)))
      (let ((wmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" width-measure-spec)))
        (let ((hmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" height-measure-spec)))
          (let ((width (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I"
                         width-measure-spec)))
            (let ((height (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I"
                            height-measure-spec)))
              (let ((child-width 0))
                (let ((total (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                               (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
                  (when (and
                          (dex-if-gtz count)
                          (or
                            (dex-if-eq wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))
                            (dex-if-ne hmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
                    (let ((limit (if (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST"
                                                        "I"))
                                   height
                                   (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))))
                      (let* ((i 0))
                        (java-loop ((and (dex-if-lt i count) (dex-if-lt total limit))
                                    (setq i (dex-add-int i 1)))
                          (let ((v (dex-invoke-direct this :self "obtain" "(I)Landroid/view/View;" i)))
                            (dex-invoke-direct this :self "measureItem" "(Landroid/view/View;I)V" v
                              (if (dex-if-eq wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED"
                                                     "I"))
                                width-measure-spec
                                (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                                  width (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
                            (setq child-width (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" child-width
                                                (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredWidth"
                                                  "()I")))
                            (setq total (dex-add-int total (dex-add-int
                                                             (dex-invoke-virtual v "Landroid/view/View;"
                                                               "getMeasuredHeight" "()I")
                                                             (if (dex-if-gtz i)
                                                               (java-field "dividerHeight" "I")
                                                               0))))
                            (dex-invoke-direct this :self "recycle" "(Landroid/view/View;)V" v)
                            (when (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED"
                                                     "I"))
                              (return-from break)))))))
                  (when (dex-if-eq wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))
                    (setq width (dex-add-int
                                  (dex-add-int child-width (dex-invoke-virtual this :self "getPaddingLeft"
                                                             "()I"))
                                  (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
                  (if (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))
                    (setq height (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" total height))
                    (when (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))
                      (setq height total)))
                  (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
                    (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" width
                      (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I"))
                    (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" height
                      (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))))))))))
  (:method "onLayout" "(ZIIII)V" (changed l t% r b) (:protected)
    (dex-invoke-virtual this :self "layoutChildren" "()V"))
  (:method "layoutChildren" "()V" () (:protected)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-direct this :self "recycle" "(Landroid/view/View;)V"
          (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i))))
    (dex-invoke-virtual this :self "removeAllViewsInLayout" "()V")
    (let ((count (if (dex-if-nez (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                                   "Landroid/widget/ListAdapter;"))
                   (dex-invoke-interface
                     (dex-iget-object this "Landroid/widget/AbsListView;" "mAdapter"
                       "Landroid/widget/ListAdapter;") "Landroid/widget/ListAdapter;" "getCount" "()I")
                   0)))
      (when (dex-if-eqz count)
        (progn
          (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I" 0)
          (java-set-field "firstTop" "I" 0)
          (dex-invoke-virtual this :self "reportScroll" "()V")
          (java-return)))
      (let ((top (dex-invoke-virtual this :self "getPaddingTop" "()I")))
        (let ((bottom (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
                        (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
          (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I"
            (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
              (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I") (dex-sub-int count 1))))
          (java-loop ((and
                        (dex-if-gtz (java-field "firstTop" "I"))
                        (dex-if-gtz (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))))
            (java-set-field "firstTop" "I"
              (dex-sub-int (java-field "firstTop" "I")
                (dex-add-int
                  (dex-invoke-direct this :self "itemHeight" "(I)I"
                    (let* ((%old-6 (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))
                           (%new-7 (dex-sub-int %old-6 1)))
                      (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I" %new-7)
                      %new-7)) (java-field "dividerHeight" "I")))))
          (java-loop ((dex-if-lt (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I")
                        (dex-sub-int count 1)))
            (let ((h (dex-add-int
                       (dex-invoke-direct this :self "itemHeight" "(I)I"
                         (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))
                       (java-field "dividerHeight" "I"))))
              (when (dex-if-gtz (dex-add-int (java-field "firstTop" "I") h)) (return-from break))
              (java-set-field "firstTop" "I" (dex-add-int (java-field "firstTop" "I") h))
              (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I"
                (dex-add-int (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I") 1))))
          (when (and
                  (dex-if-eqz (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))
                  (dex-if-gtz (java-field "firstTop" "I")))
            (java-set-field "firstTop" "I" 0))
          (let ((width-spec (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                              (dex-invoke-virtual this :self "getWidth" "()I")
                              (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
            (let ((y (dex-add-int top (java-field "firstTop" "I"))))
              (let ((pos (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I")))
                (java-loop ((and (dex-if-lt pos count) (dex-if-lt y bottom)) (setq pos (dex-add-int pos 1)))
                  (let ((v (dex-invoke-direct this :self "obtain" "(I)Landroid/view/View;" pos)))
                    (dex-invoke-direct this :self "measureItem" "(Landroid/view/View;I)V" v width-spec)
                    (dex-invoke-direct this :self "place" "(Landroid/view/View;II)V" v -1 y)
                    (setq y (dex-add-int y (dex-add-int
                                             (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredHeight"
                                               "()I") (java-field "dividerHeight" "I"))))))
                (let ((gap (dex-sub-int bottom (dex-sub-int y (java-field "dividerHeight" "I")))))
                  (when (and
                          (and (dex-if-eq pos count) (dex-if-gtz gap))
                          (or
                            (dex-if-gtz (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))
                            (dex-if-ltz (java-field "firstTop" "I"))))
                    (progn
                      (let* ((i-2 0))
                        (java-loop ((dex-if-lt i-2 (dex-invoke-virtual this :self "getChildCount" "()I"))
                                    (setq i-2 (dex-add-int i-2 1)))
                          (dex-invoke-virtual
                            (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i-2)
                            "Landroid/view/View;" "offsetTopAndBottom" "(I)V" gap)))
                      (java-loop ((and
                                    (dex-if-gt
                                      (dex-invoke-virtual
                                        (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                                        "Landroid/view/View;" "getTop" "()I") top)
                                    (dex-if-gtz (dex-iget this "Landroid/widget/AdapterView;" "firstPosition"
                                                  "I"))))
                        (let ((v-2 (dex-invoke-direct this :self "obtain" "(I)Landroid/view/View;"
                                     (let* ((%old-19 (dex-iget this "Landroid/widget/AdapterView;"
                                                       "firstPosition" "I"))
                                            (%new-20 (dex-sub-int %old-19 1)))
                                       (dex-iput this "Landroid/widget/AdapterView;" "firstPosition" "I"
                                         %new-20)
                                       %new-20))))
                          (dex-invoke-direct this :self "measureItem" "(Landroid/view/View;I)V" v-2 width-spec)
                          (dex-invoke-direct this :self "place" "(Landroid/view/View;II)V" v-2 0
                            (dex-sub-int
                              (dex-sub-int
                                (dex-invoke-virtual
                                  (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                                  "Landroid/view/View;" "getTop" "()I") (java-field "dividerHeight" "I"))
                              (dex-invoke-virtual v-2 "Landroid/view/View;" "getMeasuredHeight" "()I")))))
                      (let ((over (dex-sub-int
                                    (dex-invoke-virtual
                                      (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                                      "Landroid/view/View;" "getTop" "()I") top)))
                        (when (and
                                (dex-if-eqz (dex-iget this "Landroid/widget/AdapterView;" "firstPosition" "I"))
                                (dex-if-gtz over))
                          (let* ((i-3 0))
                            (java-loop ((dex-if-lt i-3 (dex-invoke-virtual this :self "getChildCount" "()I"))
                                        (setq i-3 (dex-add-int i-3 1)))
                              (dex-invoke-virtual
                                (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i-3)
                                "Landroid/view/View;" "offsetTopAndBottom" "(I)V" (dex-neg-int over))))))))
                  (java-set-field "firstTop" "I"
                    (dex-sub-int
                      (dex-invoke-virtual
                        (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                        "Landroid/view/View;" "getTop" "()I") top))
                  (dex-invoke-virtual this :self "refreshChecked" "()V")
                  (dex-invoke-virtual this :self "reportScroll" "()V")))))))))
  (:method "place" "(Landroid/view/View;II)V" (v index y) (:private)
    (dex-invoke-virtual this :self "addViewInLayout"
      "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;Z)Z" v index
      (dex-invoke-virtual v "Landroid/view/View;" "getLayoutParams" "()Landroid/view/ViewGroup$LayoutParams;")
      1)
    (let ((x (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
      (dex-invoke-virtual v "Landroid/view/View;" "layout" "(IIII)V" x y
        (dex-add-int x (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredWidth" "()I"))
        (dex-add-int y (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredHeight" "()I")))))
  (:method "scrollContentBy" "(I)V" (dy) ()
    (when (or (dex-if-eqz dy) (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I")))
      (java-return))
    (java-set-field "firstTop" "I" (dex-sub-int (java-field "firstTop" "I") dy))
    (dex-invoke-virtual this :self "layoutChildren" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "dispatchDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected)
    (dex-invoke-super this "Landroid/widget/AbsListView;" "dispatchDraw" "(Landroid/graphics/Canvas;)V" canvas)
    (when (or
            (dex-if-eqz (java-field "divider" "Landroid/graphics/drawable/Drawable;"))
            (dex-if-lez (java-field "dividerHeight" "I")))
      (java-return))
    (let* ((i 0))
      (java-loop ((dex-if-lt (dex-add-int i 1) (dex-invoke-virtual this :self "getChildCount" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((y (dex-invoke-virtual (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)
                   "Landroid/view/View;" "getBottom" "()I")))
          (dex-invoke-virtual (java-field "divider" "Landroid/graphics/drawable/Drawable;")
            "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V"
            (dex-invoke-virtual this :self "getPaddingLeft" "()I") y
            (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
              (dex-invoke-virtual this :self "getPaddingRight" "()I"))
            (dex-add-int y (java-field "dividerHeight" "I")))
          (dex-invoke-virtual (java-field "divider" "Landroid/graphics/drawable/Drawable;")
            "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V" canvas)))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/ListView$FixedViewInfo;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/ListView.java"
    :outer "Landroid/widget/ListView;")
  (:field "this$0" "Landroid/widget/ListView;" (:final :synthetic))
  (:field "view" "Landroid/view/View;" (:public))
  (:field "data" "Ljava/lang/Object;" (:public))
  (:field "isSelectable" "Z" (:public))
  (:method "<init>" "(Landroid/widget/ListView;)V" (%outer) (:public :constructor)
    (java-set-field "this$0" "Landroid/widget/ListView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")))
(java-class "Landroid/widget/Magnifier;"
  (:super "Ljava/lang/Object;" :access (:public :final) :source "android/widget/Magnifier.java")
  (:field "SOURCE_BOUND_MAX_IN_SURFACE" "I" (:public :static :final) 0)
  (:field "SOURCE_BOUND_MAX_VISIBLE" "I" (:public :static :final) 1)
  (:field "width" "I" (:private :final))
  (:field "height" "I" (:private :final))
  (:method "<init>" "(Landroid/view/View;)V" (view) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "width" "I" 100)
    (java-set-field "height" "I" 48))
  (:method "show" "(FF)V" (source-center-x source-center-y) (:public))
  (:method "show" "(FFFF)V" (source-center-x source-center-y magnifier-center-x magnifier-center-y) (:public))
  (:method "dismiss" "()V" () (:public))
  (:method "update" "()V" () (:public))
  (:method "getWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "getHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "getSourceWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "getSourceHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "getZoom" "()F" () (:public) (java-return (dex-const-float #x3FA00000)))
  (:method "setZoom" "(F)V" (zoom) (:public))
  (:method "getPosition" "()Landroid/graphics/Point;" () (:public) (java-return 0))
  (:method "getSourcePosition" "()Landroid/graphics/Point;" () (:public) (java-return 0)))
(java-class "Landroid/widget/Magnifier$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/widget/Magnifier.java"
    :outer "Landroid/widget/Magnifier;")
  (:field "view" "Landroid/view/View;" (:private :final))
  (:method "<init>" "(Landroid/view/View;)V" (view) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "view" "Landroid/view/View;" view))
  (:method "setSize" "(II)Landroid/widget/Magnifier$Builder;" (width height) (:public) (java-return this))
  (:method "setInitialZoom" "(F)Landroid/widget/Magnifier$Builder;" (zoom) (:public) (java-return this))
  (:method "setElevation" "(F)Landroid/widget/Magnifier$Builder;" (elevation) (:public) (java-return this))
  (:method "setCornerRadius" "(F)Landroid/widget/Magnifier$Builder;" (corner-radius) (:public)
    (java-return this))
  (:method "setClippingEnabled" "(Z)Landroid/widget/Magnifier$Builder;" (clip) (:public) (java-return this))
  (:method "setDefaultSourceToMagnifierOffset" "(II)Landroid/widget/Magnifier$Builder;"
      (horizontal-offset vertical-offset) (:public)
    (java-return this))
  (:method "setOverlay" "(Landroid/graphics/drawable/Drawable;)Landroid/widget/Magnifier$Builder;" (overlay)
      (:public)
    (java-return this))
  (:method "setSourceBounds" "(IIII)Landroid/widget/Magnifier$Builder;" (left top right bottom) (:public)
    (java-return this))
  (:method "build" "()Landroid/widget/Magnifier;" () (:public)
    (java-return (java-new "Landroid/widget/Magnifier;" "(Landroid/view/View;)V"
                   (java-field "view" "Landroid/view/View;")))))
(java-class "Landroid/widget/MediaController;"
  (:super "Landroid/widget/FrameLayout;" :access (:public) :source "android/widget/MediaController.java")
  (:field "DEFAULT_TIMEOUT" "I" (:private :static :final) 3000)
  (:field "player" "Landroid/widget/MediaController$MediaPlayerControl;" (:private))
  (:field "showing" "Z" (:private))
  (:field "hide" "Ljava/lang/Runnable;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "hide" "Ljava/lang/Runnable;"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "hide" "()V") this)))
  (:method "<init>" "(Landroid/content/Context;Z)V" (context use-fast-forward) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "hide" "Ljava/lang/Runnable;"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "hide" "()V") this)))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Z)V" context 1))
  (:method "setMediaPlayer" "(Landroid/widget/MediaController$MediaPlayerControl;)V" (player) (:public)
    (java-set-field "player" "Landroid/widget/MediaController$MediaPlayerControl;" player))
  (:method "setAnchorView" "(Landroid/view/View;)V" (view) (:public))
  (:method "show" "()V" () (:public)
    (dex-invoke-virtual this :self "show" "(I)V" (dex-sget :self "DEFAULT_TIMEOUT" "I")))
  (:method "show" "(I)V" (timeout) (:public)
    (java-set-field "showing" "Z" 1)
    (dex-invoke-virtual this :self "removeCallbacks" "(Ljava/lang/Runnable;)Z"
      (java-field "hide" "Ljava/lang/Runnable;"))
    (when (dex-if-nez timeout)
      (dex-invoke-virtual this :self "postDelayed" "(Ljava/lang/Runnable;J)Z"
        (java-field "hide" "Ljava/lang/Runnable;") (dex-int-to-long timeout))))
  (:method "isShowing" "()Z" () (:public) (java-return (java-field "showing" "Z")))
  (:method "hide" "()V" () (:public)
    (dex-invoke-virtual this :self "removeCallbacks" "(Ljava/lang/Runnable;)Z"
      (java-field "hide" "Ljava/lang/Runnable;"))
    (java-set-field "showing" "Z" 0))
  (:method "setPrevNextListeners" "(Landroid/view/View$OnClickListener;Landroid/view/View$OnClickListener;)V"
      (next prev) (:public))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getActionMasked" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((3) case-5) (:default case-6))
          case-3
          (dex-invoke-virtual this :self "show" "(I)V" 0)
          (return-from break-1)
          case-4
          (dex-invoke-virtual this :self "show" "(I)V" (dex-sget :self "DEFAULT_TIMEOUT" "I"))
          (return-from break-1)
          case-5
          (dex-invoke-virtual this :self "hide" "()V")
          (return-from break-1)
          case-6
          (return-from break-1))))
    (java-return 1))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/MediaController$MediaPlayerControl;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/MediaController.java" :outer "Landroid/widget/MediaController;")
  (:method "start" "()V" () (:public :abstract))
  (:method "pause" "()V" () (:public :abstract))
  (:method "getDuration" "()I" () (:public :abstract))
  (:method "getCurrentPosition" "()I" () (:public :abstract))
  (:method "seekTo" "(I)V" (pos) (:public :abstract))
  (:method "isPlaying" "()Z" () (:public :abstract))
  (:method "getBufferPercentage" "()I" () (:public :abstract))
  (:method "canPause" "()Z" () (:public :abstract))
  (:method "canSeekBackward" "()Z" () (:public :abstract))
  (:method "canSeekForward" "()Z" () (:public :abstract))
  (:method "getAudioSessionId" "()I" () (:public :abstract)))
(java-class "Landroid/widget/MultiAutoCompleteTextView;"
  (:super "Landroid/widget/AutoCompleteTextView;" :access (:public)
    :source "android/widget/MultiAutoCompleteTextView.java")
  (:field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AutoCompleteTextView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "setTokenizer" "(Landroid/widget/MultiAutoCompleteTextView$Tokenizer;)V" (t%) (:public)
    (java-set-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;" t%))
  (:method "cursor" "()I" () (:private)
    (let ((end (dex-invoke-virtual this :self "getSelectionEnd" "()I")))
      (java-return (if (dex-if-ltz end)
                     (dex-invoke-interface
                       (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")
                       "Landroid/text/Editable;" "length" "()I")
                     end))))
  (:method "enoughToFilter" "()Z" () (:public)
    (when (dex-if-eqz (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"))
      (java-return (dex-invoke-super this "Landroid/widget/AutoCompleteTextView;" "enoughToFilter" "()Z")))
    (let ((text (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")))
      (let ((end (dex-invoke-direct this :self "cursor" "()I")))
        (java-return (b2i (dex-if-ge
                            (dex-sub-int end (dex-invoke-interface
                                               (java-field "tokenizer"
                                                 "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;")
                                               "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"
                                               "findTokenStart" "(Ljava/lang/CharSequence;I)I" text end))
                            (dex-invoke-virtual this :self "getThreshold" "()I")))))))
  (:method "performFiltering" "(Ljava/lang/CharSequence;I)V" (text key-code) (:protected)
    (when (or
            (dex-if-eqz (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"))
            (not (dex-if-nez (dex-invoke-virtual this :self "enoughToFilter" "()Z"))))
      (progn
        (if (dex-if-eqz (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"))
          (dex-invoke-super this "Landroid/widget/AutoCompleteTextView;" "performFiltering"
            "(Ljava/lang/CharSequence;I)V" text key-code)
          (dex-invoke-virtual this :self "dismissDropDown" "()V"))
        (java-return)))
    (let ((end (dex-invoke-direct this :self "cursor" "()I")))
      (dex-invoke-virtual this :self "performFiltering" "(Ljava/lang/CharSequence;III)V" text
        (dex-invoke-interface (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;")
          "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;" "findTokenStart"
          "(Ljava/lang/CharSequence;I)I" text end) end key-code)))
  (:method "performFiltering" "(Ljava/lang/CharSequence;III)V" (text start end key-code) (:protected)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getFilter" "()Landroid/widget/Filter;")
      "Landroid/widget/Filter;" "filter" "(Ljava/lang/CharSequence;Landroid/widget/Filter$FilterListener;)V"
      (dex-invoke-interface text "Ljava/lang/CharSequence;" "subSequence" "(II)Ljava/lang/CharSequence;" start
        end) this))
  (:method "performValidation" "()V" () (:public)
    (when (dex-if-eqz (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"))
      (dex-invoke-super this "Landroid/widget/AutoCompleteTextView;" "performValidation" "()V")))
  (:method "replaceText" "(Ljava/lang/CharSequence;)V" (text) (:protected)
    (when (dex-if-eqz (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"))
      (progn
        (dex-invoke-super this "Landroid/widget/AutoCompleteTextView;" "replaceText"
          "(Ljava/lang/CharSequence;)V" text)
        (java-return)))
    (let ((e (dex-invoke-virtual this :self "getText" "()Landroid/text/Editable;")))
      (let ((end (dex-invoke-direct this :self "cursor" "()I")))
        (let ((start (dex-invoke-interface
                       (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;")
                       "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;" "findTokenStart"
                       "(Ljava/lang/CharSequence;I)I" e end)))
          (dex-invoke-interface e "Landroid/text/Editable;" "replace"
            "(IILjava/lang/CharSequence;)Landroid/text/Editable;" start end
            (dex-invoke-interface
              (java-field "tokenizer" "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;")
              "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;" "terminateToken"
              "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" text))
          (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;I)V" e
            (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
              (dex-invoke-interface e "Landroid/text/Editable;" "length" "()I")
              (dex-add-int start (dex-invoke-interface
                                   (dex-invoke-interface
                                     (java-field "tokenizer"
                                       "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;")
                                     "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;" "terminateToken"
                                     "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" text)
                                   "Ljava/lang/CharSequence;" "length" "()I"))))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/MultiAutoCompleteTextView$Tokenizer;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/MultiAutoCompleteTextView.java"
    :outer "Landroid/widget/MultiAutoCompleteTextView;")
  (:method "findTokenStart" "(Ljava/lang/CharSequence;I)I" (text cursor) (:public :abstract))
  (:method "findTokenEnd" "(Ljava/lang/CharSequence;I)I" (text cursor) (:public :abstract))
  (:method "terminateToken" "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" (text) (:public :abstract)))
(java-class "Landroid/widget/MultiAutoCompleteTextView$CommaTokenizer;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/MultiAutoCompleteTextView$Tokenizer;")
    :access (:public :static) :source "android/widget/MultiAutoCompleteTextView.java"
    :outer "Landroid/widget/MultiAutoCompleteTextView;")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "findTokenStart" "(Ljava/lang/CharSequence;I)I" (text cursor) (:public)
    (let ((i cursor))
      (java-loop ((and
                    (dex-if-gtz i)
                    (dex-if-ne
                      (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" (dex-sub-int i 1))
                      44)))
        (setq i (dex-sub-int i 1)))
      (java-loop ((and
                    (dex-if-lt i cursor)
                    (dex-if-eq (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" i) 32)))
        (setq i (dex-add-int i 1)))
      (java-return i)))
  (:method "findTokenEnd" "(Ljava/lang/CharSequence;I)I" (text cursor) (:public)
    (let* ((i cursor))
      (java-loop ((dex-if-lt i (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-eq (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" i) 44)
          (java-return i))))
    (java-return (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
  (:method "terminateToken" "(Ljava/lang/CharSequence;)Ljava/lang/CharSequence;" (text) (:public)
    (let ((i (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")))
      (java-loop ((and
                    (dex-if-gtz i)
                    (dex-if-eq
                      (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" (dex-sub-int i 1))
                      32)))
        (setq i (dex-sub-int i 1)))
      (when (and
              (dex-if-gtz i)
              (dex-if-eq
                (dex-invoke-interface text "Ljava/lang/CharSequence;" "charAt" "(I)C" (dex-sub-int i 1)) 44))
        (java-return text))
      (java-return (java-string ("Ljava/lang/CharSequence;" text) ", ")))))
(java-class "Landroid/widget/OverScroller;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/OverScroller.java")
  (:field "SPRING_DURATION" "I" (:private :static :final) 250)
  (:field "x" "Landroid/widget/ScrollAxis;" (:private :final))
  (:field "y" "Landroid/widget/ScrollAxis;" (:private :final))
  (:field "interpolator" "Landroid/view/animation/Interpolator;" (:private :final))
  (:field "deceleration" "F" (:private :final))
  (:field "minX" "I" (:private))
  (:field "maxX" "I" (:private))
  (:field "minY" "I" (:private))
  (:field "maxY" "I" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/view/animation/Interpolator;)V"
      context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/animation/Interpolator;)V" (context interpolator)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Landroid/view/animation/Interpolator;Z)V" context interpolator 1))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/animation/Interpolator;Z)V"
      (context interpolator flywheel) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "x" "Landroid/widget/ScrollAxis;" (java-new "Landroid/widget/ScrollAxis;" "()V"))
    (java-set-field "y" "Landroid/widget/ScrollAxis;" (java-new "Landroid/widget/ScrollAxis;" "()V"))
    (java-set-field "maxX" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxY" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "interpolator" "Landroid/view/animation/Interpolator;" interpolator)
    (let ((ppi (dex-mul-float
                 (dex-iget
                   (dex-invoke-virtual
                     (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                       "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                     "getDisplayMetrics" "()Landroid/util/DisplayMetrics;") "Landroid/util/DisplayMetrics;"
                   "density" "F") (dex-const-float #x43200000))))
      (java-set-field "deceleration" "F"
        (dex-mul-float
          (dex-mul-float
            (dex-mul-float (dex-sget "Landroid/hardware/SensorManager;" "GRAVITY_EARTH" "F")
              (dex-const-float #x421D7AE1)) ppi)
          (dex-invoke-static "Landroid/view/ViewConfiguration;" "getScrollFriction" "()F")))))
  (:method "setFriction" "(F)V" (friction) (:public))
  (:method "isFinished" "()Z" () (:public :final)
    (java-return (b2i (and
                        (dex-if-nez (dex-iget-boolean (java-field "x" "Landroid/widget/ScrollAxis;")
                                      "Landroid/widget/ScrollAxis;" "finished" "Z"))
                        (dex-if-nez (dex-iget-boolean (java-field "y" "Landroid/widget/ScrollAxis;")
                                      "Landroid/widget/ScrollAxis;" "finished" "Z"))))))
  (:method "forceFinished" "(Z)V" (finished) (:public :final)
    (let* ((%object-1 (java-field "x" "Landroid/widget/ScrollAxis;")))
      (dex-iput-boolean %object-1 "Landroid/widget/ScrollAxis;" "finished" "Z" finished))
    (let* ((%object-2 (java-field "y" "Landroid/widget/ScrollAxis;")))
      (dex-iput-boolean %object-2 "Landroid/widget/ScrollAxis;" "finished" "Z" finished)))
  (:method "getCurrX" "()I" () (:public :final)
    (java-return (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "curr"
                   "I")))
  (:method "getCurrY" "()I" () (:public :final)
    (java-return (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "curr"
                   "I")))
  (:method "getCurrVelocity" "()F" () (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (java-return (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "hypot" "(DD)D"
                                          (dex-float-to-double (dex-invoke-virtual
                                                                 (java-field "x" "Landroid/widget/ScrollAxis;")
                                                                 "Landroid/widget/ScrollAxis;" "velocity"
                                                                 "(J)F" now))
                                          (dex-float-to-double (dex-invoke-virtual
                                                                 (java-field "y" "Landroid/widget/ScrollAxis;")
                                                                 "Landroid/widget/ScrollAxis;" "velocity"
                                                                 "(J)F" now)))))))
  (:method "getStartX" "()I" () (:public :final)
    (java-return (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                   "start" "I")))
  (:method "getStartY" "()I" () (:public :final)
    (java-return (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                   "start" "I")))
  (:method "getFinalX" "()I" () (:public :final)
    (java-return (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "fin"
                   "I")))
  (:method "getFinalY" "()I" () (:public :final)
    (java-return (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "fin"
                   "I")))
  (:method "computeScrollOffset" "()Z" () (:public)
    (when (dex-if-nez (dex-invoke-virtual this :self "isFinished" "()Z")) (java-return 0))
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "update" "(JLandroid/view/animation/Interpolator;)Z" now
        (java-field "interpolator" "Landroid/view/animation/Interpolator;"))
      (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "update" "(JLandroid/view/animation/Interpolator;)Z" now
        (java-field "interpolator" "Landroid/view/animation/Interpolator;"))
      (java-return 1)))
  (:method "startScroll" "(IIII)V" (start-x start-y dx dy) (:public)
    (dex-invoke-virtual this :self "startScroll" "(IIIII)V" start-x start-y dx dy 250))
  (:method "startScroll" "(IIIII)V" (start-x start-y dx dy duration) (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "startScroll" "(IIIJ)V" start-x dx duration now)
      (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "startScroll" "(IIIJ)V" start-y dy duration now)))
  (:method "springBack" "(IIIIII)Z" (start-x start-y min-x max-x min-y max-y) (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (let ((sx (dex-invoke-static :self "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z"
                  (java-field "x" "Landroid/widget/ScrollAxis;") start-x min-x max-x now)))
        (let ((sy (dex-invoke-static :self "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z"
                    (java-field "y" "Landroid/widget/ScrollAxis;") start-y min-y max-y now)))
          (java-set-field "minX" "I" min-x)
          (java-set-field "maxX" "I" max-x)
          (java-set-field "minY" "I" min-y)
          (java-set-field "maxY" "I" max-y)
          (java-return (b2i (or (dex-if-nez sx) (dex-if-nez sy))))))))
  (:method "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z" (a start min max now) (:private :static)
    (let ((target (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" min
                    (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" max start))))
      (when (dex-if-eq target start)
        (progn
          (dex-iput a "Landroid/widget/ScrollAxis;" "curr" "I"
            (let ((%value-2 (let ((%value-1 start))
                              (dex-iput a "Landroid/widget/ScrollAxis;" "fin" "I" %value-1)
                              %value-1)))
              (dex-iput a "Landroid/widget/ScrollAxis;" "start" "I" %value-2)
              %value-2))
          (dex-iput-boolean a "Landroid/widget/ScrollAxis;" "finished" "Z" 1)
          (java-return 0)))
      (dex-invoke-virtual a "Landroid/widget/ScrollAxis;" "startScroll" "(IIIJ)V" start
        (dex-sub-int target start) (dex-sget :self "SPRING_DURATION" "I") now)
      (java-return 1)))
  (:method "fling" "(IIIIIIII)V" (start-x start-y velocity-x velocity-y min-x max-x min-y max-y) (:public)
    (dex-invoke-virtual this :self "fling" "(IIIIIIIIII)V" start-x start-y velocity-x velocity-y min-x max-x
      min-y max-y 0 0))
  (:method "fling" "(IIIIIIIIII)V"
      (start-x start-y velocity-x velocity-y min-x max-x min-y max-y over-x over-y) (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (java-set-field "minX" "I" min-x)
      (java-set-field "maxX" "I" max-x)
      (java-set-field "minY" "I" min-y)
      (java-set-field "maxY" "I" max-y)
      (let ((v (dex-invoke-static "Ljava/lang/Math;" "hypot" "(DD)D" (dex-int-to-double velocity-x)
                 (dex-int-to-double velocity-y))))
        (let ((ax (if (dex-if-gtz (dex-cmpl-double v (dex-int-to-double 0)))
                    (dex-double-to-float (dex-div-double
                                           (dex-float-to-double (dex-mul-float (java-field "deceleration" "F")
                                                                  (dex-int-to-float (dex-invoke-static
                                                                                      "Ljava/lang/Math;" "abs"
                                                                                      "(I)I" velocity-x)))) v))
                    (java-field "deceleration" "F"))))
          (let ((ay (if (dex-if-gtz (dex-cmpl-double v (dex-int-to-double 0)))
                      (dex-double-to-float (dex-div-double
                                             (dex-float-to-double (dex-mul-float
                                                                    (java-field "deceleration" "F")
                                                                    (dex-int-to-float (dex-invoke-static
                                                                                        "Ljava/lang/Math;"
                                                                                        "abs" "(I)I"
                                                                                        velocity-y)))) v))
                      (java-field "deceleration" "F"))))
            (if (or (dex-if-lt start-x min-x) (dex-if-gt start-x max-x))
              (dex-invoke-static :self "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z"
                (java-field "x" "Landroid/widget/ScrollAxis;") start-x min-x max-x now)
              (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                "fling" "(IIIIFJ)V" start-x velocity-x min-x max-x
                (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" ax (dex-const-float #x3A83126F)) now))
            (if (or (dex-if-lt start-y min-y) (dex-if-gt start-y max-y))
              (dex-invoke-static :self "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z"
                (java-field "y" "Landroid/widget/ScrollAxis;") start-y min-y max-y now)
              (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                "fling" "(IIIIFJ)V" start-y velocity-y min-y max-y
                (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" ay (dex-const-float #x3A83126F)) now)))))))
  (:method "notifyHorizontalEdgeReached" "(III)V" (start-x final-x over-x) (:public)
    (dex-invoke-static :self "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z"
      (java-field "x" "Landroid/widget/ScrollAxis;") start-x final-x final-x
      (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
  (:method "notifyVerticalEdgeReached" "(III)V" (start-y final-y over-y) (:public)
    (dex-invoke-static :self "spring" "(Landroid/widget/ScrollAxis;IIIJ)Z"
      (java-field "y" "Landroid/widget/ScrollAxis;") start-y final-y final-y
      (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
  (:method "isOverScrolled" "()Z" () (:public)
    (java-return (b2i (or
                        (and
                          (not (dex-if-nez (dex-iget-boolean (java-field "x" "Landroid/widget/ScrollAxis;")
                                             "Landroid/widget/ScrollAxis;" "finished" "Z")))
                          (or
                            (dex-if-lt
                              (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;")
                                "Landroid/widget/ScrollAxis;" "curr" "I") (java-field "minX" "I"))
                            (dex-if-gt
                              (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;")
                                "Landroid/widget/ScrollAxis;" "curr" "I") (java-field "maxX" "I"))))
                        (and
                          (not (dex-if-nez (dex-iget-boolean (java-field "y" "Landroid/widget/ScrollAxis;")
                                             "Landroid/widget/ScrollAxis;" "finished" "Z")))
                          (or
                            (dex-if-lt
                              (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;")
                                "Landroid/widget/ScrollAxis;" "curr" "I") (java-field "minY" "I"))
                            (dex-if-gt
                              (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;")
                                "Landroid/widget/ScrollAxis;" "curr" "I") (java-field "maxY" "I"))))))))
  (:method "abortAnimation" "()V" () (:public)
    (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "abort"
      "()V")
    (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "abort"
      "()V"))
  (:method "timePassed" "()I" () (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (java-return (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                     (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;")
                       "Landroid/widget/ScrollAxis;" "elapsed" "(J)I" now)
                     (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;")
                       "Landroid/widget/ScrollAxis;" "elapsed" "(J)I" now)))))
  (:method "isScrollingInDirection" "(FF)Z" (xvel yvel) (:public)
    (let ((dx (dex-sub-int
                (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "fin"
                  "I") (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                         "start" "I"))))
      (let ((dy (dex-sub-int
                  (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "fin"
                    "I") (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;")
                           "Landroid/widget/ScrollAxis;" "start" "I"))))
        (java-return (b2i (and
                            (and
                              (not (dex-if-nez (dex-invoke-virtual this :self "isFinished" "()Z")))
                              (dex-if-eqz (dex-cmpl-float
                                            (dex-invoke-static "Ljava/lang/Math;" "signum" "(F)F" xvel)
                                            (dex-invoke-static "Ljava/lang/Math;" "signum" "(F)F"
                                              (dex-int-to-float dx)))))
                            (dex-if-eqz (dex-cmpl-float
                                          (dex-invoke-static "Ljava/lang/Math;" "signum" "(F)F" yvel)
                                          (dex-invoke-static "Ljava/lang/Math;" "signum" "(F)F"
                                            (dex-int-to-float dy)))))))))))
(java-class "Landroid/widget/PopupMenu;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/PopupMenu.java")
  (:field "anchor" "Landroid/view/View;" (:private :final))
  (:field "gravity" "I" (:private))
  (:field "showing" "Z" (:private))
  (:field "menuItemClickListener" "Landroid/widget/PopupMenu$OnMenuItemClickListener;" (:private))
  (:field "onDismissListener" "Landroid/widget/PopupMenu$OnDismissListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/View;)V" (context anchor) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/view/View;I)V" context anchor
      (dex-sget "Landroid/view/Gravity;" "NO_GRAVITY" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/View;I)V" (context anchor gravity)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/view/View;III)V" context anchor
      gravity 0 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/View;III)V"
      (context anchor gravity popup-style-attr popup-style-res) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "anchor" "Landroid/view/View;" anchor)
    (java-set-field "gravity" "I" gravity))
  (:method "setGravity" "(I)V" (gravity) (:public) (java-set-field "gravity" "I" gravity))
  (:method "getGravity" "()I" () (:public) (java-return (java-field "gravity" "I")))
  (:method "getDragToOpenListener" "()Landroid/view/View$OnTouchListener;" () (:public)
    (java-return (dex-invoke-custom "Landroid/view/View$OnTouchListener;" "onTouch"
                   "(Landroid/view/View;Landroid/view/MotionEvent;)Z"
                   (:invoke-static :self "lambda$getDragToOpenListener$0"
                     "(Landroid/view/View;Landroid/view/MotionEvent;)Z"))))
  (:method "show" "()V" () (:public)
    (java-set-field "showing" "Z" (b2i (dex-if-nez (java-field "anchor" "Landroid/view/View;")))))
  (:method "dismiss" "()V" () (:public)
    (when (not (dex-if-nez (java-field "showing" "Z"))) (java-return))
    (java-set-field "showing" "Z" 0)
    (when (dex-if-nez (java-field "onDismissListener" "Landroid/widget/PopupMenu$OnDismissListener;"))
      (dex-invoke-interface (java-field "onDismissListener" "Landroid/widget/PopupMenu$OnDismissListener;")
        "Landroid/widget/PopupMenu$OnDismissListener;" "onDismiss" "(Landroid/widget/PopupMenu;)V" this)))
  (:method "setOnMenuItemClickListener" "(Landroid/widget/PopupMenu$OnMenuItemClickListener;)V" (listener)
      (:public)
    (java-set-field "menuItemClickListener" "Landroid/widget/PopupMenu$OnMenuItemClickListener;" listener))
  (:method "setOnDismissListener" "(Landroid/widget/PopupMenu$OnDismissListener;)V" (listener) (:public)
    (java-set-field "onDismissListener" "Landroid/widget/PopupMenu$OnDismissListener;" listener))
  (:method "setForceShowIcon" "(Z)V" (force-show-icon) (:public))
  (:method "lambda$getDragToOpenListener$0" "(Landroid/view/View;Landroid/view/MotionEvent;)Z" (v event)
      (:private :static :synthetic)
    (java-return 0)))
(java-class "Landroid/widget/PopupMenu$OnMenuItemClickListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/PopupMenu.java" :outer "Landroid/widget/PopupMenu;")
  (:method "onMenuItemClick" "(Landroid/view/MenuItem;)Z" (item) (:public :abstract)))
(java-class "Landroid/widget/PopupMenu$OnDismissListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/PopupMenu.java" :outer "Landroid/widget/PopupMenu;")
  (:method "onDismiss" "(Landroid/widget/PopupMenu;)V" (menu) (:public :abstract)))
(java-class "Landroid/widget/PopupWindow;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/PopupWindow.java")
  (:field "INPUT_METHOD_FROM_FOCUSABLE" "I" (:public :static :final) 0)
  (:field "INPUT_METHOD_NEEDED" "I" (:public :static :final) 1)
  (:field "INPUT_METHOD_NOT_NEEDED" "I" (:public :static :final) 2)
  (:field "contentView" "Landroid/view/View;" (:private))
  (:field "width" "I" (:private))
  (:field "height" "I" (:private))
  (:field "animationStyle" "I" (:private))
  (:field "inputMethodMode" "I" (:private))
  (:field "softInputMode" "I" (:private))
  (:field "windowLayoutType" "I" (:private))
  (:field "showing" "Z" (:private))
  (:field "focusable" "Z" (:private))
  (:field "touchable" "Z" (:private))
  (:field "outsideTouchable" "Z" (:private))
  (:field "clippingEnabled" "Z" (:private))
  (:field "overlapAnchor" "Z" (:private))
  (:field "aboveAnchor" "Z" (:private))
  (:field "touchModal" "Z" (:private))
  (:field "clippedToScreen" "Z" (:private))
  (:field "elevation" "F" (:private))
  (:field "background" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "enterTransition" "Landroid/transition/Transition;" (:private))
  (:field "exitTransition" "Landroid/transition/Transition;" (:private))
  (:field "epicenterBounds" "Landroid/graphics/Rect;" (:private))
  (:field "onDismissListener" "Landroid/widget/PopupWindow$OnDismissListener;" (:private))
  (:field "touchInterceptor" "Landroid/view/View$OnTouchListener;" (:private))
  (:field "decor" "Landroid/widget/PopupWindow$PopupDecorView;" (:private))
  (:field "windowManager" "Landroid/view/WindowManager;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "animationStyle" "I" -1)
    (java-set-field "inputMethodMode" "I" (dex-sget :self "INPUT_METHOD_FROM_FOCUSABLE" "I"))
    (java-set-field "windowLayoutType" "I" 1000)
    (java-set-field "touchable" "Z" 1)
    (java-set-field "clippingEnabled" "Z" 1)
    (java-set-field "touchModal" "Z" 1))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/view/View;II)V" 0 0 0))
  (:method "<init>" "(Landroid/view/View;)V" (content-view) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/view/View;II)V" content-view 0 0))
  (:method "<init>" "(II)V" (width height) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/view/View;II)V" 0 width height))
  (:method "<init>" "(Landroid/view/View;II)V" (content-view width height) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/view/View;IIZ)V" content-view width height 0))
  (:method "<init>" "(Landroid/view/View;IIZ)V" (content-view width height focusable) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "animationStyle" "I" -1)
    (java-set-field "inputMethodMode" "I" (dex-sget :self "INPUT_METHOD_FROM_FOCUSABLE" "I"))
    (java-set-field "windowLayoutType" "I" 1000)
    (java-set-field "touchable" "Z" 1)
    (java-set-field "clippingEnabled" "Z" 1)
    (java-set-field "touchModal" "Z" 1)
    (java-set-field "contentView" "Landroid/view/View;" content-view)
    (java-set-field "width" "I" width)
    (java-set-field "height" "I" height)
    (java-set-field "focusable" "Z" focusable))
  (:method "setEnterTransition" "(Landroid/transition/Transition;)V" (enter-transition) (:public)
    (java-set-field "enterTransition" "Landroid/transition/Transition;" enter-transition))
  (:method "getEnterTransition" "()Landroid/transition/Transition;" () (:public)
    (java-return (java-field "enterTransition" "Landroid/transition/Transition;")))
  (:method "setExitTransition" "(Landroid/transition/Transition;)V" (exit-transition) (:public)
    (java-set-field "exitTransition" "Landroid/transition/Transition;" exit-transition))
  (:method "getExitTransition" "()Landroid/transition/Transition;" () (:public)
    (java-return (java-field "exitTransition" "Landroid/transition/Transition;")))
  (:method "setEpicenterBounds" "(Landroid/graphics/Rect;)V" (bounds) (:public)
    (java-set-field "epicenterBounds" "Landroid/graphics/Rect;"
      (if (dex-if-nez bounds) (java-new "Landroid/graphics/Rect;" "(Landroid/graphics/Rect;)V" bounds) 0)))
  (:method "getEpicenterBounds" "()Landroid/graphics/Rect;" () (:public)
    (java-return (if (dex-if-nez (java-field "epicenterBounds" "Landroid/graphics/Rect;"))
                   (java-new "Landroid/graphics/Rect;" "(Landroid/graphics/Rect;)V"
                     (java-field "epicenterBounds" "Landroid/graphics/Rect;"))
                   0)))
  (:method "getBackground" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "background" "Landroid/graphics/drawable/Drawable;")))
  (:method "setBackgroundDrawable" "(Landroid/graphics/drawable/Drawable;)V" (background) (:public)
    (java-set-field "background" "Landroid/graphics/drawable/Drawable;" background))
  (:method "getElevation" "()F" () (:public) (java-return (java-field "elevation" "F")))
  (:method "setElevation" "(F)V" (elevation) (:public) (java-set-field "elevation" "F" elevation))
  (:method "getAnimationStyle" "()I" () (:public) (java-return (java-field "animationStyle" "I")))
  (:method "setAnimationStyle" "(I)V" (animation-style) (:public)
    (java-set-field "animationStyle" "I" animation-style))
  (:method "getContentView" "()Landroid/view/View;" () (:public)
    (java-return (java-field "contentView" "Landroid/view/View;")))
  (:method "setContentView" "(Landroid/view/View;)V" (content-view) (:public)
    (when (not (dex-if-nez (java-field "showing" "Z")))
      (java-set-field "contentView" "Landroid/view/View;" content-view)))
  (:method "setTouchInterceptor" "(Landroid/view/View$OnTouchListener;)V" (l) (:public)
    (java-set-field "touchInterceptor" "Landroid/view/View$OnTouchListener;" l))
  (:method "isFocusable" "()Z" () (:public) (java-return (java-field "focusable" "Z")))
  (:method "setFocusable" "(Z)V" (focusable) (:public) (java-set-field "focusable" "Z" focusable))
  (:method "getInputMethodMode" "()I" () (:public) (java-return (java-field "inputMethodMode" "I")))
  (:method "setInputMethodMode" "(I)V" (mode) (:public) (java-set-field "inputMethodMode" "I" mode))
  (:method "setSoftInputMode" "(I)V" (mode) (:public) (java-set-field "softInputMode" "I" mode))
  (:method "getSoftInputMode" "()I" () (:public) (java-return (java-field "softInputMode" "I")))
  (:method "isTouchable" "()Z" () (:public) (java-return (java-field "touchable" "Z")))
  (:method "setTouchable" "(Z)V" (touchable) (:public) (java-set-field "touchable" "Z" touchable))
  (:method "isOutsideTouchable" "()Z" () (:public) (java-return (java-field "outsideTouchable" "Z")))
  (:method "setOutsideTouchable" "(Z)V" (touchable) (:public)
    (java-set-field "outsideTouchable" "Z" touchable))
  (:method "isClippingEnabled" "()Z" () (:public) (java-return (java-field "clippingEnabled" "Z")))
  (:method "setClippingEnabled" "(Z)V" (enabled) (:public) (java-set-field "clippingEnabled" "Z" enabled))
  (:method "setIsClippedToScreen" "(Z)V" (enabled) (:public) (java-set-field "clippedToScreen" "Z" enabled))
  (:method "isClippedToScreen" "()Z" () (:public) (java-return (java-field "clippedToScreen" "Z")))
  (:method "setOverlapAnchor" "(Z)V" (overlap-anchor) (:public)
    (java-set-field "overlapAnchor" "Z" overlap-anchor))
  (:method "getOverlapAnchor" "()Z" () (:public) (java-return (java-field "overlapAnchor" "Z")))
  (:method "setTouchModal" "(Z)V" (touch-modal) (:public) (java-set-field "touchModal" "Z" touch-modal))
  (:method "isTouchModal" "()Z" () (:public) (java-return (java-field "touchModal" "Z")))
  (:method "setWindowLayoutType" "(I)V" (layout-type) (:public)
    (java-set-field "windowLayoutType" "I" layout-type))
  (:method "getWindowLayoutType" "()I" () (:public) (java-return (java-field "windowLayoutType" "I")))
  (:method "getHeight" "()I" () (:public) (java-return (java-field "height" "I")))
  (:method "setHeight" "(I)V" (height) (:public) (java-set-field "height" "I" height))
  (:method "getWidth" "()I" () (:public) (java-return (java-field "width" "I")))
  (:method "setWidth" "(I)V" (width) (:public) (java-set-field "width" "I" width))
  (:method "isAboveAnchor" "()Z" () (:public) (java-return (java-field "aboveAnchor" "Z")))
  (:method "isShowing" "()Z" () (:public) (java-return (java-field "showing" "Z")))
  (:method "showAtLocation" "(Landroid/view/View;III)V" (parent gravity x y) (:public)
    (dex-invoke-direct this :self "showAtLocation" "(Landroid/os/IBinder;IIILandroid/content/Context;)V"
      (dex-invoke-virtual parent "Landroid/view/View;" "getWindowToken" "()Landroid/os/IBinder;") gravity x y
      (dex-invoke-virtual parent "Landroid/view/View;" "getContext" "()Landroid/content/Context;")))
  (:method "showAtLocation" "(Landroid/os/IBinder;IIILandroid/content/Context;)V" (token gravity x y context)
      (:private)
    (when (or
            (dex-if-nez (java-field "showing" "Z"))
            (dex-if-eqz (java-field "contentView" "Landroid/view/View;")))
      (java-return))
    (java-set-field "aboveAnchor" "Z" 0)
    (let ((p (dex-invoke-direct this :self "params"
               "(Landroid/os/IBinder;)Landroid/view/WindowManager$LayoutParams;" token)))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "gravity" "I"
        (if (dex-if-eq gravity (dex-sget "Landroid/view/Gravity;" "NO_GRAVITY" "I"))
          (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
            (dex-sget "Landroid/view/Gravity;" "START" "I"))
          gravity))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "x" "I" x)
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "y" "I" y)
      (dex-invoke-direct this :self "attach"
        "(Landroid/view/WindowManager$LayoutParams;Landroid/content/Context;)V" p context)))
  (:method "showAsDropDown" "(Landroid/view/View;)V" (anchor) (:public)
    (dex-invoke-virtual this :self "showAsDropDown" "(Landroid/view/View;II)V" anchor 0 0))
  (:method "showAsDropDown" "(Landroid/view/View;II)V" (anchor xoff yoff) (:public)
    (dex-invoke-virtual this :self "showAsDropDown" "(Landroid/view/View;III)V" anchor xoff yoff
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
        (dex-sget "Landroid/view/Gravity;" "START" "I"))))
  (:method "showAsDropDown" "(Landroid/view/View;III)V" (anchor xoff yoff gravity) (:public)
    (when (or
            (dex-if-nez (java-field "showing" "Z"))
            (dex-if-eqz (java-field "contentView" "Landroid/view/View;")))
      (java-return))
    (let ((p (dex-invoke-direct this :self "params"
               "(Landroid/os/IBinder;)Landroid/view/WindowManager$LayoutParams;"
               (dex-invoke-virtual anchor "Landroid/view/View;" "getWindowToken" "()Landroid/os/IBinder;"))))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "gravity" "I"
        (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
          (dex-sget "Landroid/view/Gravity;" "START" "I")))
      (dex-invoke-direct this :self "place"
        "(Landroid/view/View;IIILandroid/view/WindowManager$LayoutParams;)V" anchor xoff yoff gravity p)
      (dex-invoke-direct this :self "attach"
        "(Landroid/view/WindowManager$LayoutParams;Landroid/content/Context;)V" p
        (dex-invoke-virtual anchor "Landroid/view/View;" "getContext" "()Landroid/content/Context;"))))
  (:method "place" "(Landroid/view/View;IIILandroid/view/WindowManager$LayoutParams;)V"
      (anchor xoff yoff gravity p) (:private)
    (let ((frame (java-new "Landroid/graphics/Rect;" "()V")))
      (dex-invoke-virtual anchor "Landroid/view/View;" "getWindowVisibleDisplayFrame"
        "(Landroid/graphics/Rect;)V" frame)
      (let ((at (dex-new-array "[I" 2)))
        (dex-invoke-virtual anchor "Landroid/view/View;" "getLocationOnScreen" "([I)V" at)
        (let ((w (if (dex-if-gtz (dex-iget p "Landroid/view/ViewGroup$LayoutParams;" "width" "I"))
                   (dex-iget p "Landroid/view/ViewGroup$LayoutParams;" "width" "I")
                   (dex-invoke-direct this :self "measured" "(Z)I" 1))))
          (let ((h (if (dex-if-gtz (dex-iget p "Landroid/view/ViewGroup$LayoutParams;" "height" "I"))
                     (dex-iget p "Landroid/view/ViewGroup$LayoutParams;" "height" "I")
                     (dex-invoke-direct this :self "measured" "(Z)I" 0))))
            (let ((below (dex-sub-int
                           (dex-sub-int (dex-iget frame "Landroid/graphics/Rect;" "bottom" "I")
                             (dex-add-int (dex-aget at 1)
                               (dex-invoke-virtual anchor "Landroid/view/View;" "getHeight" "()I"))) yoff)))
              (let ((above (dex-add-int
                             (dex-sub-int (dex-aget at 1) (dex-iget frame "Landroid/graphics/Rect;" "top" "I"))
                             yoff)))
                (java-set-field "aboveAnchor" "Z" (b2i (and (dex-if-gt h below) (dex-if-gt above below))))
                (let ((horizontal (dex-and-int
                                    (dex-invoke-static "Landroid/view/Gravity;" "getAbsoluteGravity" "(II)I"
                                      gravity (dex-invoke-virtual anchor "Landroid/view/View;"
                                                "getLayoutDirection" "()I"))
                                    (dex-sget "Landroid/view/Gravity;" "HORIZONTAL_GRAVITY_MASK" "I"))))
                  (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "x" "I"
                    (dex-add-int (dex-add-int (dex-aget at 0) xoff)
                      (if (dex-if-eq horizontal (dex-sget "Landroid/view/Gravity;" "RIGHT" "I"))
                        (dex-sub-int (dex-invoke-virtual anchor "Landroid/view/View;" "getWidth" "()I") w)
                        0)))
                  (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "y" "I"
                    (if (dex-if-nez (java-field "aboveAnchor" "Z"))
                      (dex-sub-int (dex-sub-int (dex-aget at 1) h) yoff)
                      (dex-add-int
                        (dex-add-int (dex-aget at 1)
                          (dex-invoke-virtual anchor "Landroid/view/View;" "getHeight" "()I")) yoff)))))))))))
  (:method "measured" "(Z)I" (width) (:private)
    (let ((m (dex-invoke-static "Lsnx/android/Device;" "metrics" "()Landroid/util/DisplayMetrics;")))
      (let ((spec-w (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                      (dex-iget m "Landroid/util/DisplayMetrics;" "widthPixels" "I")
                      (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))))
        (let ((spec-h (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                        (dex-iget m "Landroid/util/DisplayMetrics;" "heightPixels" "I")
                        (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))))
          (let ((v (if (dex-if-nez (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;"))
                     (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
                     (java-field "contentView" "Landroid/view/View;"))))
            (dex-invoke-virtual v "Landroid/view/View;" "measure" "(II)V" spec-w spec-h)
            (java-return (if (dex-if-nez width)
                           (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredWidth" "()I")
                           (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredHeight" "()I"))))))))
  (:method "params" "(Landroid/os/IBinder;)Landroid/view/WindowManager$LayoutParams;" (token) (:private)
    (let ((p (java-new "Landroid/view/WindowManager$LayoutParams;" "()V")))
      (dex-iput p "Landroid/view/ViewGroup$LayoutParams;" "width" "I" (java-field "width" "I"))
      (dex-iput p "Landroid/view/ViewGroup$LayoutParams;" "height" "I" (java-field "height" "I"))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "type" "I" (java-field "windowLayoutType" "I"))
      (dex-iput-object p "Landroid/view/WindowManager$LayoutParams;" "token" "Landroid/os/IBinder;" token)
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "softInputMode" "I"
        (java-field "softInputMode" "I"))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "format" "I"
        (dex-sget "Landroid/graphics/PixelFormat;" "TRANSLUCENT" "I"))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "flags" "I"
        (dex-invoke-direct this :self "flags" "()I"))
      (java-return p)))
  (:method "flags" "()I" () (:private)
    (let ((f 0))
      (when (not (dex-if-nez (java-field "focusable" "Z")))
        (setq f (dex-or-int f (dex-sget "Landroid/view/WindowManager$LayoutParams;" "FLAG_NOT_FOCUSABLE" "I"))))
      (when (not (dex-if-nez (java-field "touchable" "Z")))
        (setq f (dex-or-int f (dex-sget "Landroid/view/WindowManager$LayoutParams;" "FLAG_NOT_TOUCHABLE" "I"))))
      (when (dex-if-nez (java-field "outsideTouchable" "Z"))
        (setq f (dex-or-int f (dex-sget "Landroid/view/WindowManager$LayoutParams;" "FLAG_WATCH_OUTSIDE_TOUCH"
                                "I"))))
      (when (or
              (not (dex-if-nez (java-field "clippingEnabled" "Z")))
              (dex-if-nez (java-field "clippedToScreen" "Z")))
        (setq f (dex-or-int f (dex-sget "Landroid/view/WindowManager$LayoutParams;" "FLAG_LAYOUT_NO_LIMITS"
                                "I"))))
      (when (not (dex-if-nez (java-field "touchModal" "Z")))
        (setq f (dex-or-int f (dex-sget "Landroid/view/WindowManager$LayoutParams;" "FLAG_NOT_TOUCH_MODAL" "I"))))
      (java-return f)))
  (:method "attach" "(Landroid/view/WindowManager$LayoutParams;Landroid/content/Context;)V" (p context)
      (:private)
    :form
    (let ((old 0))
      (block method
        (when (dex-if-eqz (dex-iget-object p "Landroid/view/WindowManager$LayoutParams;" "token"
                            "Landroid/os/IBinder;"))
          (dex-throw (java-new "Landroid/view/WindowManager$BadTokenException;" "(Ljava/lang/String;)V"
                       (dex-const-string
                         "Unable to add window -- token null is not valid; is your activity running?"))))
        (let ((c (if (dex-if-nez context)
                   context
                   (dex-invoke-virtual (java-field "contentView" "Landroid/view/View;") "Landroid/view/View;"
                     "getContext" "()Landroid/content/Context;"))))
          (java-set-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;"
            (java-new "Landroid/widget/PopupWindow$PopupDecorView;"
              "(Landroid/widget/PopupWindow;Landroid/content/Context;)V" this c))
          (when (java-instance old "Landroid/view/ViewGroup;"
                  (dex-invoke-virtual (java-field "contentView" "Landroid/view/View;") "Landroid/view/View;"
                    "getParent" "()Landroid/view/ViewParent;"))
            (dex-invoke-virtual old "Landroid/view/ViewGroup;" "removeView" "(Landroid/view/View;)V"
              (java-field "contentView" "Landroid/view/View;")))
          (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
            "Landroid/widget/PopupWindow$PopupDecorView;" "addView"
            "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
            (java-field "contentView" "Landroid/view/View;")
            (java-new "Landroid/view/ViewGroup$LayoutParams;" "(II)V"
              (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")
              (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")))
          (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
            "Landroid/widget/PopupWindow$PopupDecorView;" "setBackground"
            "(Landroid/graphics/drawable/Drawable;)V"
            (java-field "background" "Landroid/graphics/drawable/Drawable;"))
          (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
            "Landroid/widget/PopupWindow$PopupDecorView;" "setElevation" "(F)V" (java-field "elevation" "F"))
          (java-set-field "windowManager" "Landroid/view/WindowManager;"
            (dex-check-cast "Landroid/view/WindowManager;"
              (dex-invoke-virtual c "Landroid/content/Context;" "getSystemService"
                "(Ljava/lang/String;)Ljava/lang/Object;"
                (dex-sget-object "Landroid/content/Context;" "WINDOW_SERVICE" "Ljava/lang/String;"))))
          (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
            "Landroid/view/WindowManager;" "addView"
            "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
            (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;") p)
          (java-set-field "showing" "Z" 1)))))
  (:method "getMaxAvailableHeight" "(Landroid/view/View;)I" (anchor) (:public)
    (java-return (dex-invoke-virtual this :self "getMaxAvailableHeight" "(Landroid/view/View;I)I" anchor 0)))
  (:method "getMaxAvailableHeight" "(Landroid/view/View;I)I" (anchor y-offset) (:public)
    (java-return (dex-invoke-virtual this :self "getMaxAvailableHeight" "(Landroid/view/View;IZ)I" anchor
                   y-offset 0)))
  (:method "getMaxAvailableHeight" "(Landroid/view/View;IZ)I" (anchor y-offset ignore-bottom-decorations)
      (:public)
    (let ((frame (java-new "Landroid/graphics/Rect;" "()V")))
      (dex-invoke-virtual anchor "Landroid/view/View;" "getWindowVisibleDisplayFrame"
        "(Landroid/graphics/Rect;)V" frame)
      (let ((at (dex-new-array "[I" 2)))
        (dex-invoke-virtual anchor "Landroid/view/View;" "getLocationOnScreen" "([I)V" at)
        (let ((below (dex-sub-int
                       (dex-sub-int (dex-iget frame "Landroid/graphics/Rect;" "bottom" "I")
                         (dex-add-int (dex-aget at 1)
                           (dex-invoke-virtual anchor "Landroid/view/View;" "getHeight" "()I"))) y-offset)))
          (let ((above (dex-add-int
                         (dex-sub-int (dex-aget at 1) (dex-iget frame "Landroid/graphics/Rect;" "top" "I"))
                         y-offset)))
            (let ((space (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" below above)))
              (when (dex-if-nez (java-field "background" "Landroid/graphics/drawable/Drawable;"))
                (let ((pad (java-new "Landroid/graphics/Rect;" "()V")))
                  (dex-invoke-virtual (java-field "background" "Landroid/graphics/drawable/Drawable;")
                    "Landroid/graphics/drawable/Drawable;" "getPadding" "(Landroid/graphics/Rect;)Z" pad)
                  (setq space (dex-sub-int space (dex-add-int
                                                   (dex-iget pad "Landroid/graphics/Rect;" "top" "I")
                                                   (dex-iget pad "Landroid/graphics/Rect;" "bottom" "I"))))))
              (java-return space)))))))
  (:method "dismiss" "()V" () (:public)
    (when (not (dex-if-nez (java-field "showing" "Z"))) (java-return))
    (java-set-field "showing" "Z" 0)
    (let ((d (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")))
      (java-set-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;" 0)
      (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
        "Landroid/view/WindowManager;" "removeViewImmediate" "(Landroid/view/View;)V" d)
      (dex-invoke-virtual d "Landroid/widget/PopupWindow$PopupDecorView;" "removeView"
        "(Landroid/view/View;)V" (java-field "contentView" "Landroid/view/View;"))
      (when (dex-if-nez (java-field "onDismissListener" "Landroid/widget/PopupWindow$OnDismissListener;"))
        (dex-invoke-interface
          (java-field "onDismissListener" "Landroid/widget/PopupWindow$OnDismissListener;")
          "Landroid/widget/PopupWindow$OnDismissListener;" "onDismiss" "()V"))))
  (:method "setOnDismissListener" "(Landroid/widget/PopupWindow$OnDismissListener;)V" (on-dismiss-listener)
      (:public)
    (java-set-field "onDismissListener" "Landroid/widget/PopupWindow$OnDismissListener;" on-dismiss-listener))
  (:method "update" "()V" () (:public)
    (when (not (dex-if-nez (java-field "showing" "Z"))) (java-return))
    (let ((p (dex-check-cast "Landroid/view/WindowManager$LayoutParams;"
               (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
                 "Landroid/widget/PopupWindow$PopupDecorView;" "getLayoutParams"
                 "()Landroid/view/ViewGroup$LayoutParams;"))))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "flags" "I"
        (dex-invoke-direct this :self "flags" "()I"))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "softInputMode" "I"
        (java-field "softInputMode" "I"))
      (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
        "Landroid/view/WindowManager;" "updateViewLayout"
        "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
        (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;") p)))
  (:method "update" "(II)V" (width height) (:public)
    (when (not (dex-if-nez (java-field "showing" "Z")))
      (progn
        (dex-invoke-virtual this :self "setWidth" "(I)V" width)
        (dex-invoke-virtual this :self "setHeight" "(I)V" height)
        (java-return)))
    (let ((p (dex-check-cast "Landroid/view/WindowManager$LayoutParams;"
               (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
                 "Landroid/widget/PopupWindow$PopupDecorView;" "getLayoutParams"
                 "()Landroid/view/ViewGroup$LayoutParams;"))))
      (dex-invoke-virtual this :self "update" "(IIIIZ)V"
        (dex-iget p "Landroid/view/WindowManager$LayoutParams;" "x" "I")
        (dex-iget p "Landroid/view/WindowManager$LayoutParams;" "y" "I") width height 0)))
  (:method "update" "(IIII)V" (x y width height) (:public)
    (dex-invoke-virtual this :self "update" "(IIIIZ)V" x y width height 0))
  (:method "update" "(IIIIZ)V" (x y width height force) (:public)
    (when (dex-if-gez width) (java-set-field "width" "I" width))
    (when (dex-if-gez height) (java-set-field "height" "I" height))
    (when (not (dex-if-nez (java-field "showing" "Z"))) (java-return))
    (let ((p (dex-check-cast "Landroid/view/WindowManager$LayoutParams;"
               (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
                 "Landroid/widget/PopupWindow$PopupDecorView;" "getLayoutParams"
                 "()Landroid/view/ViewGroup$LayoutParams;"))))
      (when (dex-if-gez width) (dex-iput p "Landroid/view/ViewGroup$LayoutParams;" "width" "I" width))
      (when (dex-if-gez height) (dex-iput p "Landroid/view/ViewGroup$LayoutParams;" "height" "I" height))
      (when (or (dex-if-ne x -1) (dex-if-ne y -1))
        (progn
          (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "x" "I" x)
          (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "y" "I" y)))
      (dex-iput p "Landroid/view/WindowManager$LayoutParams;" "flags" "I"
        (dex-invoke-direct this :self "flags" "()I"))
      (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
        "Landroid/view/WindowManager;" "updateViewLayout"
        "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
        (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;") p)))
  (:method "update" "(Landroid/view/View;II)V" (anchor width height) (:public)
    (dex-invoke-virtual this :self "update" "(Landroid/view/View;IIII)V" anchor 0 0 width height))
  (:method "update" "(Landroid/view/View;IIII)V" (anchor xoff yoff width height) (:public)
    (when (dex-if-gez width) (java-set-field "width" "I" width))
    (when (dex-if-gez height) (java-set-field "height" "I" height))
    (when (not (dex-if-nez (java-field "showing" "Z"))) (java-return))
    (let ((p (dex-check-cast "Landroid/view/WindowManager$LayoutParams;"
               (dex-invoke-virtual (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;")
                 "Landroid/widget/PopupWindow$PopupDecorView;" "getLayoutParams"
                 "()Landroid/view/ViewGroup$LayoutParams;"))))
      (when (dex-if-gez width) (dex-iput p "Landroid/view/ViewGroup$LayoutParams;" "width" "I" width))
      (when (dex-if-gez height) (dex-iput p "Landroid/view/ViewGroup$LayoutParams;" "height" "I" height))
      (dex-invoke-direct this :self "place"
        "(Landroid/view/View;IIILandroid/view/WindowManager$LayoutParams;)V" anchor xoff yoff
        (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
          (dex-sget "Landroid/view/Gravity;" "START" "I")) p)
      (dex-invoke-interface (java-field "windowManager" "Landroid/view/WindowManager;")
        "Landroid/view/WindowManager;" "updateViewLayout"
        "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
        (java-field "decor" "Landroid/widget/PopupWindow$PopupDecorView;") p))))
(java-class "Landroid/widget/PopupWindow$OnDismissListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/PopupWindow.java" :outer "Landroid/widget/PopupWindow;")
  (:method "onDismiss" "()V" () (:public :abstract)))
(java-class "Landroid/widget/PopupWindow$PopupDecorView;"
  (:super "Landroid/widget/FrameLayout;" :access (:private :final) :source "android/widget/PopupWindow.java"
    :outer "Landroid/widget/PopupWindow;")
  (:field "this$0" "Landroid/widget/PopupWindow;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/PopupWindow;Landroid/content/Context;)V" (%outer context) (:constructor)
    (java-set-field "this$0" "Landroid/widget/PopupWindow;" %outer)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>" "(Landroid/content/Context;)V" context))
  (:method "dispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (when (dex-if-eq (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getKeyCode" "()I")
            (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_BACK" "I"))
      (progn
        (when (and
                (dex-if-eq (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getAction" "()I")
                  (dex-sget "Landroid/view/KeyEvent;" "ACTION_UP" "I"))
                (not (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isCanceled" "()Z"))))
          (dex-invoke-virtual (java-field "this$0" "Landroid/widget/PopupWindow;")
            "Landroid/widget/PopupWindow;" "dismiss" "()V"))
        (java-return 1)))
    (java-return (dex-invoke-super this "Landroid/widget/FrameLayout;" "dispatchKeyEvent"
                   "(Landroid/view/KeyEvent;)Z" event)))
  (:method "dispatchTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (when (and
            (dex-if-nez (dex-iget-object (java-field "this$0" "Landroid/widget/PopupWindow;")
                          "Landroid/widget/PopupWindow;" "touchInterceptor"
                          "Landroid/view/View$OnTouchListener;"))
            (dex-if-nez (dex-invoke-interface
                          (dex-iget-object (java-field "this$0" "Landroid/widget/PopupWindow;")
                            "Landroid/widget/PopupWindow;" "touchInterceptor"
                            "Landroid/view/View$OnTouchListener;") "Landroid/view/View$OnTouchListener;"
                          "onTouch" "(Landroid/view/View;Landroid/view/MotionEvent;)Z" this event)))
      (java-return 1))
    (java-return (dex-invoke-super this "Landroid/widget/FrameLayout;" "dispatchTouchEvent"
                   "(Landroid/view/MotionEvent;)Z" event)))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (let ((x (dex-float-to-int (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getX" "()F"))))
      (let ((y (dex-float-to-int (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getY" "()F"))))
        (let ((outside-down (b2i (and
                                   (dex-if-eq
                                     (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getAction" "()I")
                                     (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
                                   (or
                                     (or
                                       (or
                                         (dex-if-ltz x)
                                         (dex-if-ge x (dex-invoke-virtual this :self "getWidth" "()I")))
                                       (dex-if-ltz y))
                                     (dex-if-ge y (dex-invoke-virtual this :self "getHeight" "()I")))))))
          (when (or
                  (dex-if-nez outside-down)
                  (dex-if-eq (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getAction" "()I")
                    (dex-sget "Landroid/view/MotionEvent;" "ACTION_OUTSIDE" "I")))
            (progn
              (dex-invoke-virtual (java-field "this$0" "Landroid/widget/PopupWindow;")
                "Landroid/widget/PopupWindow;" "dismiss" "()V")
              (java-return 1)))
          (java-return (dex-invoke-super this "Landroid/widget/FrameLayout;" "onTouchEvent"
                         "(Landroid/view/MotionEvent;)Z" event)))))))
(java-class "Landroid/widget/ProgressBar;"
  (:super "Landroid/view/View;" :access (:public) :source "android/widget/ProgressBar.java")
  (:field "MAX_LEVEL" "I" (:private :static :final) 10000)
  (:field "min" "I" (:private))
  (:field "max" "I" (:private))
  (:field "progress" "I" (:private))
  (:field "secondaryProgress" "I" (:private))
  (:field "indeterminate" "Z" (:private))
  (:field "onlyIndeterminate" "Z" (:private))
  (:field "progressDrawable" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "progressTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "indeterminateTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "progressBackgroundTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "secondaryProgressTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "progressTintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:field "progressBackgroundTintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:field "indeterminateTintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:field "ID_BACKGROUND" "I" (:private :static :final) 16908288)
  (:field "ID_SECONDARY_PROGRESS" "I" (:private :static :final) 16908303)
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "max" "I" 100)
    (when (dex-if-nez attrs)
      (let ((ns (dex-const-string "http://schemas.android.com/apk/res/android")))
        (java-set-field "max" "I"
          (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
            "(Ljava/lang/String;Ljava/lang/String;I)I" ns (dex-const-string "max") (java-field "max" "I")))
        (java-set-field "progress" "I"
          (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
            "(Ljava/lang/String;Ljava/lang/String;I)I" ns (dex-const-string "progress") 0))
        (java-set-field "indeterminate" "Z"
          (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
            "(Ljava/lang/String;Ljava/lang/String;Z)Z" ns (dex-const-string "indeterminate") 0))
        (java-set-field "onlyIndeterminate" "Z"
          (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
            "(Ljava/lang/String;Ljava/lang/String;Z)Z" ns (dex-const-string "indeterminateOnly") 0)))))
  (:method "isIndeterminate" "()Z" () (:public :synchronized) (java-return (java-field "indeterminate" "Z")))
  (:method "setIndeterminate" "(Z)V" (indeterminate) (:public :synchronized)
    (when (and
            (or (not (dex-if-nez (java-field "onlyIndeterminate" "Z"))) (dex-if-nez indeterminate))
            (dex-if-ne indeterminate (java-field "indeterminate" "Z")))
      (progn
        (java-set-field "indeterminate" "Z" indeterminate)
        (dex-invoke-direct this :self "animateIndeterminate" "()V")
        (dex-invoke-virtual this :self "invalidate" "()V"))))
  (:method "animateIndeterminate" "()V" () (:private)
    :form
    (let ((a 0))
      (block method
        (when (java-instance a "Landroid/graphics/drawable/Animatable;"
                (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;"))
          (if (and
                (dex-if-nez (java-field "indeterminate" "Z"))
                (dex-if-nez (dex-invoke-virtual this :self "isAttachedToWindow" "()Z")))
            (dex-invoke-interface a "Landroid/graphics/drawable/Animatable;" "start" "()V")
            (dex-invoke-interface a "Landroid/graphics/drawable/Animatable;" "stop" "()V"))))))
  (:method "getIndeterminateDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")))
  (:method "setIndeterminateDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public)
    (when (dex-if-eq (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;") d)
      (java-return))
    (when (dex-if-nez (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setCallback"
        "(Landroid/graphics/drawable/Drawable$Callback;)V" 0))
    (java-set-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;" d)
    (when (dex-if-nez d)
      (progn
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
        (when (dex-if-nez (java-field "indeterminateTint" "Landroid/content/res/ColorStateList;"))
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintList"
            "(Landroid/content/res/ColorStateList;)V"
            (java-field "indeterminateTint" "Landroid/content/res/ColorStateList;")))))
    (dex-invoke-direct this :self "animateIndeterminate" "()V")
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getProgressDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")))
  (:method "setProgressDrawable" "(Landroid/graphics/drawable/Drawable;)V" (d) (:public)
    (when (dex-if-eq (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;") d) (java-return))
    (when (dex-if-nez (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setCallback"
        "(Landroid/graphics/drawable/Drawable$Callback;)V" 0))
    (java-set-field "progressDrawable" "Landroid/graphics/drawable/Drawable;" d)
    (when (dex-if-nez d)
      (progn
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setCallback"
          "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
        (when (dex-if-nez (java-field "progressTint" "Landroid/content/res/ColorStateList;"))
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintList"
            "(Landroid/content/res/ColorStateList;)V"
            (java-field "progressTint" "Landroid/content/res/ColorStateList;")))
        (dex-invoke-direct this :self "refreshLevel" "()V")))
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setProgressTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "progressTint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getProgressTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "progressTint" "Landroid/content/res/ColorStateList;")))
  (:method "setProgressTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (mode) (:public)
    (java-set-field "progressTintMode" "Landroid/graphics/PorterDuff$Mode;" mode)
    (when (and
            (dex-if-nez (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
            (dex-if-nez mode))
      (dex-invoke-virtual (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" mode)))
  (:method "getProgressTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "progressTintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "setProgressBackgroundTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "progressBackgroundTint" "Landroid/content/res/ColorStateList;" tint)
    (let ((d (dex-invoke-direct this :self "layer" "(I)Landroid/graphics/drawable/Drawable;"
               (dex-sget :self "ID_BACKGROUND" "I"))))
      (when (dex-if-nez d)
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintList"
          "(Landroid/content/res/ColorStateList;)V" tint))))
  (:method "getProgressBackgroundTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "progressBackgroundTint" "Landroid/content/res/ColorStateList;")))
  (:method "setProgressBackgroundTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (mode) (:public)
    (java-set-field "progressBackgroundTintMode" "Landroid/graphics/PorterDuff$Mode;" mode)
    (let ((d (dex-invoke-direct this :self "layer" "(I)Landroid/graphics/drawable/Drawable;"
               (dex-sget :self "ID_BACKGROUND" "I"))))
      (when (and (dex-if-nez d) (dex-if-nez mode))
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintMode"
          "(Landroid/graphics/PorterDuff$Mode;)V" mode))))
  (:method "getProgressBackgroundTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "progressBackgroundTintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "setSecondaryProgressTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "secondaryProgressTint" "Landroid/content/res/ColorStateList;" tint)
    (let ((d (dex-invoke-direct this :self "layer" "(I)Landroid/graphics/drawable/Drawable;"
               (dex-sget :self "ID_SECONDARY_PROGRESS" "I"))))
      (when (dex-if-nez d)
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintList"
          "(Landroid/content/res/ColorStateList;)V" tint))))
  (:method "getSecondaryProgressTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "secondaryProgressTint" "Landroid/content/res/ColorStateList;")))
  (:method "setIndeterminateTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (mode) (:public)
    (java-set-field "indeterminateTintMode" "Landroid/graphics/PorterDuff$Mode;" mode)
    (when (and
            (dex-if-nez (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;"))
            (dex-if-nez mode))
      (dex-invoke-virtual (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" mode)))
  (:method "getIndeterminateTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "indeterminateTintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "layer" "(I)Landroid/graphics/drawable/Drawable;" (id) (:private)
    :form
    (let ((l 0))
      (block method
        (java-return (if (java-instance l "Landroid/graphics/drawable/LayerDrawable;"
                           (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
                       (dex-invoke-virtual l "Landroid/graphics/drawable/LayerDrawable;"
                         "findDrawableByLayerId" "(I)Landroid/graphics/drawable/Drawable;" id)
                       0)))))
  (:method "setIndeterminateTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "indeterminateTint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getIndeterminateTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "indeterminateTint" "Landroid/content/res/ColorStateList;")))
  (:method "setProgress" "(I)V" (progress) (:public :synchronized)
    (dex-invoke-virtual this :self "setProgressInternal" "(IZ)Z" progress 0))
  (:method "setProgress" "(IZ)V" (progress animate) (:public)
    (dex-invoke-virtual this :self "setProgressInternal" "(IZ)Z" progress 0))
  (:method "setProgressInternal" "(IZ)Z" (progress from-user) (:synchronized)
    (when (dex-if-nez (java-field "indeterminate" "Z")) (java-return 0))
    (setq progress (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" (java-field "min" "I")
                     (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (java-field "max" "I") progress)))
    (when (dex-if-eq progress (java-field "progress" "I")) (java-return 0))
    (java-set-field "progress" "I" progress)
    (dex-invoke-direct this :self "refreshLevel" "()V")
    (dex-invoke-virtual this :self "onProgressRefresh" "(Z)V" from-user)
    (java-return 1))
  (:method "onProgressRefresh" "(Z)V" (from-user) ())
  (:method "setSecondaryProgress" "(I)V" (secondary-progress) (:public :synchronized)
    (when (dex-if-nez (java-field "indeterminate" "Z")) (java-return))
    (java-set-field "secondaryProgress" "I"
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" (java-field "min" "I")
        (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" (java-field "max" "I") secondary-progress)))
    (dex-invoke-direct this :self "refreshLevel" "()V"))
  (:method "getProgress" "()I" () (:public :synchronized)
    (java-return (if (dex-if-nez (java-field "indeterminate" "Z")) 0 (java-field "progress" "I"))))
  (:method "getSecondaryProgress" "()I" () (:public :synchronized)
    (java-return (if (dex-if-nez (java-field "indeterminate" "Z")) 0 (java-field "secondaryProgress" "I"))))
  (:method "getMin" "()I" () (:public :synchronized) (java-return (java-field "min" "I")))
  (:method "getMax" "()I" () (:public :synchronized) (java-return (java-field "max" "I")))
  (:method "setMin" "(I)V" (min) (:public :synchronized)
    (java-set-field "min" "I" (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" min (java-field "max" "I")))
    (when (dex-if-lt (java-field "progress" "I") (java-field "min" "I"))
      (dex-invoke-virtual this :self "setProgressInternal" "(IZ)Z" (java-field "min" "I") 0))
    (dex-invoke-direct this :self "refreshLevel" "()V"))
  (:method "setMax" "(I)V" (max) (:public :synchronized)
    (java-set-field "max" "I" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max (java-field "min" "I")))
    (when (dex-if-gt (java-field "progress" "I") (java-field "max" "I"))
      (java-set-field "progress" "I" (java-field "max" "I")))
    (when (dex-if-gt (java-field "secondaryProgress" "I") (java-field "max" "I"))
      (java-set-field "secondaryProgress" "I" (java-field "max" "I")))
    (dex-invoke-direct this :self "refreshLevel" "()V"))
  (:method "incrementProgressBy" "(I)V" (diff) (:public :final :synchronized)
    (dex-invoke-virtual this :self "setProgress" "(I)V" (dex-add-int (java-field "progress" "I") diff)))
  (:method "incrementSecondaryProgressBy" "(I)V" (diff) (:public :final :synchronized)
    (dex-invoke-virtual this :self "setSecondaryProgress" "(I)V"
      (dex-add-int (java-field "secondaryProgress" "I") diff)))
  (:method "level" "(I)I" (value) ()
    (let ((range (dex-sub-int (java-field "max" "I") (java-field "min" "I"))))
      (java-return (if (dex-if-gtz range)
                     (dex-long-to-int (dex-div-long
                                        (dex-mul-long
                                          (dex-int-to-long (dex-sub-int value (java-field "min" "I")))
                                          (dex-int-to-long (dex-sget :self "MAX_LEVEL" "I")))
                                        (dex-int-to-long range)))
                     0))))
  (:method "refreshLevel" "()V" () (:private)
    (when (dex-if-nez (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setLevel" "(I)Z"
        (dex-invoke-virtual this :self "level" "(I)I" (java-field "progress" "I"))))
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "onAttachedToWindow" "()V" () (:protected)
    (dex-invoke-super this "Landroid/view/View;" "onAttachedToWindow" "()V")
    (dex-invoke-direct this :self "animateIndeterminate" "()V"))
  (:method "onDetachedFromWindow" "()V" () (:protected)
    :form
    (let ((a 0))
      (block method
        (when (java-instance a "Landroid/graphics/drawable/Animatable;"
                (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;"))
          (dex-invoke-interface a "Landroid/graphics/drawable/Animatable;" "stop" "()V"))
        (dex-invoke-super this "Landroid/view/View;" "onDetachedFromWindow" "()V"))))
  (:method "verifyDrawable" "(Landroid/graphics/drawable/Drawable;)Z" (who) (:protected)
    (java-return (b2i (or
                        (or
                          (dex-if-eq who (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
                          (dex-if-eq who (java-field "indeterminateDrawable"
                                           "Landroid/graphics/drawable/Drawable;")))
                        (dex-if-nez (dex-invoke-super this "Landroid/view/View;" "verifyDrawable"
                                      "(Landroid/graphics/drawable/Drawable;)Z" who))))))
  (:method "drawableStateChanged" "()V" () (:protected)
    (dex-invoke-super this "Landroid/view/View;" "drawableStateChanged" "()V")
    (let ((state (dex-invoke-virtual this :self "getDrawableState" "()[I")))
      (when (and
              (dex-if-nez (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))
              (dex-if-nez (dex-invoke-virtual
                            (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")
                            "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
        (dex-invoke-virtual (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;")
          "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z" state))
      (when (and
              (dex-if-nez (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;"))
              (dex-if-nez (dex-invoke-virtual
                            (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")
                            "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
        (dex-invoke-virtual (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")
          "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z" state))))
  (:method "current" "()Landroid/graphics/drawable/Drawable;" () ()
    (java-return (if (dex-if-nez (java-field "indeterminate" "Z"))
                   (java-field "indeterminateDrawable" "Landroid/graphics/drawable/Drawable;")
                   (java-field "progressDrawable" "Landroid/graphics/drawable/Drawable;"))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((d (dex-invoke-virtual this :self "current" "()Landroid/graphics/drawable/Drawable;")))
      (let ((w (if (dex-if-nez d)
                 (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                   (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I"))
                 0)))
        (let ((h (if (dex-if-nez d)
                   (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                     (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I"))
                   0)))
          (setq w (dex-add-int w (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                                   (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
          (setq h (dex-add-int h (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                                   (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
          (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
            (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I"
              (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" w
                (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")) width-measure-spec 0)
            (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I"
              (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" h
                (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")) height-measure-spec 0))))))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected :synchronized)
    (let ((d (dex-invoke-virtual this :self "current" "()Landroid/graphics/drawable/Drawable;")))
      (when (dex-if-eqz d) (java-return))
      (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V"
        (dex-invoke-virtual this :self "getPaddingLeft" "()I")
        (dex-invoke-virtual this :self "getPaddingTop" "()I")
        (dex-sub-int (dex-invoke-virtual this :self "getWidth" "()I")
          (dex-invoke-virtual this :self "getPaddingRight" "()I"))
        (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
          (dex-invoke-virtual this :self "getPaddingBottom" "()I")))
      (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V"
        canvas)))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/RadioButton;"
  (:super "Landroid/widget/CompoundButton;" :access (:public) :source "android/widget/RadioButton.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CompoundButton;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "toggle" "()V" () (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isChecked" "()Z")))
      (dex-invoke-super this "Landroid/widget/CompoundButton;" "toggle" "()V")))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/RadioGroup;"
  (:super "Landroid/widget/LinearLayout;" :access (:public) :source "android/widget/RadioGroup.java")
  (:field "checkedId" "I" (:private))
  (:field "protectFromCheckedChange" "Z" (:private))
  (:field "onCheckedChangeListener" "Landroid/widget/RadioGroup$OnCheckedChangeListener;" (:private))
  (:field "childListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/LinearLayout;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "checkedId" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I"))
    (java-set-field "childListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;"
      (dex-invoke-custom "Landroid/widget/CompoundButton$OnCheckedChangeListener;" "onCheckedChanged"
        "(Landroid/widget/CompoundButton;Z)V"
        (:invoke-direct :self "lambda$new$0" "(Landroid/widget/CompoundButton;Z)V") this))
    (dex-invoke-virtual this :self "setOrientation" "(I)V"
      (dex-sget "Landroid/widget/LinearLayout;" "VERTICAL" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/LinearLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "checkedId" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I"))
    (java-set-field "childListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;"
      (dex-invoke-custom "Landroid/widget/CompoundButton$OnCheckedChangeListener;" "onCheckedChanged"
        "(Landroid/widget/CompoundButton;Z)V"
        (:invoke-direct :self "lambda$new$1" "(Landroid/widget/CompoundButton;Z)V") this))
    (when (or
            (dex-if-eqz attrs)
            (dex-if-eqz (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeValue"
                          "(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;"
                          (dex-const-string "http://schemas.android.com/apk/res/android")
                          (dex-const-string "orientation"))))
      (dex-invoke-virtual this :self "setOrientation" "(I)V"
        (dex-sget "Landroid/widget/LinearLayout;" "VERTICAL" "I"))))
  (:method "onViewAdded" "(Landroid/view/View;)V" (child) (:protected)
    :form
    (let ((b 0))
      (block method
        (dex-invoke-super this "Landroid/widget/LinearLayout;" "onViewAdded" "(Landroid/view/View;)V" child)
        (when (not (java-instance b "Landroid/widget/RadioButton;" child)) (java-return))
        (when (dex-if-eq (dex-invoke-virtual b "Landroid/widget/RadioButton;" "getId" "()I")
                (dex-sget "Landroid/view/View;" "NO_ID" "I"))
          (dex-invoke-virtual b "Landroid/widget/RadioButton;" "setId" "(I)V"
            (dex-invoke-static "Landroid/view/View;" "generateViewId" "()I")))
        (dex-iput-object b "Landroid/widget/CompoundButton;" "widgetListener"
          "Landroid/widget/CompoundButton$OnCheckedChangeListener;"
          (java-field "childListener" "Landroid/widget/CompoundButton$OnCheckedChangeListener;"))
        (when (dex-if-nez (dex-invoke-virtual b "Landroid/widget/RadioButton;" "isChecked" "()Z"))
          (progn
            (java-set-field "protectFromCheckedChange" "Z" 1)
            (when (dex-if-ne (java-field "checkedId" "I") (dex-sget "Landroid/view/View;" "NO_ID" "I"))
              (dex-invoke-direct this :self "setCheckedStateForView" "(IZ)V" (java-field "checkedId" "I") 0))
            (java-set-field "protectFromCheckedChange" "Z" 0)
            (dex-invoke-direct this :self "setCheckedId" "(I)V"
              (dex-invoke-virtual b "Landroid/widget/RadioButton;" "getId" "()I")))))))
  (:method "onViewRemoved" "(Landroid/view/View;)V" (child) (:protected)
    :form
    (let ((b 0))
      (block method
        (when (java-instance b "Landroid/widget/RadioButton;" child)
          (dex-iput-object b "Landroid/widget/CompoundButton;" "widgetListener"
            "Landroid/widget/CompoundButton$OnCheckedChangeListener;" 0))
        (dex-invoke-super this "Landroid/widget/LinearLayout;" "onViewRemoved" "(Landroid/view/View;)V" child))))
  (:method "check" "(I)V" (id) (:public)
    (when (and
            (dex-if-ne id (dex-sget "Landroid/view/View;" "NO_ID" "I"))
            (dex-if-eq id (java-field "checkedId" "I")))
      (java-return))
    (when (dex-if-ne (java-field "checkedId" "I") (dex-sget "Landroid/view/View;" "NO_ID" "I"))
      (dex-invoke-direct this :self "setCheckedStateForView" "(IZ)V" (java-field "checkedId" "I") 0))
    (when (dex-if-ne id (dex-sget "Landroid/view/View;" "NO_ID" "I"))
      (dex-invoke-direct this :self "setCheckedStateForView" "(IZ)V" id 1))
    (dex-invoke-direct this :self "setCheckedId" "(I)V" id))
  (:method "clearCheck" "()V" () (:public)
    (dex-invoke-virtual this :self "check" "(I)V" (dex-sget "Landroid/view/View;" "NO_ID" "I")))
  (:method "getCheckedRadioButtonId" "()I" () (:public) (java-return (java-field "checkedId" "I")))
  (:method "setOnCheckedChangeListener" "(Landroid/widget/RadioGroup$OnCheckedChangeListener;)V" (listener)
      (:public)
    (java-set-field "onCheckedChangeListener" "Landroid/widget/RadioGroup$OnCheckedChangeListener;" listener))
  (:method "setCheckedId" "(I)V" (id) (:private)
    (when (dex-if-eq id (java-field "checkedId" "I")) (java-return))
    (java-set-field "checkedId" "I" id)
    (when (dex-if-nez (java-field "onCheckedChangeListener"
                        "Landroid/widget/RadioGroup$OnCheckedChangeListener;"))
      (dex-invoke-interface
        (java-field "onCheckedChangeListener" "Landroid/widget/RadioGroup$OnCheckedChangeListener;")
        "Landroid/widget/RadioGroup$OnCheckedChangeListener;" "onCheckedChanged"
        "(Landroid/widget/RadioGroup;I)V" this id)))
  (:method "setCheckedStateForView" "(IZ)V" (view-id checked) (:private)
    :form
    (let ((b 0))
      (block method
        (let ((v (dex-invoke-virtual this :self "findViewById" "(I)Landroid/view/View;" view-id)))
          (when (java-instance b "Landroid/widget/RadioButton;" v)
            (let ((old (java-field "protectFromCheckedChange" "Z")))
              (java-set-field "protectFromCheckedChange" "Z" 1)
              (dex-invoke-virtual b "Landroid/widget/RadioButton;" "setChecked" "(Z)V" checked)
              (java-set-field "protectFromCheckedChange" "Z" old)))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "lambda$new$0" "(Landroid/widget/CompoundButton;Z)V" (button is-checked) (:private :synthetic)
    (when (dex-if-nez (java-field "protectFromCheckedChange" "Z")) (java-return))
    (java-set-field "protectFromCheckedChange" "Z" 1)
    (when (dex-if-ne (java-field "checkedId" "I") (dex-sget "Landroid/view/View;" "NO_ID" "I"))
      (dex-invoke-direct this :self "setCheckedStateForView" "(IZ)V" (java-field "checkedId" "I") 0))
    (java-set-field "protectFromCheckedChange" "Z" 0)
    (dex-invoke-direct this :self "setCheckedId" "(I)V"
      (dex-invoke-virtual button "Landroid/widget/CompoundButton;" "getId" "()I")))
  (:method "lambda$new$1" "(Landroid/widget/CompoundButton;Z)V" (button is-checked) (:private :synthetic)
    (when (dex-if-nez (java-field "protectFromCheckedChange" "Z")) (java-return))
    (java-set-field "protectFromCheckedChange" "Z" 1)
    (when (dex-if-ne (java-field "checkedId" "I") (dex-sget "Landroid/view/View;" "NO_ID" "I"))
      (dex-invoke-direct this :self "setCheckedStateForView" "(IZ)V" (java-field "checkedId" "I") 0))
    (java-set-field "protectFromCheckedChange" "Z" 0)
    (dex-invoke-direct this :self "setCheckedId" "(I)V"
      (dex-invoke-virtual button "Landroid/widget/CompoundButton;" "getId" "()I"))))
(java-class "Landroid/widget/RadioGroup$OnCheckedChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/RadioGroup.java" :outer "Landroid/widget/RadioGroup;")
  (:method "onCheckedChanged" "(Landroid/widget/RadioGroup;I)V" (group checked-id) (:public :abstract)))
(java-class "Landroid/widget/RatingBar;"
  (:super "Landroid/widget/AbsSeekBar;" :access (:public) :source "android/widget/RatingBar.java")
  (:field "numStars" "I" (:private))
  (:field "stepSize" "F" (:private))
  (:field "indicator" "Z" (:private))
  (:field "listener" "Landroid/widget/RatingBar$OnRatingBarChangeListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsSeekBar;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "numStars" "I" 5)
    (java-set-field "stepSize" "F" (dex-const-float #x3F000000))
    (when (dex-if-nez attrs)
      (let ((ns (dex-const-string "http://schemas.android.com/apk/res/android")))
        (java-set-field "numStars" "I"
          (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 1
            (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
              "(Ljava/lang/String;Ljava/lang/String;I)I" ns (dex-const-string "numStars")
              (java-field "numStars" "I"))))
        (let ((step (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeFloatValue"
                      "(Ljava/lang/String;Ljava/lang/String;F)F" ns (dex-const-string "stepSize")
                      (java-field "stepSize" "F"))))
          (when (dex-if-gtz (dex-cmpl-float step (dex-int-to-float 0))) (java-set-field "stepSize" "F" step))
          (java-set-field "indicator" "Z"
            (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
              "(Ljava/lang/String;Ljava/lang/String;Z)Z" ns (dex-const-string "isIndicator") 0)))))
    (dex-invoke-virtual this :self "setMax" "(I)V"
      (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
        (dex-div-float (dex-int-to-float (java-field "numStars" "I")) (java-field "stepSize" "F"))))
    (when (dex-if-nez attrs)
      (dex-invoke-virtual this :self "setRating" "(F)V"
        (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeFloatValue"
          "(Ljava/lang/String;Ljava/lang/String;F)F"
          (dex-const-string "http://schemas.android.com/apk/res/android") (dex-const-string "rating")
          (dex-int-to-float 0)))))
  (:method "setOnRatingBarChangeListener" "(Landroid/widget/RatingBar$OnRatingBarChangeListener;)V" (listener)
      (:public)
    (java-set-field "listener" "Landroid/widget/RatingBar$OnRatingBarChangeListener;" listener))
  (:method "getOnRatingBarChangeListener" "()Landroid/widget/RatingBar$OnRatingBarChangeListener;" ()
      (:public)
    (java-return (java-field "listener" "Landroid/widget/RatingBar$OnRatingBarChangeListener;")))
  (:method "setIsIndicator" "(Z)V" (is-indicator) (:public)
    (java-set-field "indicator" "Z" is-indicator)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" (b2i (not (dex-if-nez is-indicator)))))
  (:method "isIndicator" "()Z" () (:public) (java-return (java-field "indicator" "Z")))
  (:method "setNumStars" "(I)V" (num-stars) (:public)
    (when (dex-if-lez num-stars) (java-return))
    (let ((rating (dex-invoke-virtual this :self "getRating" "()F")))
      (java-set-field "numStars" "I" num-stars)
      (dex-invoke-virtual this :self "setMax" "(I)V"
        (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
          (dex-div-float (dex-int-to-float num-stars) (java-field "stepSize" "F"))))
      (dex-invoke-virtual this :self "setRating" "(F)V" rating)
      (dex-invoke-virtual this :self "requestLayout" "()V")))
  (:method "getNumStars" "()I" () (:public) (java-return (java-field "numStars" "I")))
  (:method "setRating" "(F)V" (rating) (:public)
    (dex-invoke-virtual this :self "setProgress" "(I)V"
      (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I" (dex-div-float rating (java-field "stepSize" "F")))))
  (:method "getRating" "()F" () (:public)
    (java-return (dex-mul-float (dex-int-to-float (dex-invoke-virtual this :self "getProgress" "()I"))
                   (java-field "stepSize" "F"))))
  (:method "setStepSize" "(F)V" (step-size) (:public)
    (when (dex-if-lez (dex-cmpg-float step-size (dex-int-to-float 0))) (java-return))
    (let ((rating (dex-invoke-virtual this :self "getRating" "()F")))
      (java-set-field "stepSize" "F" step-size)
      (dex-invoke-virtual this :self "setMax" "(I)V"
        (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
          (dex-div-float (dex-int-to-float (java-field "numStars" "I")) step-size)))
      (dex-invoke-virtual this :self "setRating" "(F)V" rating)))
  (:method "getStepSize" "()F" () (:public) (java-return (java-field "stepSize" "F")))
  (:method "onProgressRefresh" "(Z)V" (from-user) ()
    (when (dex-if-nez (java-field "listener" "Landroid/widget/RatingBar$OnRatingBarChangeListener;"))
      (dex-invoke-interface (java-field "listener" "Landroid/widget/RatingBar$OnRatingBarChangeListener;")
        "Landroid/widget/RatingBar$OnRatingBarChangeListener;" "onRatingChanged"
        "(Landroid/widget/RatingBar;FZ)V" this (dex-invoke-virtual this :self "getRating" "()F") from-user)))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (java-return (b2i (and
                        (not (dex-if-nez (java-field "indicator" "Z")))
                        (dex-if-nez (dex-invoke-super this "Landroid/widget/AbsSeekBar;" "onTouchEvent"
                                      "(Landroid/view/MotionEvent;)Z" event))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/RatingBar$OnRatingBarChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/RatingBar.java" :outer "Landroid/widget/RatingBar;")
  (:method "onRatingChanged" "(Landroid/widget/RatingBar;FZ)V" (rating-bar rating from-user)
      (:public :abstract)))
(java-class "Landroid/widget/RelativeLayout;"
  (:super "Landroid/view/ViewGroup;" :access (:public) :source "android/widget/RelativeLayout.java")
  (:field "TRUE" "I" (:public :static :final) -1)
  (:field "LEFT_OF" "I" (:public :static :final) 0)
  (:field "RIGHT_OF" "I" (:public :static :final) 1)
  (:field "ABOVE" "I" (:public :static :final) 2)
  (:field "BELOW" "I" (:public :static :final) 3)
  (:field "ALIGN_BASELINE" "I" (:public :static :final) 4)
  (:field "ALIGN_LEFT" "I" (:public :static :final) 5)
  (:field "ALIGN_TOP" "I" (:public :static :final) 6)
  (:field "ALIGN_RIGHT" "I" (:public :static :final) 7)
  (:field "ALIGN_BOTTOM" "I" (:public :static :final) 8)
  (:field "ALIGN_PARENT_LEFT" "I" (:public :static :final) 9)
  (:field "ALIGN_PARENT_TOP" "I" (:public :static :final) 10)
  (:field "ALIGN_PARENT_RIGHT" "I" (:public :static :final) 11)
  (:field "ALIGN_PARENT_BOTTOM" "I" (:public :static :final) 12)
  (:field "CENTER_IN_PARENT" "I" (:public :static :final) 13)
  (:field "CENTER_HORIZONTAL" "I" (:public :static :final) 14)
  (:field "CENTER_VERTICAL" "I" (:public :static :final) 15)
  (:field "START_OF" "I" (:public :static :final) 16)
  (:field "END_OF" "I" (:public :static :final) 17)
  (:field "ALIGN_START" "I" (:public :static :final) 18)
  (:field "ALIGN_END" "I" (:public :static :final) 19)
  (:field "ALIGN_PARENT_START" "I" (:public :static :final) 20)
  (:field "ALIGN_PARENT_END" "I" (:public :static :final) 21)
  (:field "VERB_COUNT" "I" (:private :static :final) 22)
  (:field "UNSET" "I" (:private :static :final) -2147483648)
  (:field "NS" "Ljava/lang/String;" (:private :static :final)
    (dex-const-string "http://schemas.android.com/apk/res/android"))
  (:field "RULE_ATTRS" "[Ljava/lang/String;" (:private :static :final))
  (:field "gravity" "I" (:private))
  (:field "ignoreGravity" "I" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "ignoreGravity" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "ignoreGravity" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "ignoreGravity" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "START" "I")
        (dex-sget "Landroid/view/Gravity;" "TOP" "I")))
    (java-set-field "ignoreGravity" "I" (dex-sget "Landroid/view/View;" "NO_ID" "I")))
  (:method "setGravity" "(I)V" (gravity) (:public)
    (when (dex-if-ne (java-field "gravity" "I") gravity)
      (progn (java-set-field "gravity" "I" gravity) (dex-invoke-virtual this :self "requestLayout" "()V"))))
  (:method "getGravity" "()I" () (:public) (java-return (java-field "gravity" "I")))
  (:method "setHorizontalGravity" "(I)V" (horizontal-gravity) (:public)
    (dex-invoke-virtual this :self "setGravity" "(I)V"
      (dex-or-int
        (dex-and-int (java-field "gravity" "I")
          (dex-not-int (dex-sget "Landroid/view/Gravity;" "RELATIVE_HORIZONTAL_GRAVITY_MASK" "I")))
        (dex-and-int horizontal-gravity
          (dex-sget "Landroid/view/Gravity;" "RELATIVE_HORIZONTAL_GRAVITY_MASK" "I")))))
  (:method "setVerticalGravity" "(I)V" (vertical-gravity) (:public)
    (dex-invoke-virtual this :self "setGravity" "(I)V"
      (dex-or-int
        (dex-and-int (java-field "gravity" "I")
          (dex-not-int (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I")))
        (dex-and-int vertical-gravity (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I")))))
  (:method "setIgnoreGravity" "(I)V" (view-id) (:public) (java-set-field "ignoreGravity" "I" view-id))
  (:method "generateDefaultLayoutParams" "()Landroid/view/ViewGroup$LayoutParams;" () (:protected)
    (java-return (java-new "Landroid/widget/RelativeLayout$LayoutParams;" "(II)V"
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I")
                   (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I"))))
  (:method "generateLayoutParams" "(Landroid/util/AttributeSet;)Landroid/widget/RelativeLayout$LayoutParams;"
      (attrs) (:public)
    (java-return (java-new "Landroid/widget/RelativeLayout$LayoutParams;"
                   "(Landroid/content/Context;Landroid/util/AttributeSet;)V"
                   (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;") attrs)))
  (:method "generateLayoutParams"
      "(Landroid/view/ViewGroup$LayoutParams;)Landroid/view/ViewGroup$LayoutParams;" (lp) (:protected)
    :form
    (let ((l 0) (m 0))
      (block method
        (when (java-instance l "Landroid/widget/RelativeLayout$LayoutParams;" lp)
          (java-return (java-new "Landroid/widget/RelativeLayout$LayoutParams;"
                         "(Landroid/widget/RelativeLayout$LayoutParams;)V" l)))
        (when (java-instance m "Landroid/view/ViewGroup$MarginLayoutParams;" lp)
          (java-return (java-new "Landroid/widget/RelativeLayout$LayoutParams;"
                         "(Landroid/view/ViewGroup$MarginLayoutParams;)V" m)))
        (java-return (java-new "Landroid/widget/RelativeLayout$LayoutParams;"
                       "(Landroid/view/ViewGroup$LayoutParams;)V" lp)))))
  (:method "checkLayoutParams" "(Landroid/view/ViewGroup$LayoutParams;)Z" (p) (:protected)
    (java-return (b2i (dex-if-nez (dex-instance-of p "Landroid/widget/RelativeLayout$LayoutParams;")))))
  (:method "shouldDelayChildPressedState" "()Z" () (:public) (java-return 0))
  (:method "sorted" "()Ljava/util/ArrayList;" () (:private)
    (let ((pending (java-new "Ljava/util/ArrayList;" "()V")))
      (let ((out (java-new "Ljava/util/ArrayList;" "()V")))
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                      (setq i (dex-add-int i 1)))
            (when (dex-if-ne
                    (dex-invoke-virtual
                      (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)
                      "Landroid/view/View;" "getVisibility" "()I") (dex-sget "Landroid/view/View;" "GONE" "I"))
              (dex-invoke-virtual pending "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))))
        (java-loop ((not (dex-if-nez (dex-invoke-virtual pending "Ljava/util/ArrayList;" "isEmpty" "()Z"))))
          (let ((progress 0))
            (let* ((i-2 0))
              (java-loop ((dex-if-lt i-2 (dex-invoke-virtual pending "Ljava/util/ArrayList;" "size" "()I"))
                          (setq i-2 (dex-add-int i-2 1)))
                (let ((lp (dex-check-cast "Landroid/widget/RelativeLayout$LayoutParams;"
                            (dex-invoke-virtual
                              (dex-check-cast "Landroid/view/View;"
                                (dex-invoke-virtual pending "Ljava/util/ArrayList;" "get"
                                  "(I)Ljava/lang/Object;" i-2)) "Landroid/view/View;" "getLayoutParams"
                              "()Landroid/view/ViewGroup$LayoutParams;"))))
                  (let ((ready 1))
                    (java-for-each (verb "[I" (java-array "[I" (dex-sget :self "LEFT_OF" "I")
                                                (dex-sget :self "RIGHT_OF" "I") (dex-sget :self "ABOVE" "I")
                                                (dex-sget :self "BELOW" "I")
                                                (dex-sget :self "ALIGN_BASELINE" "I")
                                                (dex-sget :self "ALIGN_LEFT" "I")
                                                (dex-sget :self "ALIGN_TOP" "I")
                                                (dex-sget :self "ALIGN_RIGHT" "I")
                                                (dex-sget :self "ALIGN_BOTTOM" "I")))
                      (let ((id (dex-invoke-virtual lp "Landroid/widget/RelativeLayout$LayoutParams;" "rule"
                                  "(I)I" verb)))
                        (when (dex-if-lez id) (return-from continue))
                        (java-for-each (p "Ljava/util/ArrayList;" pending :as "Landroid/view/View;"
                                         :by dex-invoke-virtual)
                          (when (and
                                  (dex-if-eq (dex-invoke-virtual p "Landroid/view/View;" "getId" "()I") id)
                                  (dex-if-ne p (dex-check-cast "Landroid/view/View;"
                                                 (dex-invoke-virtual pending "Ljava/util/ArrayList;" "get"
                                                   "(I)Ljava/lang/Object;" i-2))))
                            (progn (setq ready 0) (return-from break))))
                        (when (not (dex-if-nez ready)) (return-from break))))
                    (when (dex-if-nez ready)
                      (progn
                        (dex-invoke-virtual out "Ljava/util/ArrayList;" "add" "(Ljava/lang/Object;)Z"
                          (dex-check-cast "Landroid/view/View;"
                            (dex-invoke-virtual pending "Ljava/util/ArrayList;" "remove"
                              "(I)Ljava/lang/Object;"
                              (let* ((%old-13 i-2) (%new-14 (dex-sub-int %old-13 1)))
                                (setq i-2 %new-14)
                                %old-13))))
                        (setq progress 1)))))))
            (when (not (dex-if-nez progress))
              (progn
                (dex-invoke-virtual out "Ljava/util/ArrayList;" "addAll" "(Ljava/util/Collection;)Z" pending)
                (return-from break)))))
        (java-return out))))
  (:method "anchor"
      "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;" (lp verb)
      (:private)
    (let ((id (dex-invoke-virtual lp "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I" verb)))
      (when (dex-if-lez id) (java-return 0))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                    (setq i (dex-add-int i 1)))
          (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
            (when (and
                    (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getId" "()I") id)
                    (dex-if-ne (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                      (dex-sget "Landroid/view/View;" "GONE" "I")))
              (java-return (dex-check-cast "Landroid/widget/RelativeLayout$LayoutParams;"
                             (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                               "()Landroid/view/ViewGroup$LayoutParams;")))))))
      (java-return 0)))
  (:method "spec" "(IIIIIZ)I" (start end dim def-start def-end known) (:private :static)
    (when (and (dex-if-ne start (dex-sget :self "UNSET" "I")) (dex-if-ne end (dex-sget :self "UNSET" "I")))
      (java-return (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I"
                     (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 (dex-sub-int end start))
                     (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
    (when (dex-if-gez dim)
      (java-return (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" dim
                     (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))
    (when (and (not (dex-if-nez known)) (dex-if-eq end (dex-sget :self "UNSET" "I")))
      (java-return (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" 0
                     (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))))
    (let ((avail (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                   (dex-sub-int (if (dex-if-ne end (dex-sget :self "UNSET" "I")) end def-end)
                     (if (dex-if-ne start (dex-sget :self "UNSET" "I")) start def-start)))))
      (java-return (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" avail
                     (if (dex-if-eq dim (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))
                       (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I")
                       (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))))))
  (:method "place" "(II)V" (my-w my-h) (:private)
    (let ((pl (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
      (let ((pt (dex-invoke-virtual this :self "getPaddingTop" "()I")))
        (let ((pr (dex-invoke-virtual this :self "getPaddingRight" "()I")))
          (let ((pb (dex-invoke-virtual this :self "getPaddingBottom" "()I")))
            (java-for-each (c "Ljava/util/ArrayList;"
                             (dex-invoke-direct this :self "sorted" "()Ljava/util/ArrayList;")
                             :as "Landroid/view/View;" :by dex-invoke-virtual)
              (let ((lp (dex-check-cast "Landroid/widget/RelativeLayout$LayoutParams;"
                          (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                            "()Landroid/view/ViewGroup$LayoutParams;"))))
                (let ((l (dex-sget :self "UNSET" "I")))
                  (let ((r (dex-sget :self "UNSET" "I")))
                    (let ((t% (dex-sget :self "UNSET" "I")))
                      (let ((b (dex-sget :self "UNSET" "I")))
                        (let ((a 0))
                          (if (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                    "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                    lp (dex-sget :self "LEFT_OF" "I"))))
                            (setq r (dex-sub-int
                                      (dex-sub-int
                                        (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "left" "I")
                                        (dex-iget a "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin"
                                          "I")) (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                  "rightMargin" "I")))
                            (when (and
                                    (and
                                      (dex-if-nez (dex-iget-boolean lp
                                                    "Landroid/widget/RelativeLayout$LayoutParams;"
                                                    "alignWithParent" "Z"))
                                      (dex-if-nez (dex-invoke-virtual lp
                                                    "Landroid/widget/RelativeLayout$LayoutParams;" "rule"
                                                    "(I)I" (dex-sget :self "LEFT_OF" "I"))))
                                    (dex-if-gez my-w))
                              (setq r (dex-sub-int (dex-sub-int my-w pr)
                                        (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                          "rightMargin" "I")))))
                          (if (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                    "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                    lp (dex-sget :self "RIGHT_OF" "I"))))
                            (setq l (dex-add-int
                                      (dex-add-int
                                        (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "right" "I")
                                        (dex-iget a "Landroid/view/ViewGroup$MarginLayoutParams;"
                                          "rightMargin" "I"))
                                      (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin"
                                        "I")))
                            (when (and
                                    (dex-if-nez (dex-iget-boolean lp
                                                  "Landroid/widget/RelativeLayout$LayoutParams;"
                                                  "alignWithParent" "Z"))
                                    (dex-if-nez (dex-invoke-virtual lp
                                                  "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I"
                                                  (dex-sget :self "RIGHT_OF" "I"))))
                              (setq l (dex-add-int pl (dex-iget lp
                                                        "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                        "leftMargin" "I")))))
                          (when (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                      "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                      lp (dex-sget :self "ALIGN_LEFT" "I"))))
                            (setq l (dex-add-int
                                      (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "left" "I")
                                      (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin"
                                        "I"))))
                          (when (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                      "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                      lp (dex-sget :self "ALIGN_RIGHT" "I"))))
                            (setq r (dex-sub-int
                                      (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "right" "I")
                                      (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin"
                                        "I"))))
                          (when (dex-if-nez (dex-invoke-virtual lp
                                              "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I"
                                              (dex-sget :self "ALIGN_PARENT_LEFT" "I")))
                            (setq l (dex-add-int pl (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                      "leftMargin" "I"))))
                          (when (and
                                  (dex-if-nez (dex-invoke-virtual lp
                                                "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I"
                                                (dex-sget :self "ALIGN_PARENT_RIGHT" "I")))
                                  (dex-if-gez my-w))
                            (setq r (dex-sub-int (dex-sub-int my-w pr)
                                      (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin"
                                        "I"))))
                          (if (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                    "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                    lp (dex-sget :self "ABOVE" "I"))))
                            (setq b (dex-sub-int
                                      (dex-sub-int
                                        (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "top" "I")
                                        (dex-iget a "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin"
                                          "I")) (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                  "bottomMargin" "I")))
                            (when (and
                                    (and
                                      (dex-if-nez (dex-iget-boolean lp
                                                    "Landroid/widget/RelativeLayout$LayoutParams;"
                                                    "alignWithParent" "Z"))
                                      (dex-if-nez (dex-invoke-virtual lp
                                                    "Landroid/widget/RelativeLayout$LayoutParams;" "rule"
                                                    "(I)I" (dex-sget :self "ABOVE" "I"))))
                                    (dex-if-gez my-h))
                              (setq b (dex-sub-int (dex-sub-int my-h pb)
                                        (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                          "bottomMargin" "I")))))
                          (if (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                    "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                    lp (dex-sget :self "BELOW" "I"))))
                            (setq t% (dex-add-int
                                       (dex-add-int
                                         (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "bottom"
                                           "I") (dex-iget a "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                  "bottomMargin" "I"))
                                       (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin"
                                         "I")))
                            (when (and
                                    (dex-if-nez (dex-iget-boolean lp
                                                  "Landroid/widget/RelativeLayout$LayoutParams;"
                                                  "alignWithParent" "Z"))
                                    (dex-if-nez (dex-invoke-virtual lp
                                                  "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I"
                                                  (dex-sget :self "BELOW" "I"))))
                              (setq t% (dex-add-int pt (dex-iget lp
                                                         "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                         "topMargin" "I")))))
                          (when (or
                                  (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                        "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                        lp (dex-sget :self "ALIGN_TOP" "I"))))
                                  (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                        "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                        lp (dex-sget :self "ALIGN_BASELINE" "I")))))
                            (setq t% (dex-add-int
                                       (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "top" "I")
                                       (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin"
                                         "I"))))
                          (when (dex-if-nez (setq a (dex-invoke-direct this :self "anchor"
                                                      "(Landroid/widget/RelativeLayout$LayoutParams;I)Landroid/widget/RelativeLayout$LayoutParams;"
                                                      lp (dex-sget :self "ALIGN_BOTTOM" "I"))))
                            (setq b (dex-sub-int
                                      (dex-iget a "Landroid/widget/RelativeLayout$LayoutParams;" "bottom" "I")
                                      (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                        "bottomMargin" "I"))))
                          (when (dex-if-nez (dex-invoke-virtual lp
                                              "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I"
                                              (dex-sget :self "ALIGN_PARENT_TOP" "I")))
                            (setq t% (dex-add-int pt (dex-iget lp
                                                       "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                       "topMargin" "I"))))
                          (when (and
                                  (dex-if-nez (dex-invoke-virtual lp
                                                "Landroid/widget/RelativeLayout$LayoutParams;" "rule" "(I)I"
                                                (dex-sget :self "ALIGN_PARENT_BOTTOM" "I")))
                                  (dex-if-gez my-h))
                            (setq b (dex-sub-int (dex-sub-int my-h pb)
                                      (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                        "bottomMargin" "I"))))
                          (let ((ws (dex-invoke-static :self "spec" "(IIIIIZ)I" l r
                                      (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "width" "I")
                                      (dex-add-int pl (dex-iget lp
                                                        "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                        "leftMargin" "I"))
                                      (dex-sub-int (dex-sub-int my-w pr)
                                        (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                          "rightMargin" "I")) (b2i (dex-if-gez my-w)))))
                            (let ((hs (dex-invoke-static :self "spec" "(IIIIIZ)I" t% b
                                        (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "height" "I")
                                        (dex-add-int pt (dex-iget lp
                                                          "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                          "topMargin" "I"))
                                        (dex-sub-int (dex-sub-int my-h pb)
                                          (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;"
                                            "bottomMargin" "I")) (b2i (dex-if-gez my-h)))))
                              (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V" ws hs)
                              (let ((w (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")))
                                (let ((h (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I")))
                                  (let ((center-h (b2i (or
                                                         (dex-if-nez (dex-invoke-virtual lp
                                                                       "Landroid/widget/RelativeLayout$LayoutParams;"
                                                                       "rule" "(I)I" (dex-sget
                                                                                       :self
                                                                                       "CENTER_IN_PARENT" "I")))
                                                         (dex-if-nez (dex-invoke-virtual lp
                                                                       "Landroid/widget/RelativeLayout$LayoutParams;"
                                                                       "rule" "(I)I" (dex-sget
                                                                                       :self
                                                                                       "CENTER_HORIZONTAL" "I")))))))
                                    (let ((center-v (b2i (or
                                                           (dex-if-nez (dex-invoke-virtual lp
                                                                         "Landroid/widget/RelativeLayout$LayoutParams;"
                                                                         "rule" "(I)I" (dex-sget
                                                                                         :self
                                                                                         "CENTER_IN_PARENT"
                                                                                         "I")))
                                                           (dex-if-nez (dex-invoke-virtual lp
                                                                         "Landroid/widget/RelativeLayout$LayoutParams;"
                                                                         "rule" "(I)I" (dex-sget
                                                                                         :self
                                                                                         "CENTER_VERTICAL" "I")))))))
                                      (when (and
                                              (dex-if-eq l (dex-sget :self "UNSET" "I"))
                                              (dex-if-eq r (dex-sget :self "UNSET" "I")))
                                        (if (and (dex-if-nez center-h) (dex-if-gez my-w))
                                          (setq l (dex-div-int (dex-sub-int my-w w) 2))
                                          (if (and
                                                (and
                                                  (dex-if-ne
                                                    (dex-invoke-virtual c "Landroid/view/View;" "getId" "()I")
                                                    (java-field "ignoreGravity" "I"))
                                                  (dex-if-gez my-w))
                                                (dex-if-eq
                                                  (dex-and-int
                                                    (dex-invoke-static "Landroid/view/Gravity;"
                                                      "getAbsoluteGravity" "(II)I" (java-field "gravity" "I")
                                                      (dex-invoke-virtual this :self "getLayoutDirection"
                                                        "()I")) (dex-sget "Landroid/view/Gravity;"
                                                                  "HORIZONTAL_GRAVITY_MASK" "I"))
                                                  (dex-sget "Landroid/view/Gravity;" "RIGHT" "I")))
                                            (setq l (dex-sub-int
                                                      (dex-sub-int (dex-sub-int my-w pr)
                                                        (dex-iget lp
                                                          "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                          "rightMargin" "I")) w))
                                            (setq l (dex-add-int pl (dex-iget lp
                                                                      "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                      "leftMargin" "I"))))))
                                      (if (dex-if-eq l (dex-sget :self "UNSET" "I"))
                                        (setq l (dex-sub-int r w))
                                        (setq r (dex-add-int l w)))
                                      (when (and
                                              (dex-if-eq t% (dex-sget :self "UNSET" "I"))
                                              (dex-if-eq b (dex-sget :self "UNSET" "I")))
                                        (if (and (dex-if-nez center-v) (dex-if-gez my-h))
                                          (setq t% (dex-div-int (dex-sub-int my-h h) 2))
                                          (if (and
                                                (and
                                                  (dex-if-ne
                                                    (dex-invoke-virtual c "Landroid/view/View;" "getId" "()I")
                                                    (java-field "ignoreGravity" "I"))
                                                  (dex-if-gez my-h))
                                                (dex-if-eq
                                                  (dex-and-int (java-field "gravity" "I")
                                                    (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK"
                                                      "I")) (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I")))
                                            (setq t% (dex-sub-int
                                                       (dex-sub-int (dex-sub-int my-h pb)
                                                         (dex-iget lp
                                                           "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                           "bottomMargin" "I")) h))
                                            (setq t% (dex-add-int pt (dex-iget lp
                                                                       "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                       "topMargin" "I"))))))
                                      (if (dex-if-eq t% (dex-sget :self "UNSET" "I"))
                                        (setq t% (dex-sub-int b h))
                                        (setq b (dex-add-int t% h)))
                                      (dex-iput lp "Landroid/widget/RelativeLayout$LayoutParams;" "left" "I" l)
                                      (dex-iput lp "Landroid/widget/RelativeLayout$LayoutParams;" "right" "I"
                                        r)
                                      (dex-iput lp "Landroid/widget/RelativeLayout$LayoutParams;" "top" "I" t%)
                                      (dex-iput lp "Landroid/widget/RelativeLayout$LayoutParams;" "bottom" "I"
                                        b)))))))))))))))))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((wmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" width-measure-spec)))
      (let ((hmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" height-measure-spec)))
        (let ((wsize (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I" width-measure-spec)))
          (let ((hsize (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I"
                         height-measure-spec)))
            (let ((my-w (if (dex-if-eq wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))
                          -1
                          wsize)))
              (let ((my-h (if (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))
                            -1
                            hsize)))
                (dex-invoke-direct this :self "place" "(II)V" my-w my-h)
                (let ((width my-w))
                  (let ((height my-h))
                    (when (or
                            (dex-if-ne wmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                            (dex-if-ne hmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I")))
                      (let ((max-r (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
                        (let ((max-b (dex-invoke-virtual this :self "getPaddingTop" "()I")))
                          (let* ((i 0))
                            (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                                        (setq i (dex-add-int i 1)))
                              (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
                                (when (dex-if-eq
                                        (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                                        (dex-sget "Landroid/view/View;" "GONE" "I"))
                                  (return-from continue))
                                (let ((lp (dex-check-cast "Landroid/widget/RelativeLayout$LayoutParams;"
                                            (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                                              "()Landroid/view/ViewGroup$LayoutParams;"))))
                                  (setq max-r (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-r
                                                (dex-add-int
                                                  (dex-iget lp "Landroid/widget/RelativeLayout$LayoutParams;"
                                                    "right" "I") (dex-iget lp
                                                                   "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                   "rightMargin" "I"))))
                                  (setq max-b (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" max-b
                                                (dex-add-int
                                                  (dex-iget lp "Landroid/widget/RelativeLayout$LayoutParams;"
                                                    "bottom" "I") (dex-iget lp
                                                                    "Landroid/view/ViewGroup$MarginLayoutParams;"
                                                                    "bottomMargin" "I"))))))))
                          (when (dex-if-ne wmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                            (progn
                              (setq width (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                            (dex-add-int max-r (dex-invoke-virtual this
                                                                 :self "getPaddingRight" "()I"))
                                            (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")))
                              (when (dex-if-eq wmode (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))
                                (setq width (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" width wsize)))))
                          (when (dex-if-ne hmode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                            (progn
                              (setq height (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                             (dex-add-int max-b (dex-invoke-virtual this
                                                                  :self "getPaddingBottom" "()I"))
                                             (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
                              (when (dex-if-eq hmode (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))
                                (setq height (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" height hsize)))))
                          (when (or (dex-if-ne width my-w) (dex-if-ne height my-h))
                            (dex-invoke-direct this :self "place" "(II)V" width height)))))
                    (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V" width height))))))))))
  (:method "onLayout" "(ZIIII)V" (changed l t% r b) (:protected)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getChildCount" "()I"))
                  (setq i (dex-add-int i 1)))
        (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" i)))
          (when (dex-if-eq (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                  (dex-sget "Landroid/view/View;" "GONE" "I"))
            (return-from continue))
          (let ((lp (dex-check-cast "Landroid/widget/RelativeLayout$LayoutParams;"
                      (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                        "()Landroid/view/ViewGroup$LayoutParams;"))))
            (dex-invoke-virtual c "Landroid/view/View;" "layout" "(IIII)V"
              (dex-iget lp "Landroid/widget/RelativeLayout$LayoutParams;" "left" "I")
              (dex-iget lp "Landroid/widget/RelativeLayout$LayoutParams;" "top" "I")
              (dex-iget lp "Landroid/widget/RelativeLayout$LayoutParams;" "right" "I")
              (dex-iget lp "Landroid/widget/RelativeLayout$LayoutParams;" "bottom" "I")))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "RULE_ATTRS" "[Ljava/lang/String;"
      (java-array "[Ljava/lang/String;" (dex-const-string "layout_toLeftOf")
        (dex-const-string "layout_toRightOf") (dex-const-string "layout_above")
        (dex-const-string "layout_below") (dex-const-string "layout_alignBaseline")
        (dex-const-string "layout_alignLeft") (dex-const-string "layout_alignTop")
        (dex-const-string "layout_alignRight") (dex-const-string "layout_alignBottom")
        (dex-const-string "layout_alignParentLeft") (dex-const-string "layout_alignParentTop")
        (dex-const-string "layout_alignParentRight") (dex-const-string "layout_alignParentBottom")
        (dex-const-string "layout_centerInParent") (dex-const-string "layout_centerHorizontal")
        (dex-const-string "layout_centerVertical") (dex-const-string "layout_toStartOf")
        (dex-const-string "layout_toEndOf") (dex-const-string "layout_alignStart")
        (dex-const-string "layout_alignEnd") (dex-const-string "layout_alignParentStart")
        (dex-const-string "layout_alignParentEnd")))))
(java-class "Landroid/widget/RelativeLayout$LayoutParams;"
  (:super "Landroid/view/ViewGroup$MarginLayoutParams;" :access (:public :static)
    :source "android/widget/RelativeLayout.java" :outer "Landroid/widget/RelativeLayout;")
  (:field "rules" "[I" (:private :final))
  (:field "alignWithParent" "Z" (:public))
  (:field "left" "I")
  (:field "top" "I")
  (:field "right" "I")
  (:field "bottom" "I")
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (c attrs) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" c attrs)
    (java-set-field "rules" "[I"
      (dex-new-array "[I" (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I")))
    (when (dex-if-eqz attrs) (java-return))
    (let* ((verb 0))
      (java-loop ((dex-if-lt verb (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I"))
                  (setq verb (dex-add-int verb 1)))
        (let ((flag (b2i (or
                           (and
                             (dex-if-ge verb (dex-sget "Landroid/widget/RelativeLayout;" "ALIGN_PARENT_LEFT"
                                               "I"))
                             (dex-if-le verb (dex-sget "Landroid/widget/RelativeLayout;" "CENTER_VERTICAL" "I")))
                           (dex-if-ge verb (dex-sget "Landroid/widget/RelativeLayout;" "ALIGN_PARENT_START"
                                             "I"))))))
          (if (dex-if-nez flag)
            (let* ((%array-3 (java-field "rules" "[I")) (%index-4 verb))
              (dex-aput %array-3 %index-4
                (if (dex-if-nez (dex-invoke-interface attrs "Landroid/util/AttributeSet;"
                                  "getAttributeBooleanValue" "(Ljava/lang/String;Ljava/lang/String;Z)Z"
                                  (dex-sget-object "Landroid/widget/RelativeLayout;" "NS" "Ljava/lang/String;")
                                  (dex-aget-object
                                    (dex-sget-object "Landroid/widget/RelativeLayout;" "RULE_ATTRS"
                                      "[Ljava/lang/String;") verb) 0))
                  (dex-sget "Landroid/widget/RelativeLayout;" "TRUE" "I")
                  0)))
            (let* ((%array-5 (java-field "rules" "[I")) (%index-6 verb))
              (dex-aput %array-5 %index-6
                (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeResourceValue"
                  "(Ljava/lang/String;Ljava/lang/String;I)I"
                  (dex-sget-object "Landroid/widget/RelativeLayout;" "NS" "Ljava/lang/String;")
                  (dex-aget-object
                    (dex-sget-object "Landroid/widget/RelativeLayout;" "RULE_ATTRS" "[Ljava/lang/String;")
                    verb) 0)))))))
    (java-set-field "alignWithParent" "Z"
      (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
        "(Ljava/lang/String;Ljava/lang/String;Z)Z"
        (dex-sget-object "Landroid/widget/RelativeLayout;" "NS" "Ljava/lang/String;")
        (dex-const-string "layout_alignWithParentIfMissing") 0)))
  (:method "<init>" "(II)V" (w h) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>" "(II)V" w h)
    (java-set-field "rules" "[I"
      (dex-new-array "[I" (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I"))))
  (:method "<init>" "(Landroid/view/ViewGroup$LayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$LayoutParams;)V" source)
    (java-set-field "rules" "[I"
      (dex-new-array "[I" (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I"))))
  (:method "<init>" "(Landroid/view/ViewGroup$MarginLayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$MarginLayoutParams;)V" source)
    (java-set-field "rules" "[I"
      (dex-new-array "[I" (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I"))))
  (:method "<init>" "(Landroid/widget/RelativeLayout$LayoutParams;)V" (source) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ViewGroup$MarginLayoutParams;" "<init>"
      "(Landroid/view/ViewGroup$MarginLayoutParams;)V" source)
    (java-set-field "rules" "[I"
      (dex-new-array "[I" (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I")))
    (java-set-field "alignWithParent" "Z" (dex-iget-boolean source :self "alignWithParent" "Z"))
    (dex-invoke-static "Ljava/lang/System;" "arraycopy" "(Ljava/lang/Object;ILjava/lang/Object;II)V"
      (dex-iget-object source :self "rules" "[I") 0 (java-field "rules" "[I") 0
      (dex-sget "Landroid/widget/RelativeLayout;" "VERB_COUNT" "I")))
  (:method "addRule" "(I)V" (verb) (:public)
    (dex-invoke-virtual this :self "addRule" "(II)V" verb
      (dex-sget "Landroid/widget/RelativeLayout;" "TRUE" "I")))
  (:method "addRule" "(II)V" (verb subject) (:public)
    (let* ((%array-1 (java-field "rules" "[I")) (%index-2 verb)) (dex-aput %array-1 %index-2 subject)))
  (:method "removeRule" "(I)V" (verb) (:public)
    (let* ((%array-1 (java-field "rules" "[I")) (%index-2 verb)) (dex-aput %array-1 %index-2 0)))
  (:method "getRule" "(I)I" (verb) (:public) (java-return (dex-aget (java-field "rules" "[I") verb)))
  (:method "getRules" "()[I" () (:public) (java-return (java-field "rules" "[I")))
  (:method "getRules" "(I)[I" (layout-direction) (:public) (java-return (java-field "rules" "[I")))
  (:method "rule" "(I)I" (verb) ()
    (let ((relative (block switch-1
                      (let ((%switch-2 verb))
                        (tagbody
                          (dex-sparse-switch %switch-2 ((0) case-3) ((1) case-4) ((5) case-5) ((7) case-6)
                            ((9) case-7) ((11) case-8) (:default case-9))
                          case-3
                          (return-from switch-1 (dex-sget "Landroid/widget/RelativeLayout;" "START_OF" "I"))
                          case-4
                          (return-from switch-1 (dex-sget "Landroid/widget/RelativeLayout;" "END_OF" "I"))
                          case-5
                          (return-from switch-1 (dex-sget "Landroid/widget/RelativeLayout;" "ALIGN_START" "I"))
                          case-6
                          (return-from switch-1 (dex-sget "Landroid/widget/RelativeLayout;" "ALIGN_END" "I"))
                          case-7
                          (return-from switch-1 (dex-sget "Landroid/widget/RelativeLayout;"
                                                  "ALIGN_PARENT_START" "I"))
                          case-8
                          (return-from switch-1 (dex-sget "Landroid/widget/RelativeLayout;" "ALIGN_PARENT_END"
                                                  "I"))
                          case-9
                          (return-from switch-1 -1))))))
      (java-return (if (and (dex-if-gez relative) (dex-if-nez (dex-aget (java-field "rules" "[I") relative)))
                     (dex-aget (java-field "rules" "[I") relative)
                     (dex-aget (java-field "rules" "[I") verb))))))
(java-class "Landroid/widget/RemoteViews;"
  (:super "Ljava/lang/Object;"
    :interfaces ("Landroid/os/Parcelable;" "Landroid/view/LayoutInflater$Filter;" "Ljava/lang/Cloneable;")
    :access (:public) :source "android/widget/RemoteViews.java")
  (:field "packageName" "Ljava/lang/String;" (:private :final))
  (:field "layoutId" "I" (:private :final))
  (:field "actions" "Ljava/util/ArrayList;" (:private))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Ljava/lang/String;I)V" (package-name layout-id) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "packageName" "Ljava/lang/String;" package-name)
    (java-set-field "layoutId" "I" layout-id))
  (:method "<init>" "(Landroid/widget/RemoteViews;)V" (src) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "packageName" "Ljava/lang/String;"
      (dex-iget-object src :self "packageName" "Ljava/lang/String;"))
    (java-set-field "layoutId" "I" (dex-iget src :self "layoutId" "I"))
    (java-set-field "actions" "Ljava/util/ArrayList;"
      (java-new "Ljava/util/ArrayList;" "(Ljava/util/Collection;)V"
        (dex-iget-object src :self "actions" "Ljava/util/ArrayList;"))))
  (:method "<init>" "(Landroid/os/Parcel;)V" (parcel) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "actions" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "packageName" "Ljava/lang/String;"
      (dex-invoke-virtual parcel "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;"))
    (java-set-field "layoutId" "I" (dex-invoke-virtual parcel "Landroid/os/Parcel;" "readInt" "()I")))
  (:method "setRemoteAdapter" "(ILandroid/content/Intent;)V" (view-id intent) (:public))
  (:method "setRemoteAdapter" "(IILandroid/content/Intent;)V" (app-widget-id view-id intent) (:public))
  (:method "setRemoteAdapter" "(ILandroid/widget/RemoteViews$RemoteCollectionItems;)V" (view-id items)
      (:public))
  (:method "setEmptyView" "(II)V" (view-id empty-view-id) (:public))
  (:method "setPendingIntentTemplate" "(ILandroid/app/PendingIntent;)V" (view-id pending-intent-template)
      (:public))
  (:method "setOnClickFillInIntent" "(ILandroid/content/Intent;)V" (view-id fill-in-intent) (:public))
  (:method "getPackage" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "packageName" "Ljava/lang/String;")))
  (:method "getLayoutId" "()I" () (:public) (java-return (java-field "layoutId" "I")))
  (:method "clone" "()Landroid/widget/RemoteViews;" () (:public)
    (java-return (java-new :self "(Landroid/widget/RemoteViews;)V" this)))
  (:method "add" "(ILjava/util/function/Consumer;)V" (view-id action) (:private)
    (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-custom "Landroid/widget/RemoteViews$Action;" "apply"
        "(Landroid/view/View;Landroid/content/Context;)V"
        (:invoke-static :self "lambda$add$0"
          "(ILjava/util/function/Consumer;Landroid/view/View;Landroid/content/Context;)V") view-id action)))
  (:method "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      (view-id method-name type value) (:private)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$reflect$1"
          "(Ljava/lang/String;Ljava/lang/Class;Ljava/lang/Object;Landroid/view/View;)V") method-name type
        value)))
  (:method "addView" "(ILandroid/widget/RemoteViews;)V" (view-id nested-view) (:public)
    (dex-invoke-virtual (java-field "actions" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z"
      (dex-invoke-custom "Landroid/widget/RemoteViews$Action;" "apply"
        "(Landroid/view/View;Landroid/content/Context;)V"
        (:invoke-static :self "lambda$addView$2"
          "(ILandroid/widget/RemoteViews;Landroid/view/View;Landroid/content/Context;)V") view-id nested-view)))
  (:method "removeAllViews" "(I)V" (view-id) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$removeAllViews$3" "(Landroid/view/View;)V"))))
  (:method "setViewVisibility" "(II)V" (view-id visibility) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setViewVisibility$4" "(ILandroid/view/View;)V") visibility)))
  (:method "setViewPadding" "(IIIII)V" (view-id left top right bottom) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setViewPadding$5" "(IIIILandroid/view/View;)V") left top right bottom)))
  (:method "setContentDescription" "(ILjava/lang/CharSequence;)V" (view-id content-description) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setContentDescription$6"
          "(Ljava/lang/CharSequence;Landroid/view/View;)V") content-description)))
  (:method "setTextViewText" "(ILjava/lang/CharSequence;)V" (view-id text) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setTextViewText$7" "(Ljava/lang/CharSequence;Landroid/view/View;)V")
        text)))
  (:method "setTextViewTextSize" "(IIF)V" (view-id units size) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setTextViewTextSize$8" "(IFLandroid/view/View;)V") units size)))
  (:method "setTextColor" "(II)V" (view-id color) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setTextColor$9" "(ILandroid/view/View;)V") color)))
  (:method "setImageViewResource" "(II)V" (view-id src-id) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setImageViewResource$10" "(ILandroid/view/View;)V") src-id)))
  (:method "setImageViewBitmap" "(ILandroid/graphics/Bitmap;)V" (view-id bitmap) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setImageViewBitmap$11" "(Landroid/graphics/Bitmap;Landroid/view/View;)V")
        bitmap)))
  (:method "setImageViewUri" "(ILandroid/net/Uri;)V" (view-id uri) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setImageViewUri$12" "(Landroid/net/Uri;Landroid/view/View;)V") uri)))
  (:method "setOnClickPendingIntent" "(ILandroid/app/PendingIntent;)V" (view-id pending-intent) (:public)
    (dex-invoke-direct this :self "add" "(ILjava/util/function/Consumer;)V" view-id
      (dex-invoke-custom "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V"
        (:invoke-static :self "lambda$setOnClickPendingIntent$13"
          "(Landroid/app/PendingIntent;Landroid/view/View;)V") pending-intent)))
  (:method "setChronometerCountDown" "(IZ)V" (view-id is-count-down) (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id (dex-const-string "setCountDown") (dex-const-class "Z")
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" is-count-down)))
  (:method "setBoolean" "(ILjava/lang/String;Z)V" (view-id method-name value) (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id method-name (dex-const-class "Z")
      (dex-invoke-static "Ljava/lang/Boolean;" "valueOf" "(Z)Ljava/lang/Boolean;" value)))
  (:method "setInt" "(ILjava/lang/String;I)V" (view-id method-name value) (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id method-name (dex-const-class "I")
      (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;" value)))
  (:method "setLong" "(ILjava/lang/String;J)V" (view-id method-name value) (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id method-name (dex-const-class "J")
      (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" value)))
  (:method "setFloat" "(ILjava/lang/String;F)V" (view-id method-name value) (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id method-name (dex-const-class "F")
      (dex-invoke-static "Ljava/lang/Float;" "valueOf" "(F)Ljava/lang/Float;" value)))
  (:method "setString" "(ILjava/lang/String;Ljava/lang/String;)V" (view-id method-name value) (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id method-name (dex-const-class "Ljava/lang/String;") value))
  (:method "setCharSequence" "(ILjava/lang/String;Ljava/lang/CharSequence;)V" (view-id method-name value)
      (:public)
    (dex-invoke-direct this :self "reflect" "(ILjava/lang/String;Ljava/lang/Class;Ljava/lang/Object;)V"
      view-id method-name (dex-const-class "Ljava/lang/CharSequence;") value))
  (:method "apply" "(Landroid/content/Context;Landroid/view/ViewGroup;)Landroid/view/View;" (context parent)
      (:public)
    (let ((v (dex-invoke-virtual
               (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
                 "(Landroid/content/Context;)Landroid/view/LayoutInflater;" context)
               "Landroid/view/LayoutInflater;" "inflate" "(ILandroid/view/ViewGroup;Z)Landroid/view/View;"
               (java-field "layoutId" "I") parent 0)))
      (dex-invoke-virtual this :self "reapply" "(Landroid/content/Context;Landroid/view/View;)V" context v)
      (java-return v)))
  (:method "reapply" "(Landroid/content/Context;Landroid/view/View;)V" (context v) (:public)
    (java-for-each (a "Ljava/util/ArrayList;" (java-field "actions" "Ljava/util/ArrayList;")
                     :as "Landroid/widget/RemoteViews$Action;" :by dex-invoke-virtual)
      (dex-invoke-interface a "Landroid/widget/RemoteViews$Action;" "apply"
        "(Landroid/view/View;Landroid/content/Context;)V" v context)))
  (:method "onLoadClass" "(Ljava/lang/Class;)Z" (clazz) (:public) (java-return 1))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "packageName" "Ljava/lang/String;"))
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeInt" "(I)V" (java-field "layoutId" "I")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/widget/RemoteViews$1;" "()V")))
  (:method "lambda$add$0" "(ILjava/util/function/Consumer;Landroid/view/View;Landroid/content/Context;)V"
      (view-id action root context) (:private :static :synthetic)
    (let ((v (dex-invoke-virtual root "Landroid/view/View;" "findViewById" "(I)Landroid/view/View;" view-id)))
      (when (dex-if-nez v)
        (dex-invoke-interface action "Ljava/util/function/Consumer;" "accept" "(Ljava/lang/Object;)V" v))))
  (:method "lambda$reflect$1" "(Ljava/lang/String;Ljava/lang/Class;Ljava/lang/Object;Landroid/view/View;)V"
      (method-name type value v) (:private :static :synthetic)
    (dex-try
      (let ((m (dex-invoke-virtual
                 (dex-invoke-virtual v "Landroid/view/View;" "getClass" "()Ljava/lang/Class;")
                 "Ljava/lang/Class;" "getMethod"
                 "(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;" method-name
                 (java-array "[Ljava/lang/Class;" type))))
        (dex-invoke-virtual m "Ljava/lang/reflect/Method;" "invoke"
          "(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;" v
          (java-array "[Ljava/lang/Object;" value)))
      (:catch ("Ljava/lang/ReflectiveOperationException;") e
        (dex-throw (java-new "Landroid/widget/RemoteViews$ActionException;" "(Ljava/lang/Exception;)V" e)))))
  (:method "lambda$addView$2" "(ILandroid/widget/RemoteViews;Landroid/view/View;Landroid/content/Context;)V"
      (view-id nested-view root context) (:private :static :synthetic)
    :form
    (let ((g 0))
      (block method
        (let ((v (dex-invoke-virtual root "Landroid/view/View;" "findViewById" "(I)Landroid/view/View;"
                   view-id)))
          (when (java-instance g "Landroid/view/ViewGroup;" v)
            (dex-invoke-virtual g "Landroid/view/ViewGroup;" "addView" "(Landroid/view/View;)V"
              (dex-invoke-virtual nested-view :self "apply"
                "(Landroid/content/Context;Landroid/view/ViewGroup;)Landroid/view/View;" context g)))))))
  (:method "lambda$removeAllViews$3" "(Landroid/view/View;)V" (v) (:private :static :synthetic)
    :form
    (let ((g 0))
      (block method
        (when (java-instance g "Landroid/view/ViewGroup;" v)
          (dex-invoke-virtual g "Landroid/view/ViewGroup;" "removeAllViews" "()V")))))
  (:method "lambda$setViewVisibility$4" "(ILandroid/view/View;)V" (visibility v) (:private :static :synthetic)
    (dex-invoke-virtual v "Landroid/view/View;" "setVisibility" "(I)V" visibility))
  (:method "lambda$setViewPadding$5" "(IIIILandroid/view/View;)V" (left top right bottom v)
      (:private :static :synthetic)
    (dex-invoke-virtual v "Landroid/view/View;" "setPadding" "(IIII)V" left top right bottom))
  (:method "lambda$setContentDescription$6" "(Ljava/lang/CharSequence;Landroid/view/View;)V"
      (content-description v) (:private :static :synthetic)
    (dex-invoke-virtual v "Landroid/view/View;" "setContentDescription" "(Ljava/lang/CharSequence;)V"
      content-description))
  (:method "lambda$setTextViewText$7" "(Ljava/lang/CharSequence;Landroid/view/View;)V" (text v)
      (:private :static :synthetic)
    :form
    (let ((t% 0))
      (block method
        (when (java-instance t% "Landroid/widget/TextView;" v)
          (dex-invoke-virtual t% "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V" text)))))
  (:method "lambda$setTextViewTextSize$8" "(IFLandroid/view/View;)V" (units size v)
      (:private :static :synthetic)
    :form
    (let ((t% 0))
      (block method
        (when (java-instance t% "Landroid/widget/TextView;" v)
          (dex-invoke-virtual t% "Landroid/widget/TextView;" "setTextSize" "(IF)V" units size)))))
  (:method "lambda$setTextColor$9" "(ILandroid/view/View;)V" (color v) (:private :static :synthetic)
    :form
    (let ((t% 0))
      (block method
        (when (java-instance t% "Landroid/widget/TextView;" v)
          (dex-invoke-virtual t% "Landroid/widget/TextView;" "setTextColor" "(I)V" color)))))
  (:method "lambda$setImageViewResource$10" "(ILandroid/view/View;)V" (src-id v) (:private :static :synthetic)
    :form
    (let ((i 0))
      (block method
        (when (java-instance i "Landroid/widget/ImageView;" v)
          (dex-invoke-virtual i "Landroid/widget/ImageView;" "setImageResource" "(I)V" src-id)))))
  (:method "lambda$setImageViewBitmap$11" "(Landroid/graphics/Bitmap;Landroid/view/View;)V" (bitmap v)
      (:private :static :synthetic)
    :form
    (let ((i 0))
      (block method
        (when (java-instance i "Landroid/widget/ImageView;" v)
          (dex-invoke-virtual i "Landroid/widget/ImageView;" "setImageBitmap" "(Landroid/graphics/Bitmap;)V"
            bitmap)))))
  (:method "lambda$setImageViewUri$12" "(Landroid/net/Uri;Landroid/view/View;)V" (uri v)
      (:private :static :synthetic)
    :form
    (let ((i 0))
      (block method
        (when (java-instance i "Landroid/widget/ImageView;" v)
          (dex-invoke-virtual i "Landroid/widget/ImageView;" "setImageURI" "(Landroid/net/Uri;)V" uri)))))
  (:method "lambda$static$14" "(Landroid/app/PendingIntent;Landroid/view/View;)V" (pending-intent clicked)
      (:private :static :synthetic)
    (dex-try
      (dex-invoke-virtual pending-intent "Landroid/app/PendingIntent;" "send" "()V")
      (:catch ("Landroid/app/PendingIntent$CanceledException;") e
        (dex-invoke-static "Landroid/util/Log;" "w"
          "(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I" (dex-const-string "RemoteViews")
          (dex-const-string "Cannot send pending intent: ") e))))
  (:method "lambda$setOnClickPendingIntent$13" "(Landroid/app/PendingIntent;Landroid/view/View;)V"
      (pending-intent v) (:private :static :synthetic)
    (dex-invoke-virtual v "Landroid/view/View;" "setOnClickListener" "(Landroid/view/View$OnClickListener;)V"
      (if (dex-if-eqz pending-intent)
        0
        (dex-invoke-custom "Landroid/view/View$OnClickListener;" "onClick" "(Landroid/view/View;)V"
          (:invoke-static :self "lambda$static$14" "(Landroid/app/PendingIntent;Landroid/view/View;)V")
          pending-intent)))))
(java-class "Landroid/widget/RemoteViews$Action;"
  (:super "Ljava/lang/Object;" :access (:private :static :abstract :interface)
    :source "android/widget/RemoteViews.java" :outer "Landroid/widget/RemoteViews;")
  (:method "apply" "(Landroid/view/View;Landroid/content/Context;)V" (root context) (:public :abstract)))
(java-class "Landroid/widget/RemoteViews$ActionException;"
  (:super "Ljava/lang/RuntimeException;" :access (:public :static) :source "android/widget/RemoteViews.java"
    :outer "Landroid/widget/RemoteViews;")
  (:method "<init>" "(Ljava/lang/Exception;)V" (ex) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/Throwable;)V" ex))
  (:method "<init>" "(Ljava/lang/String;)V" (message) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/RuntimeException;" "<init>" "(Ljava/lang/String;)V" message)))
(java-class "Landroid/widget/RemoteViews$RemoteCollectionItems;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :static :final)
    :source "android/widget/RemoteViews.java" :outer "Landroid/widget/RemoteViews;")
  (:field "ids" "[J" (:private :final))
  (:field "views" "[Landroid/widget/RemoteViews;" (:private :final))
  (:field "stableIds" "Z" (:private :final))
  (:field "viewTypeCount" "I" (:private :final))
  (:method "<init>" "([J[Landroid/widget/RemoteViews;ZI)V" (ids views stable-ids view-type-count)
      (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ids" "[J" ids)
    (java-set-field "views" "[Landroid/widget/RemoteViews;" views)
    (java-set-field "stableIds" "Z" stable-ids)
    (java-set-field "viewTypeCount" "I" view-type-count))
  (:method "getItemCount" "()I" () (:public) (java-return (dex-array-length (java-field "ids" "[J"))))
  (:method "getItemId" "(I)J" (position) (:public)
    (java-return (dex-aget-wide (java-field "ids" "[J") position)))
  (:method "getItemView" "(I)Landroid/widget/RemoteViews;" (position) (:public)
    (java-return (dex-aget-object (java-field "views" "[Landroid/widget/RemoteViews;") position)))
  (:method "hasStableIds" "()Z" () (:public) (java-return (java-field "stableIds" "Z")))
  (:method "getViewTypeCount" "()I" () (:public) (java-return (java-field "viewTypeCount" "I")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/widget/RemoteViews$RemoteCollectionItems$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final) :source "android/widget/RemoteViews.java"
    :outer "Landroid/widget/RemoteViews$RemoteCollectionItems;")
  (:field "ids" "Ljava/util/ArrayList;" (:private :final))
  (:field "views" "Ljava/util/ArrayList;" (:private :final))
  (:field "stableIds" "Z" (:private))
  (:field "viewTypeCount" "I" (:private))
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "ids" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V"))
    (java-set-field "views" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
  (:method "addItem"
      "(JLandroid/widget/RemoteViews;)Landroid/widget/RemoteViews$RemoteCollectionItems$Builder;" (id view)
      (:public)
    (when (dex-if-eqz view)
      (dex-throw (java-new "Ljava/lang/NullPointerException;" "(Ljava/lang/String;)V"
                   (dex-const-string "view must not be null"))))
    (dex-invoke-virtual (java-field "ids" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" (dex-invoke-static "Ljava/lang/Long;" "valueOf" "(J)Ljava/lang/Long;" id))
    (dex-invoke-virtual (java-field "views" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" view)
    (java-return this))
  (:method "setHasStableIds" "(Z)Landroid/widget/RemoteViews$RemoteCollectionItems$Builder;" (has-stable-ids)
      (:public)
    (java-set-field "stableIds" "Z" has-stable-ids)
    (java-return this))
  (:method "setViewTypeCount" "(I)Landroid/widget/RemoteViews$RemoteCollectionItems$Builder;"
      (view-type-count) (:public)
    (java-set-field "viewTypeCount" "I" view-type-count)
    (java-return this))
  (:method "build" "()Landroid/widget/RemoteViews$RemoteCollectionItems;" () (:public)
    (let ((a (dex-new-array "[J" (dex-invoke-virtual (java-field "ids" "Ljava/util/ArrayList;")
                                   "Ljava/util/ArrayList;" "size" "()I"))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length a)) (setq i (dex-add-int i 1)))
          (let* ((%array-3 a) (%index-4 i))
            (dex-aput-wide %array-3 %index-4
              (dex-invoke-virtual
                (dex-check-cast "Ljava/lang/Long;"
                  (dex-invoke-virtual (java-field "ids" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "get"
                    "(I)Ljava/lang/Object;" i)) "Ljava/lang/Long;" "longValue" "()J")))))
      (java-return (java-new "Landroid/widget/RemoteViews$RemoteCollectionItems;"
                     "([J[Landroid/widget/RemoteViews;ZI)V" a
                     (dex-check-cast "[Landroid/widget/RemoteViews;"
                       (dex-invoke-virtual (java-field "views" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                         (dex-new-array "[Landroid/widget/RemoteViews;" 0))) (java-field "stableIds" "Z")
                     (java-field "viewTypeCount" "I"))))))
(java-class "Landroid/widget/RemoteViews$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/widget/RemoteViews.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/widget/RemoteViews;" (parcel) (:public)
    (java-return (java-new "Landroid/widget/RemoteViews;" "(Landroid/os/Parcel;)V" parcel)))
  (:method "newArray" "(I)[Landroid/widget/RemoteViews;" (size) (:public)
    (java-return (dex-new-array "[Landroid/widget/RemoteViews;" size))))
(java-class "Landroid/widget/RemoteViewsService;"
  (:super "Landroid/app/Service;" :access (:public :abstract) :source "android/widget/RemoteViewsService.java")
  (:method "<init>" "()V" () (:public :constructor)
    (dex-invoke-direct this "Landroid/app/Service;" "<init>" "()V"))
  (:method "onGetViewFactory"
      "(Landroid/content/Intent;)Landroid/widget/RemoteViewsService$RemoteViewsFactory;" (intent)
      (:public :abstract))
  (:method "onBind" "(Landroid/content/Intent;)Landroid/os/IBinder;" (intent) (:public) (java-return 0)))
(java-class "Landroid/widget/RemoteViewsService$RemoteViewsFactory;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/RemoteViewsService.java" :outer "Landroid/widget/RemoteViewsService;")
  (:method "onCreate" "()V" () (:public :abstract))
  (:method "onDataSetChanged" "()V" () (:public :abstract))
  (:method "onDestroy" "()V" () (:public :abstract))
  (:method "getCount" "()I" () (:public :abstract))
  (:method "getViewAt" "(I)Landroid/widget/RemoteViews;" (position) (:public :abstract))
  (:method "getLoadingView" "()Landroid/widget/RemoteViews;" () (:public :abstract))
  (:method "getViewTypeCount" "()I" () (:public :abstract))
  (:method "getItemId" "(I)J" (position) (:public :abstract))
  (:method "hasStableIds" "()Z" () (:public :abstract)))
(java-class "Landroid/widget/ResourceCursorAdapter;"
  (:super "Landroid/widget/CursorAdapter;" :access (:public :abstract)
    :source "android/widget/ResourceCursorAdapter.java")
  (:field "layout" "I" (:private))
  (:field "dropDownLayout" "I" (:private))
  (:field "inflater" "Landroid/view/LayoutInflater;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;ILandroid/database/Cursor;)V" (context layout c)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CursorAdapter;" "<init>"
      "(Landroid/content/Context;Landroid/database/Cursor;)V" context c)
    (java-set-field "inflater" "Landroid/view/LayoutInflater;"
      (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
        "(Landroid/content/Context;)Landroid/view/LayoutInflater;" context))
    (java-set-field "layout" "I"
      (let ((%value-1 layout)) (java-set-field "dropDownLayout" "I" %value-1) %value-1)))
  (:method "<init>" "(Landroid/content/Context;ILandroid/database/Cursor;Z)V" (context layout c auto-requery)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CursorAdapter;" "<init>"
      "(Landroid/content/Context;Landroid/database/Cursor;Z)V" context c auto-requery)
    (java-set-field "inflater" "Landroid/view/LayoutInflater;"
      (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
        "(Landroid/content/Context;)Landroid/view/LayoutInflater;" context))
    (java-set-field "layout" "I"
      (let ((%value-1 layout)) (java-set-field "dropDownLayout" "I" %value-1) %value-1)))
  (:method "<init>" "(Landroid/content/Context;ILandroid/database/Cursor;I)V" (context layout c flags)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CursorAdapter;" "<init>"
      "(Landroid/content/Context;Landroid/database/Cursor;I)V" context c flags)
    (java-set-field "inflater" "Landroid/view/LayoutInflater;"
      (dex-invoke-static "Landroid/view/LayoutInflater;" "from"
        "(Landroid/content/Context;)Landroid/view/LayoutInflater;" context))
    (java-set-field "layout" "I"
      (let ((%value-1 layout)) (java-set-field "dropDownLayout" "I" %value-1) %value-1)))
  (:method "newView"
      "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
      (context cursor parent) (:public)
    (java-return (dex-invoke-virtual (java-field "inflater" "Landroid/view/LayoutInflater;")
                   "Landroid/view/LayoutInflater;" "inflate" "(ILandroid/view/ViewGroup;Z)Landroid/view/View;"
                   (java-field "layout" "I") parent 0)))
  (:method "newDropDownView"
      "(Landroid/content/Context;Landroid/database/Cursor;Landroid/view/ViewGroup;)Landroid/view/View;"
      (context cursor parent) (:public)
    (java-return (dex-invoke-virtual (java-field "inflater" "Landroid/view/LayoutInflater;")
                   "Landroid/view/LayoutInflater;" "inflate" "(ILandroid/view/ViewGroup;Z)Landroid/view/View;"
                   (java-field "dropDownLayout" "I") parent 0)))
  (:method "setViewResource" "(I)V" (layout) (:public) (java-set-field "layout" "I" layout))
  (:method "setDropDownViewResource" "(I)V" (drop-down-layout) (:public)
    (java-set-field "dropDownLayout" "I" drop-down-layout)))
(java-class "Landroid/widget/ScrollAxis;"
  (:super "Ljava/lang/Object;" :access (:final) :source "android/widget/ScrollAxis.java")
  (:field "SCROLL" "I" (:private :static :final) 0)
  (:field "FLING" "I" (:private :static :final) 1)
  (:field "start" "I")
  (:field "fin" "I")
  (:field "curr" "I")
  (:field "duration" "I")
  (:field "finished" "Z")
  (:field "kind" "I" (:private))
  (:field "startTime" "J" (:private))
  (:field "speed" "F" (:private))
  (:field "decel" "F" (:private))
  (:field "sign" "I" (:private))
  (:method "<init>" "()V" () (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "finished" "Z" 1))
  (:method "startScroll" "(IIIJ)V" (start distance duration now) ()
    (java-set-field "kind" "I" (dex-sget :self "SCROLL" "I"))
    (java-set-field "start" "I" (let ((%value-1 start)) (java-set-field "curr" "I" %value-1) %value-1))
    (java-set-field "fin" "I" (dex-add-int start distance))
    (java-set-field "duration" "I" (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 duration))
    (java-set-field "startTime" "J" now)
    (java-set-field "finished" "Z" 0))
  (:method "fling" "(IIIIFJ)V" (start velocity min max deceleration now) ()
    (java-set-field "kind" "I" (dex-sget :self "FLING" "I"))
    (java-set-field "start" "I" (let ((%value-1 start)) (java-set-field "curr" "I" %value-1) %value-1))
    (java-set-field "startTime" "J" now)
    (java-set-field "sign" "I" (if (dex-if-ltz velocity) -1 1))
    (java-set-field "speed" "F"
      (dex-int-to-float (dex-invoke-static "Ljava/lang/Math;" "abs" "(I)I" velocity)))
    (java-set-field "decel" "F" deceleration)
    (let ((distance (dex-div-double
                      (dex-float-to-double (dex-mul-float (java-field "speed" "F") (java-field "speed" "F")))
                      (dex-mul-double (dex-const-double #x4000000000000000)
                        (dex-float-to-double (java-field "decel" "F"))))))
      (let ((target (dex-add-long (dex-int-to-long start)
                      (dex-mul-long (dex-int-to-long (java-field "sign" "I"))
                        (dex-invoke-static "Ljava/lang/Math;" "round" "(D)J" distance)))))
        (java-set-field "fin" "I"
          (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "max" "(JJ)J" (dex-int-to-long min)
                             (dex-invoke-static "Ljava/lang/Math;" "min" "(JJ)J" (dex-int-to-long max) target))))
        (let ((d (dex-int-to-double (dex-invoke-static "Ljava/lang/Math;" "abs" "(I)I"
                                      (dex-sub-int (java-field "fin" "I") start)))))
          (let ((t% (if (dex-if-gtz (dex-cmpl-float (java-field "speed" "F") (dex-int-to-float 0)))
                      (dex-div-double
                        (dex-sub-double (dex-float-to-double (java-field "speed" "F"))
                          (dex-invoke-static "Ljava/lang/Math;" "sqrt" "(D)D"
                            (dex-invoke-static "Ljava/lang/Math;" "max" "(DD)D" (dex-int-to-double 0)
                              (dex-sub-double
                                (dex-float-to-double (dex-mul-float (java-field "speed" "F")
                                                       (java-field "speed" "F")))
                                (dex-mul-double
                                  (dex-float-to-double (dex-mul-float (dex-int-to-float 2)
                                                         (java-field "decel" "F"))) d)))))
                        (dex-float-to-double (java-field "decel" "F")))
                      (dex-int-to-double 0))))
            (java-set-field "duration" "I"
              (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "round" "(D)J"
                                 (dex-mul-double t% (dex-int-to-double 1000)))))
            (java-set-field "finished" "Z"
              (b2i (and (dex-if-eqz (java-field "duration" "I")) (dex-if-eq (java-field "fin" "I") start)))))))))
  (:method "update" "(JLandroid/view/animation/Interpolator;)Z" (now interpolator) ()
    (when (dex-if-nez (java-field "finished" "Z")) (java-return 0))
    (let ((t% (dex-sub-long now (java-field "startTime" "J"))))
      (when (dex-if-gez (dex-cmp-long t% (dex-int-to-long (java-field "duration" "I"))))
        (progn
          (java-set-field "curr" "I" (java-field "fin" "I"))
          (java-set-field "finished" "Z" 1)
          (java-return 1)))
      (if (dex-if-eq (java-field "kind" "I") (dex-sget :self "SCROLL" "I"))
        (let ((x (dex-div-float (dex-long-to-float t%) (dex-int-to-float (java-field "duration" "I")))))
          (let ((f (if (dex-if-nez interpolator)
                     (dex-invoke-interface interpolator "Landroid/view/animation/Interpolator;"
                       "getInterpolation" "(F)F" x)
                     (dex-sub-float (dex-int-to-float 1)
                       (dex-mul-float
                         (dex-mul-float (dex-sub-float (dex-int-to-float 1) x)
                           (dex-sub-float (dex-int-to-float 1) x)) (dex-sub-float (dex-int-to-float 1) x))))))
            (java-set-field "curr" "I"
              (dex-add-int (java-field "start" "I")
                (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                  (dex-mul-float f (dex-int-to-float (dex-sub-int (java-field "fin" "I")
                                                       (java-field "start" "I")))))))))
        (let ((s (dex-div-double (dex-long-to-double t%) (dex-const-double #x408F400000000000))))
          (java-set-field "curr" "I"
            (dex-add-int (java-field "start" "I")
              (dex-mul-int (java-field "sign" "I")
                (dex-long-to-int (dex-invoke-static "Ljava/lang/Math;" "round" "(D)J"
                                   (dex-sub-double
                                     (dex-mul-double (dex-float-to-double (java-field "speed" "F")) s)
                                     (dex-div-double
                                       (dex-mul-double
                                         (dex-mul-double (dex-float-to-double (java-field "decel" "F")) s) s)
                                       (dex-int-to-double 2))))))))))
      (java-return 1)))
  (:method "velocity" "(J)F" (now) ()
    (when (dex-if-nez (java-field "finished" "Z")) (java-return (dex-int-to-float 0)))
    (when (dex-if-eq (java-field "kind" "I") (dex-sget :self "FLING" "I"))
      (java-return (dex-mul-float (dex-int-to-float (java-field "sign" "I"))
                     (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" (dex-int-to-float 0)
                       (dex-sub-float (java-field "speed" "F")
                         (dex-div-float
                           (dex-mul-float (java-field "decel" "F")
                             (dex-long-to-float (dex-sub-long now (java-field "startTime" "J"))))
                           (dex-const-float #x447A0000)))))))
    (java-return (if (dex-if-gtz (java-field "duration" "I"))
                   (dex-div-float
                     (dex-mul-float
                       (dex-int-to-float (dex-sub-int (java-field "fin" "I") (java-field "start" "I")))
                       (dex-const-float #x447A0000)) (dex-int-to-float (java-field "duration" "I")))
                   (dex-int-to-float 0))))
  (:method "abort" "()V" () ()
    (java-set-field "curr" "I" (java-field "fin" "I"))
    (java-set-field "finished" "Z" 1))
  (:method "elapsed" "(J)I" (now) ()
    (java-return (dex-long-to-int (dex-sub-long now (java-field "startTime" "J")))))
  (:method "extend" "(IJ)V" (extend now) ()
    (java-set-field "duration" "I" (dex-add-int (dex-invoke-virtual this :self "elapsed" "(J)I" now) extend))
    (java-set-field "finished" "Z" 0))
  (:method "setFinal" "(I)V" (new-final) ()
    (java-set-field "fin" "I" new-final)
    (java-set-field "finished" "Z" 0)))
(java-class "Landroid/widget/ScrollDrag;"
  (:super "Ljava/lang/Object;" :access (:final) :source "android/widget/ScrollDrag.java")
  (:field "view" "Landroid/view/View;" (:private :final))
  (:field "target" "Landroid/widget/ScrollDrag$Target;" (:private :final))
  (:field "vertical" "Z" (:private :final))
  (:field "scroller" "Landroid/widget/OverScroller;" (:final))
  (:field "slop" "I" (:private :final))
  (:field "minFling" "I" (:private :final))
  (:field "maxFling" "I" (:private :final))
  (:field "dragging" "Z" (:private))
  (:field "down" "F" (:private))
  (:field "last" "F" (:private))
  (:field "velocity" "F" (:private))
  (:field "lastTime" "J" (:private))
  (:field "step" "Ljava/lang/Runnable;" (:private :final))
  (:method "<init>" "(Landroid/view/View;Landroid/widget/ScrollDrag$Target;Z)V" (view target vertical)
      (:constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "step" "Ljava/lang/Runnable;"
      (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "step" "()V") this))
    (java-set-field "view" "Landroid/view/View;" view)
    (java-set-field "target" "Landroid/widget/ScrollDrag$Target;" target)
    (java-set-field "vertical" "Z" vertical)
    (java-set-field "scroller" "Landroid/widget/OverScroller;"
      (java-new "Landroid/widget/OverScroller;" "(Landroid/content/Context;)V"
        (dex-invoke-virtual view "Landroid/view/View;" "getContext" "()Landroid/content/Context;")))
    (let ((vc (dex-invoke-static "Landroid/view/ViewConfiguration;" "get"
                "(Landroid/content/Context;)Landroid/view/ViewConfiguration;"
                (dex-invoke-virtual view "Landroid/view/View;" "getContext" "()Landroid/content/Context;"))))
      (java-set-field "slop" "I"
        (dex-invoke-virtual vc "Landroid/view/ViewConfiguration;" "getScaledTouchSlop" "()I"))
      (java-set-field "minFling" "I"
        (dex-invoke-virtual vc "Landroid/view/ViewConfiguration;" "getScaledMinimumFlingVelocity" "()I"))
      (java-set-field "maxFling" "I"
        (dex-invoke-virtual vc "Landroid/view/ViewConfiguration;" "getScaledMaximumFlingVelocity" "()I"))))
  (:method "pos" "(Landroid/view/MotionEvent;)F" (ev) (:private)
    (java-return (if (dex-if-nez (java-field "vertical" "Z"))
                   (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getY" "()F")
                   (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getX" "()F"))))
  (:method "begin" "(Landroid/view/MotionEvent;)V" (ev) (:private)
    (java-set-field "down" "F"
      (let ((%value-1 (dex-invoke-direct this :self "pos" "(Landroid/view/MotionEvent;)F" ev)))
        (java-set-field "last" "F" %value-1)
        %value-1))
    (java-set-field "lastTime" "J" (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getEventTime" "()J"))
    (java-set-field "velocity" "F" (dex-int-to-float 0))
    (java-set-field "dragging" "Z"
      (b2i (not (dex-if-nez (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
                              "Landroid/widget/OverScroller;" "isFinished" "()Z")))))
    (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
      "Landroid/widget/OverScroller;" "abortAnimation" "()V"))
  (:method "startDrag" "(Landroid/view/MotionEvent;)Z" (ev) (:private)
    (when (and
            (and
              (not (dex-if-nez (java-field "dragging" "Z")))
              (dex-if-gtz (dex-cmpl-float
                            (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F"
                              (dex-sub-float
                                (dex-invoke-direct this :self "pos" "(Landroid/view/MotionEvent;)F" ev)
                                (java-field "down" "F"))) (dex-int-to-float (java-field "slop" "I")))))
            (dex-if-gtz (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
                          "Landroid/widget/ScrollDrag$Target;" "range" "()I")))
      (progn
        (java-set-field "dragging" "Z" 1)
        (java-set-field "last" "F" (dex-invoke-direct this :self "pos" "(Landroid/view/MotionEvent;)F" ev))
        (when (dex-if-nez (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;"
                            "getParent" "()Landroid/view/ViewParent;"))
          (dex-invoke-interface
            (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;" "getParent"
              "()Landroid/view/ViewParent;") "Landroid/view/ViewParent;" "requestDisallowInterceptTouchEvent"
            "(Z)V" 1))))
    (java-return (java-field "dragging" "Z")))
  (:method "intercept" "(Landroid/view/MotionEvent;)Z" (ev) ()
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getActionMasked" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((2) case-4) ((1) case-5) ((3) case-6) (:default case-7))
          case-3
          (dex-invoke-direct this :self "begin" "(Landroid/view/MotionEvent;)V" ev)
          (java-return (java-field "dragging" "Z"))
          case-4
          (java-return (dex-invoke-direct this :self "startDrag" "(Landroid/view/MotionEvent;)Z" ev))
          case-5
          case-6
          (java-set-field "dragging" "Z" 0)
          (java-return 0)
          case-7
          (java-return (java-field "dragging" "Z"))))))
  (:method "touch" "(Landroid/view/MotionEvent;)Z" (ev) ()
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getActionMasked" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((0) case-3) ((2) case-4) ((1) case-5) ((3) case-6) (:default case-7))
          case-3
          (dex-invoke-direct this :self "begin" "(Landroid/view/MotionEvent;)V" ev)
          (java-return 1)
          case-4
          (when (not (dex-if-nez (dex-invoke-direct this :self "startDrag" "(Landroid/view/MotionEvent;)Z" ev)))
            (java-return 1))
          (let ((p (dex-invoke-direct this :self "pos" "(Landroid/view/MotionEvent;)F" ev)))
            (let ((delta (dex-sub-float (java-field "last" "F") p)))
              (let ((dt (dex-sub-long
                          (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getEventTime" "()J")
                          (java-field "lastTime" "J"))))
                (when (dex-if-gtz (dex-cmp-long dt (dex-int-to-long 0)))
                  (java-set-field "velocity" "F"
                    (dex-add-float
                      (dex-mul-float (dex-const-float #x3F19999A)
                        (dex-div-float (dex-mul-float delta (dex-const-float #x447A0000))
                          (dex-long-to-float dt)))
                      (dex-mul-float (dex-const-float #x3ECCCCCD) (java-field "velocity" "F")))))
                (java-set-field "lastTime" "J"
                  (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getEventTime" "()J"))
                (let ((whole (dex-float-to-int delta)))
                  (when (dex-if-nez whole)
                    (progn
                      (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
                        "Landroid/widget/ScrollDrag$Target;" "scrollToPosition" "(I)V"
                        (dex-add-int
                          (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
                            "Landroid/widget/ScrollDrag$Target;" "position" "()I") whole))
                      (java-set-field "last" "F"
                        (dex-sub-float (java-field "last" "F") (dex-int-to-float whole)))))
                  (java-return 1)))))
          case-5
          (when (and
                  (dex-if-nez (java-field "dragging" "Z"))
                  (dex-if-gtz (dex-cmpl-float
                                (dex-invoke-static "Ljava/lang/Math;" "abs" "(F)F" (java-field "velocity" "F"))
                                (dex-int-to-float (java-field "minFling" "I")))))
            (dex-invoke-virtual this :self "fling" "(I)V"
              (dex-float-to-int (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F"
                                  (dex-int-to-float (dex-neg-int (java-field "maxFling" "I")))
                                  (dex-invoke-static "Ljava/lang/Math;" "min" "(FF)F"
                                    (dex-int-to-float (java-field "maxFling" "I")) (java-field "velocity" "F"))))))
          (java-set-field "dragging" "Z" 0)
          (java-return 1)
          case-6
          (java-set-field "dragging" "Z" 0)
          (java-return 1)
          case-7
          (java-return 1)))))
  (:method "fling" "(I)V" (velocity) ()
    (let ((range (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
                   "Landroid/widget/ScrollDrag$Target;" "range" "()I")))
      (when (dex-if-lez range) (java-return))
      (if (dex-if-nez (java-field "vertical" "Z"))
        (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
          "Landroid/widget/OverScroller;" "fling" "(IIIIIIII)V" 0
          (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
            "Landroid/widget/ScrollDrag$Target;" "position" "()I") 0 velocity 0 0 0 range)
        (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
          "Landroid/widget/OverScroller;" "fling" "(IIIIIIII)V"
          (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
            "Landroid/widget/ScrollDrag$Target;" "position" "()I") 0 velocity 0 0 range 0 0))
      (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;" "postOnAnimation"
        "(Ljava/lang/Runnable;)V" (java-field "step" "Ljava/lang/Runnable;"))))
  (:method "smoothScrollBy" "(I)V" (delta) ()
    (let ((from (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
                  "Landroid/widget/ScrollDrag$Target;" "position" "()I")))
      (let ((to (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                  (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                    (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
                      "Landroid/widget/ScrollDrag$Target;" "range" "()I") (dex-add-int from delta)))))
        (when (dex-if-eq to from) (java-return))
        (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
          "Landroid/widget/OverScroller;" "abortAnimation" "()V")
        (if (dex-if-nez (java-field "vertical" "Z"))
          (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
            "Landroid/widget/OverScroller;" "startScroll" "(IIII)V" 0 from 0 (dex-sub-int to from))
          (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
            "Landroid/widget/OverScroller;" "startScroll" "(IIII)V" from 0 (dex-sub-int to from) 0))
        (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;" "postOnAnimation"
          "(Ljava/lang/Runnable;)V" (java-field "step" "Ljava/lang/Runnable;")))))
  (:method "step" "()V" () (:private)
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
                             "Landroid/widget/OverScroller;" "computeScrollOffset" "()Z")))
      (java-return))
    (dex-invoke-interface (java-field "target" "Landroid/widget/ScrollDrag$Target;")
      "Landroid/widget/ScrollDrag$Target;" "scrollToPosition" "(I)V"
      (if (dex-if-nez (java-field "vertical" "Z"))
        (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
          "Landroid/widget/OverScroller;" "getCurrY" "()I")
        (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
          "Landroid/widget/OverScroller;" "getCurrX" "()I")))
    (when (not (dex-if-nez (dex-invoke-virtual (java-field "scroller" "Landroid/widget/OverScroller;")
                             "Landroid/widget/OverScroller;" "isFinished" "()Z")))
      (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;" "postOnAnimation"
        "(Ljava/lang/Runnable;)V" (java-field "step" "Ljava/lang/Runnable;")))))
(java-class "Landroid/widget/ScrollDrag$Target;"
  (:super "Ljava/lang/Object;" :access (:static :abstract :interface) :source "android/widget/ScrollDrag.java"
    :outer "Landroid/widget/ScrollDrag;")
  (:method "position" "()I" () (:public :abstract))
  (:method "range" "()I" () (:public :abstract))
  (:method "scrollToPosition" "(I)V" (position) (:public :abstract)))
(java-class "Landroid/widget/ScrollView;"
  (:super "Landroid/widget/FrameLayout;" :access (:public) :source "android/widget/ScrollView.java")
  (:field "fillViewport" "Z" (:private))
  (:field "smoothScrolling" "Z" (:private))
  (:field "drag" "Landroid/widget/ScrollDrag;" (:private :final))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "smoothScrolling" "Z" 1)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setDescendantFocusability" "(I)V"
      (dex-sget "Landroid/view/ViewGroup;" "FOCUS_AFTER_DESCENDANTS" "I"))
    (dex-invoke-virtual this :self "setWillNotDraw" "(Z)V" 0)
    (when (dex-if-nez attrs)
      (java-set-field "fillViewport" "Z"
        (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeBooleanValue"
          "(Ljava/lang/String;Ljava/lang/String;Z)Z"
          (dex-const-string "http://schemas.android.com/apk/res/android") (dex-const-string "fillViewport") 0)))
    (java-set-field "drag" "Landroid/widget/ScrollDrag;"
      (java-new "Landroid/widget/ScrollDrag;" "(Landroid/view/View;Landroid/widget/ScrollDrag$Target;Z)V" this
        (java-new "Landroid/widget/ScrollView$1;" "(Landroid/widget/ScrollView;)V" this) 1)))
  (:method "one" "(Landroid/view/ViewGroup;)V" (g) (:private :static)
    (when (dex-if-gtz (dex-invoke-virtual g "Landroid/view/ViewGroup;" "getChildCount" "()I"))
      (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                   (dex-const-string "ScrollView can host only one direct child")))))
  (:method "addView" "(Landroid/view/View;)V" (child) (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView" "(Landroid/view/View;)V" child))
  (:method "addView" "(Landroid/view/View;I)V" (child index) (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView" "(Landroid/view/View;I)V" child index))
  (:method "addView" "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" (child params) (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView"
      "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V" child params))
  (:method "addView" "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;)V" (child index params)
      (:public)
    (dex-invoke-static :self "one" "(Landroid/view/ViewGroup;)V" this)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "addView"
      "(Landroid/view/View;ILandroid/view/ViewGroup$LayoutParams;)V" child index params))
  (:method "isFillViewport" "()Z" () (:public) (java-return (java-field "fillViewport" "Z")))
  (:method "setFillViewport" "(Z)V" (fill-viewport) (:public)
    (when (dex-if-ne (java-field "fillViewport" "Z") fill-viewport)
      (progn
        (java-set-field "fillViewport" "Z" fill-viewport)
        (dex-invoke-virtual this :self "requestLayout" "()V"))))
  (:method "isSmoothScrollingEnabled" "()Z" () (:public) (java-return (java-field "smoothScrolling" "Z")))
  (:method "setSmoothScrollingEnabled" "(Z)V" (smooth-scrolling-enabled) (:public)
    (java-set-field "smoothScrolling" "Z" smooth-scrolling-enabled))
  (:method "getMaxScrollAmount" "()I" () (:public)
    (java-return (dex-float-to-int (dex-mul-float (dex-const-float #x3F000000)
                                     (dex-int-to-float (dex-invoke-virtual this :self "getHeight" "()I"))))))
  (:method "viewport" "()I" () (:private)
    (java-return (dex-sub-int
                   (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
                     (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                   (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))
  (:method "getScrollRange" "()I" () (:private)
    (when (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I")) (java-return 0))
    (let ((c (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)))
      (let ((lp (dex-check-cast "Landroid/view/ViewGroup$MarginLayoutParams;"
                  (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                    "()Landroid/view/ViewGroup$LayoutParams;"))))
        (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                       (dex-sub-int
                         (dex-add-int
                           (dex-add-int (dex-invoke-virtual c "Landroid/view/View;" "getHeight" "()I")
                             (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I"))
                           (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I"))
                         (dex-invoke-direct this :self "viewport" "()I")))))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((w 0))
      (let ((h 0))
        (let ((state 0))
          (let ((c (if (dex-if-gtz (dex-invoke-virtual this :self "getChildCount" "()I"))
                     (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                     0)))
            (when (and
                    (dex-if-nez c)
                    (dex-if-ne (dex-invoke-virtual c "Landroid/view/View;" "getVisibility" "()I")
                      (dex-sget "Landroid/view/View;" "GONE" "I")))
              (let ((lp (dex-check-cast "Landroid/view/ViewGroup$MarginLayoutParams;"
                          (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                            "()Landroid/view/ViewGroup$LayoutParams;"))))
                (let ((ws (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I"
                            width-measure-spec
                            (dex-add-int
                              (dex-add-int
                                (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                                  (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                                (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I"))
                              (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I"))
                            (dex-iget lp "Landroid/view/ViewGroup$LayoutParams;" "width" "I"))))
                  (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V" ws
                    (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" 0
                      (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")))
                  (setq w (dex-add-int
                            (dex-add-int (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredWidth" "()I")
                              (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin" "I"))
                            (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "rightMargin" "I")))
                  (setq h (dex-add-int
                            (dex-add-int
                              (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I")
                              (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I"))
                            (dex-iget lp "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I")))
                  (setq state (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredState" "()I")))))
            (setq w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                      (dex-add-int (dex-add-int w (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                        (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                      (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")))
            (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                      (dex-add-int (dex-add-int h (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                        (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                      (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
            (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
              (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" w width-measure-spec
                state) (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" h
                         height-measure-spec 0))
            (when (or
                    (or (dex-if-eqz c) (not (dex-if-nez (java-field "fillViewport" "Z"))))
                    (dex-if-eq
                      (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I"
                        height-measure-spec) (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")))
              (java-return))
            (let ((lp-2 (dex-check-cast "Landroid/view/ViewGroup$MarginLayoutParams;"
                          (dex-invoke-virtual c "Landroid/view/View;" "getLayoutParams"
                            "()Landroid/view/ViewGroup$LayoutParams;"))))
              (let ((height (dex-sub-int
                              (dex-sub-int
                                (dex-sub-int
                                  (dex-sub-int (dex-invoke-virtual this :self "getMeasuredHeight" "()I")
                                    (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                                  (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                                (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "topMargin" "I"))
                              (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "bottomMargin" "I"))))
                (when (dex-if-lt (dex-invoke-virtual c "Landroid/view/View;" "getMeasuredHeight" "()I") height)
                  (let ((ws-2 (dex-invoke-static "Landroid/view/ViewGroup;" "getChildMeasureSpec" "(III)I"
                                width-measure-spec
                                (dex-add-int
                                  (dex-add-int
                                    (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                                      (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                                    (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;" "leftMargin"
                                      "I")) (dex-iget lp-2 "Landroid/view/ViewGroup$MarginLayoutParams;"
                                              "rightMargin" "I"))
                                (dex-iget lp-2 "Landroid/view/ViewGroup$LayoutParams;" "width" "I"))))
                    (dex-invoke-virtual c "Landroid/view/View;" "measure" "(II)V" ws-2
                      (dex-invoke-static "Landroid/view/View$MeasureSpec;" "makeMeasureSpec" "(II)I" height
                        (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))))))))))))
  (:method "onLayout" "(ZIIII)V" (changed l t% r b) (:protected)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "onLayout" "(ZIIII)V" changed l t% r b)
    (dex-invoke-virtual this :self "scrollTo" "(II)V" (dex-invoke-virtual this :self "getScrollX" "()I")
      (dex-invoke-virtual this :self "getScrollY" "()I")))
  (:method "scrollTo" "(II)V" (x y) (:public)
    (when (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I"))
      (progn (dex-invoke-super this "Landroid/widget/FrameLayout;" "scrollTo" "(II)V" x y) (java-return)))
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "scrollTo" "(II)V" x
      (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
        (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
          (dex-invoke-direct this :self "getScrollRange" "()I") y))))
  (:method "smoothScrollBy" "(II)V" (dx dy) (:public :final)
    (if (dex-if-nez (java-field "smoothScrolling" "Z"))
      (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;") "Landroid/widget/ScrollDrag;"
        "smoothScrollBy" "(I)V" dy)
      (dex-invoke-virtual this :self "scrollBy" "(II)V" dx dy)))
  (:method "smoothScrollTo" "(II)V" (x y) (:public :final)
    (dex-invoke-virtual this :self "smoothScrollBy" "(II)V"
      (dex-sub-int x (dex-invoke-virtual this :self "getScrollX" "()I"))
      (dex-sub-int y (dex-invoke-virtual this :self "getScrollY" "()I"))))
  (:method "fling" "(I)V" (velocity-y) (:public)
    (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;") "Landroid/widget/ScrollDrag;"
      "fling" "(I)V" velocity-y))
  (:method "fullScroll" "(I)Z" (direction) (:public)
    (java-return (dex-invoke-direct this :self "scrollToEdge" "(I)Z"
                   (if (dex-if-eq direction (dex-sget "Landroid/view/View;" "FOCUS_DOWN" "I"))
                     (dex-invoke-direct this :self "getScrollRange" "()I")
                     0))))
  (:method "pageScroll" "(I)Z" (direction) (:public)
    (java-return (dex-invoke-direct this :self "scrollToEdge" "(I)Z"
                   (dex-add-int (dex-invoke-virtual this :self "getScrollY" "()I")
                     (if (dex-if-eq direction (dex-sget "Landroid/view/View;" "FOCUS_DOWN" "I"))
                       (dex-invoke-direct this :self "viewport" "()I")
                       (dex-neg-int (dex-invoke-direct this :self "viewport" "()I")))))))
  (:method "arrowScroll" "(I)Z" (direction) (:public)
    (java-return (dex-invoke-direct this :self "scrollToEdge" "(I)Z"
                   (dex-add-int (dex-invoke-virtual this :self "getScrollY" "()I")
                     (if (dex-if-eq direction (dex-sget "Landroid/view/View;" "FOCUS_DOWN" "I"))
                       (dex-div-int (dex-invoke-virtual this :self "getMaxScrollAmount" "()I") 5)
                       (dex-div-int (dex-neg-int (dex-invoke-virtual this :self "getMaxScrollAmount" "()I")) 5))))))
  (:method "scrollToEdge" "(I)Z" (y) (:private)
    (let ((target (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                    (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                      (dex-invoke-direct this :self "getScrollRange" "()I") y))))
      (when (dex-if-eq target (dex-invoke-virtual this :self "getScrollY" "()I")) (java-return 0))
      (dex-invoke-virtual this :self "smoothScrollTo" "(II)V"
        (dex-invoke-virtual this :self "getScrollX" "()I") target)
      (java-return 1)))
  (:method "dispatchKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (java-return (b2i (or
                        (dex-if-nez (dex-invoke-super this "Landroid/widget/FrameLayout;" "dispatchKeyEvent"
                                      "(Landroid/view/KeyEvent;)Z" event))
                        (dex-if-nez (dex-invoke-virtual this :self "executeKeyEvent"
                                      "(Landroid/view/KeyEvent;)Z" event))))))
  (:method "executeKeyEvent" "(Landroid/view/KeyEvent;)Z" (event) (:public)
    (when (dex-if-ne (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getAction" "()I")
            (dex-sget "Landroid/view/KeyEvent;" "ACTION_DOWN" "I"))
      (java-return 0))
    (block break-1
      (let ((%switch-2 (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getKeyCode" "()I")))
        (tagbody
          (dex-sparse-switch %switch-2 ((19) case-3) ((20) case-4) ((62) case-5) (:default case-6))
          case-3
          (java-return (if (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isAltPressed"
                                         "()Z"))
                         (dex-invoke-virtual this :self "fullScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_UP" "I"))
                         (dex-invoke-virtual this :self "arrowScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_UP" "I"))))
          case-4
          (java-return (if (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isAltPressed"
                                         "()Z"))
                         (dex-invoke-virtual this :self "fullScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_DOWN" "I"))
                         (dex-invoke-virtual this :self "arrowScroll" "(I)Z"
                           (dex-sget "Landroid/view/View;" "FOCUS_DOWN" "I"))))
          case-5
          (java-return (dex-invoke-virtual this :self "pageScroll" "(I)Z"
                         (if (dex-if-nez (dex-invoke-virtual event "Landroid/view/KeyEvent;" "isShiftPressed"
                                           "()Z"))
                           (dex-sget "Landroid/view/View;" "FOCUS_UP" "I")
                           (dex-sget "Landroid/view/View;" "FOCUS_DOWN" "I"))))
          case-6
          (java-return 0)))))
  (:method "onInterceptTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;")
                   "Landroid/widget/ScrollDrag;" "intercept" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (java-return (dex-invoke-virtual (java-field "drag" "Landroid/widget/ScrollDrag;")
                   "Landroid/widget/ScrollDrag;" "touch" "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "computeVerticalScrollRange" "()I" () (:protected)
    (when (dex-if-eqz (dex-invoke-virtual this :self "getChildCount" "()I"))
      (java-return (dex-invoke-direct this :self "viewport" "()I")))
    (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                   (dex-invoke-direct this :self "viewport" "()I")
                   (dex-invoke-virtual (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" 0)
                     "Landroid/view/View;" "getBottom" "()I"))))
  (:method "computeVerticalScrollOffset" "()I" () (:protected)
    (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                   (dex-invoke-super this "Landroid/widget/FrameLayout;" "computeVerticalScrollOffset" "()I"))))
  (:method "requestChildRectangleOnScreen" "(Landroid/view/View;Landroid/graphics/Rect;Z)Z"
      (child rectangle immediate) (:public)
    (let ((top (dex-sub-int
                 (dex-add-int (dex-invoke-virtual child "Landroid/view/View;" "getTop" "()I")
                   (dex-iget rectangle "Landroid/graphics/Rect;" "top" "I"))
                 (dex-invoke-virtual this :self "getScrollY" "()I"))))
      (let ((bottom (dex-sub-int
                      (dex-add-int (dex-invoke-virtual child "Landroid/view/View;" "getTop" "()I")
                        (dex-iget rectangle "Landroid/graphics/Rect;" "bottom" "I"))
                      (dex-invoke-virtual this :self "getScrollY" "()I"))))
        (let ((delta (if (dex-if-ltz top)
                       top
                       (if (dex-if-gt bottom (dex-invoke-direct this :self "viewport" "()I"))
                         (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I"
                           (dex-sub-int bottom (dex-invoke-direct this :self "viewport" "()I")) top)
                         0))))
          (when (dex-if-eqz delta) (java-return 0))
          (if (dex-if-nez immediate)
            (dex-invoke-virtual this :self "scrollBy" "(II)V" 0 delta)
            (dex-invoke-virtual this :self "smoothScrollBy" "(II)V" 0 delta))
          (java-return 1)))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/ScrollView$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/ScrollDrag$Target;")
    :source "android/widget/ScrollView.java")
  (:field "this$0" "Landroid/widget/ScrollView;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/ScrollView;)V" (%outer) (:constructor)
    (java-set-field "this$0" "Landroid/widget/ScrollView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "position" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "this$0" "Landroid/widget/ScrollView;")
                   "Landroid/widget/ScrollView;" "getScrollY" "()I")))
  (:method "range" "()I" () (:public)
    (java-return (dex-invoke-direct (java-field "this$0" "Landroid/widget/ScrollView;")
                   "Landroid/widget/ScrollView;" "getScrollRange" "()I")))
  (:method "scrollToPosition" "(I)V" (position) (:public)
    (dex-invoke-virtual (java-field "this$0" "Landroid/widget/ScrollView;") "Landroid/widget/ScrollView;"
      "scrollTo" "(II)V"
      (dex-invoke-virtual (java-field "this$0" "Landroid/widget/ScrollView;") "Landroid/widget/ScrollView;"
        "getScrollX" "()I") position)))
(java-class "Landroid/widget/Scroller;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/Scroller.java")
  (:field "x" "Landroid/widget/ScrollAxis;" (:private :final))
  (:field "y" "Landroid/widget/ScrollAxis;" (:private :final))
  (:field "interpolator" "Landroid/view/animation/Interpolator;" (:private :final))
  (:field "ppi" "F" (:private :final))
  (:field "deceleration" "F" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/view/animation/Interpolator;)V"
      context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/animation/Interpolator;)V" (context interpolator)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Landroid/view/animation/Interpolator;Z)V" context interpolator 1))
  (:method "<init>" "(Landroid/content/Context;Landroid/view/animation/Interpolator;Z)V"
      (context interpolator flywheel) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "x" "Landroid/widget/ScrollAxis;" (java-new "Landroid/widget/ScrollAxis;" "()V"))
    (java-set-field "y" "Landroid/widget/ScrollAxis;" (java-new "Landroid/widget/ScrollAxis;" "()V"))
    (java-set-field "interpolator" "Landroid/view/animation/Interpolator;" interpolator)
    (java-set-field "ppi" "F"
      (dex-mul-float
        (dex-iget
          (dex-invoke-virtual
            (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
              "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;" "getDisplayMetrics"
            "()Landroid/util/DisplayMetrics;") "Landroid/util/DisplayMetrics;" "density" "F")
        (dex-const-float #x43200000)))
    (dex-invoke-virtual this :self "setFriction" "(F)V"
      (dex-invoke-static "Landroid/view/ViewConfiguration;" "getScrollFriction" "()F")))
  (:method "setFriction" "(F)V" (friction) (:public :final)
    (java-set-field "deceleration" "F"
      (dex-mul-float
        (dex-mul-float
          (dex-mul-float (dex-sget "Landroid/hardware/SensorManager;" "GRAVITY_EARTH" "F")
            (dex-const-float #x421D7AE1)) (java-field "ppi" "F")) friction)))
  (:method "isFinished" "()Z" () (:public :final)
    (java-return (b2i (and
                        (dex-if-nez (dex-iget-boolean (java-field "x" "Landroid/widget/ScrollAxis;")
                                      "Landroid/widget/ScrollAxis;" "finished" "Z"))
                        (dex-if-nez (dex-iget-boolean (java-field "y" "Landroid/widget/ScrollAxis;")
                                      "Landroid/widget/ScrollAxis;" "finished" "Z"))))))
  (:method "forceFinished" "(Z)V" (finished) (:public :final)
    (let* ((%object-1 (java-field "x" "Landroid/widget/ScrollAxis;")))
      (dex-iput-boolean %object-1 "Landroid/widget/ScrollAxis;" "finished" "Z" finished))
    (let* ((%object-2 (java-field "y" "Landroid/widget/ScrollAxis;")))
      (dex-iput-boolean %object-2 "Landroid/widget/ScrollAxis;" "finished" "Z" finished)))
  (:method "getDuration" "()I" () (:public :final)
    (java-return (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                   (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                     "duration" "I") (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;")
                                       "Landroid/widget/ScrollAxis;" "duration" "I"))))
  (:method "getCurrX" "()I" () (:public :final)
    (java-return (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "curr"
                   "I")))
  (:method "getCurrY" "()I" () (:public :final)
    (java-return (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "curr"
                   "I")))
  (:method "getCurrVelocity" "()F" () (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (java-return (dex-double-to-float (dex-invoke-static "Ljava/lang/Math;" "hypot" "(DD)D"
                                          (dex-float-to-double (dex-invoke-virtual
                                                                 (java-field "x" "Landroid/widget/ScrollAxis;")
                                                                 "Landroid/widget/ScrollAxis;" "velocity"
                                                                 "(J)F" now))
                                          (dex-float-to-double (dex-invoke-virtual
                                                                 (java-field "y" "Landroid/widget/ScrollAxis;")
                                                                 "Landroid/widget/ScrollAxis;" "velocity"
                                                                 "(J)F" now)))))))
  (:method "getStartX" "()I" () (:public :final)
    (java-return (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                   "start" "I")))
  (:method "getStartY" "()I" () (:public :final)
    (java-return (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
                   "start" "I")))
  (:method "getFinalX" "()I" () (:public :final)
    (java-return (dex-iget (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "fin"
                   "I")))
  (:method "getFinalY" "()I" () (:public :final)
    (java-return (dex-iget (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "fin"
                   "I")))
  (:method "computeScrollOffset" "()Z" () (:public)
    (when (dex-if-nez (dex-invoke-virtual this :self "isFinished" "()Z")) (java-return 0))
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "update" "(JLandroid/view/animation/Interpolator;)Z" now
        (java-field "interpolator" "Landroid/view/animation/Interpolator;"))
      (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "update" "(JLandroid/view/animation/Interpolator;)Z" now
        (java-field "interpolator" "Landroid/view/animation/Interpolator;"))
      (java-return 1)))
  (:method "startScroll" "(IIII)V" (start-x start-y dx dy) (:public)
    (dex-invoke-virtual this :self "startScroll" "(IIIII)V" start-x start-y dx dy 250))
  (:method "startScroll" "(IIIII)V" (start-x start-y dx dy duration) (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "startScroll" "(IIIJ)V" start-x dx duration now)
      (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "startScroll" "(IIIJ)V" start-y dy duration now)))
  (:method "fling" "(IIIIIIII)V" (start-x start-y velocity-x velocity-y min-x max-x min-y max-y) (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (let ((v (dex-invoke-static "Ljava/lang/Math;" "hypot" "(DD)D" (dex-int-to-double velocity-x)
                 (dex-int-to-double velocity-y))))
        (let ((ax (if (dex-if-gtz (dex-cmpl-double v (dex-int-to-double 0)))
                    (dex-double-to-float (dex-div-double
                                           (dex-float-to-double (dex-mul-float (java-field "deceleration" "F")
                                                                  (dex-int-to-float (dex-invoke-static
                                                                                      "Ljava/lang/Math;" "abs"
                                                                                      "(I)I" velocity-x)))) v))
                    (java-field "deceleration" "F"))))
          (let ((ay (if (dex-if-gtz (dex-cmpl-double v (dex-int-to-double 0)))
                      (dex-double-to-float (dex-div-double
                                             (dex-float-to-double (dex-mul-float
                                                                    (java-field "deceleration" "F")
                                                                    (dex-int-to-float (dex-invoke-static
                                                                                        "Ljava/lang/Math;"
                                                                                        "abs" "(I)I"
                                                                                        velocity-y)))) v))
                      (java-field "deceleration" "F"))))
            (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
              "fling" "(IIIIFJ)V" start-x velocity-x min-x max-x
              (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" ax (dex-const-float #x3A83126F)) now)
            (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
              "fling" "(IIIIFJ)V" start-y velocity-y min-y max-y
              (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" ay (dex-const-float #x3A83126F)) now))))))
  (:method "abortAnimation" "()V" () (:public)
    (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "abort"
      "()V")
    (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;" "abort"
      "()V"))
  (:method "extendDuration" "(I)V" (extend) (:public)
    (let ((now (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis" "()J")))
      (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "extend" "(IJ)V" extend now)
      (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
        "extend" "(IJ)V" extend now)))
  (:method "timePassed" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;")
                   "Landroid/widget/ScrollAxis;" "elapsed" "(J)I"
                   (dex-invoke-static "Landroid/view/animation/AnimationUtils;" "currentAnimationTimeMillis"
                     "()J"))))
  (:method "setFinalX" "(I)V" (new-x) (:public)
    (dex-invoke-virtual (java-field "x" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
      "setFinal" "(I)V" new-x))
  (:method "setFinalY" "(I)V" (new-y) (:public)
    (dex-invoke-virtual (java-field "y" "Landroid/widget/ScrollAxis;") "Landroid/widget/ScrollAxis;"
      "setFinal" "(I)V" new-y)))
(java-class "Landroid/widget/SeekBar;"
  (:super "Landroid/widget/AbsSeekBar;" :access (:public) :source "android/widget/SeekBar.java")
  (:field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsSeekBar;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "setOnSeekBarChangeListener" "(Landroid/widget/SeekBar$OnSeekBarChangeListener;)V" (l) (:public)
    (java-set-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;" l))
  (:method "onProgressRefresh" "(Z)V" (from-user) ()
    (when (dex-if-nez (java-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;"))
      (dex-invoke-interface (java-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;")
        "Landroid/widget/SeekBar$OnSeekBarChangeListener;" "onProgressChanged" "(Landroid/widget/SeekBar;IZ)V"
        this (dex-invoke-virtual this :self "getProgress" "()I") from-user)))
  (:method "onStartTrackingTouch" "()V" () ()
    (when (dex-if-nez (java-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;"))
      (dex-invoke-interface (java-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;")
        "Landroid/widget/SeekBar$OnSeekBarChangeListener;" "onStartTrackingTouch"
        "(Landroid/widget/SeekBar;)V" this)))
  (:method "onStopTrackingTouch" "()V" () ()
    (when (dex-if-nez (java-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;"))
      (dex-invoke-interface (java-field "listener" "Landroid/widget/SeekBar$OnSeekBarChangeListener;")
        "Landroid/widget/SeekBar$OnSeekBarChangeListener;" "onStopTrackingTouch" "(Landroid/widget/SeekBar;)V"
        this)))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/SeekBar$OnSeekBarChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/SeekBar.java" :outer "Landroid/widget/SeekBar;")
  (:method "onProgressChanged" "(Landroid/widget/SeekBar;IZ)V" (seek-bar progress from-user)
      (:public :abstract))
  (:method "onStartTrackingTouch" "(Landroid/widget/SeekBar;)V" (seek-bar) (:public :abstract))
  (:method "onStopTrackingTouch" "(Landroid/widget/SeekBar;)V" (seek-bar) (:public :abstract)))
(java-class "Landroid/widget/ShareActionProvider;"
  (:super "Landroid/view/ActionProvider;" :access (:public) :source "android/widget/ShareActionProvider.java")
  (:field "DEFAULT_SHARE_HISTORY_FILE_NAME" "Ljava/lang/String;" (:public :static :final)
    (dex-const-string "share_history.xml"))
  (:field "context" "Landroid/content/Context;" (:private :final))
  (:field "historyFileName" "Ljava/lang/String;" (:private))
  (:field "shareIntent" "Landroid/content/Intent;" (:private))
  (:field "listener" "Landroid/widget/ShareActionProvider$OnShareTargetSelectedListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/ActionProvider;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "historyFileName" "Ljava/lang/String;"
      (dex-sget-object :self "DEFAULT_SHARE_HISTORY_FILE_NAME" "Ljava/lang/String;"))
    (java-set-field "context" "Landroid/content/Context;" context))
  (:method "setOnShareTargetSelectedListener"
      "(Landroid/widget/ShareActionProvider$OnShareTargetSelectedListener;)V" (listener) (:public)
    (java-set-field "listener" "Landroid/widget/ShareActionProvider$OnShareTargetSelectedListener;" listener))
  (:method "onCreateActionView" "()Landroid/view/View;" () (:public)
    (let ((v (java-new "Landroid/view/View;" "(Landroid/content/Context;)V"
               (java-field "context" "Landroid/content/Context;"))))
      (dex-invoke-virtual v "Landroid/view/View;" "setVisibility" "(I)V"
        (dex-sget "Landroid/view/View;" "GONE" "I"))
      (java-return v)))
  (:method "hasSubMenu" "()Z" () (:public) (java-return 0))
  (:method "setShareHistoryFileName" "(Ljava/lang/String;)V" (share-history-file) (:public)
    (java-set-field "historyFileName" "Ljava/lang/String;" share-history-file))
  (:method "setShareIntent" "(Landroid/content/Intent;)V" (share-intent) (:public)
    (java-set-field "shareIntent" "Landroid/content/Intent;" share-intent)))
(java-class "Landroid/widget/ShareActionProvider$OnShareTargetSelectedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/ShareActionProvider.java" :outer "Landroid/widget/ShareActionProvider;")
  (:method "onShareTargetSelected" "(Landroid/widget/ShareActionProvider;Landroid/content/Intent;)Z"
      (source intent) (:public :abstract)))
(java-class "Landroid/widget/SimpleCursorAdapter;"
  (:super "Landroid/widget/ResourceCursorAdapter;" :access (:public)
    :source "android/widget/SimpleCursorAdapter.java")
  (:field "mFrom" "[I" (:protected))
  (:field "mTo" "[I" (:protected))
  (:field "originalFrom" "[Ljava/lang/String;" (:private))
  (:field "stringConversionColumn" "I" (:private))
  (:field "stringConverter" "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;" (:private))
  (:field "viewBinder" "Landroid/widget/SimpleCursorAdapter$ViewBinder;" (:private))
  (:method "<init>" "(Landroid/content/Context;ILandroid/database/Cursor;[Ljava/lang/String;[I)V"
      (context layout c from to) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ResourceCursorAdapter;" "<init>"
      "(Landroid/content/Context;ILandroid/database/Cursor;)V" context layout c)
    (java-set-field "stringConversionColumn" "I" -1)
    (java-set-field "mTo" "[I" to)
    (java-set-field "originalFrom" "[Ljava/lang/String;" from)
    (dex-invoke-direct this :self "findColumns" "(Landroid/database/Cursor;[Ljava/lang/String;)V" c from))
  (:method "<init>" "(Landroid/content/Context;ILandroid/database/Cursor;[Ljava/lang/String;[II)V"
      (context layout c from to flags) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/ResourceCursorAdapter;" "<init>"
      "(Landroid/content/Context;ILandroid/database/Cursor;I)V" context layout c flags)
    (java-set-field "stringConversionColumn" "I" -1)
    (java-set-field "mTo" "[I" to)
    (java-set-field "originalFrom" "[Ljava/lang/String;" from)
    (dex-invoke-direct this :self "findColumns" "(Landroid/database/Cursor;[Ljava/lang/String;)V" c from))
  (:method "findColumns" "(Landroid/database/Cursor;[Ljava/lang/String;)V" (c from) (:private)
    (when (dex-if-eqz c) (progn (java-set-field "mFrom" "[I" 0) (java-return)))
    (java-set-field "mFrom" "[I" (dex-new-array "[I" (dex-array-length from)))
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-array-length from)) (setq i (dex-add-int i 1)))
        (let* ((%array-3 (java-field "mFrom" "[I")) (%index-4 i))
          (dex-aput %array-3 %index-4
            (dex-invoke-interface c "Landroid/database/Cursor;" "getColumnIndexOrThrow"
              "(Ljava/lang/String;)I" (dex-aget-object from i)))))))
  (:method "bindView" "(Landroid/view/View;Landroid/content/Context;Landroid/database/Cursor;)V"
      (view context cursor) (:public)
    :form
    (let ((t% 0) (img 0))
      (block method
        (let* ((i 0))
          (java-loop ((dex-if-lt i (dex-array-length (java-field "mTo" "[I"))) (setq i (dex-add-int i 1)))
            (let ((v (dex-invoke-virtual view "Landroid/view/View;" "findViewById" "(I)Landroid/view/View;"
                       (dex-aget (java-field "mTo" "[I") i))))
              (when (dex-if-eqz v) (return-from continue))
              (when (and
                      (dex-if-nez (java-field "viewBinder" "Landroid/widget/SimpleCursorAdapter$ViewBinder;"))
                      (dex-if-nez (dex-invoke-interface
                                    (java-field "viewBinder" "Landroid/widget/SimpleCursorAdapter$ViewBinder;")
                                    "Landroid/widget/SimpleCursorAdapter$ViewBinder;" "setViewValue"
                                    "(Landroid/view/View;Landroid/database/Cursor;I)Z" v cursor
                                    (dex-aget (java-field "mFrom" "[I") i))))
                (return-from continue))
              (let ((text (dex-invoke-interface cursor "Landroid/database/Cursor;" "getString"
                            "(I)Ljava/lang/String;" (dex-aget (java-field "mFrom" "[I") i))))
                (when (dex-if-eqz text) (setq text (dex-const-string "")))
                (if (java-instance t% "Landroid/widget/TextView;" v)
                  (dex-invoke-virtual this :self "setViewText"
                    "(Landroid/widget/TextView;Ljava/lang/String;)V" t% text)
                  (if (java-instance img "Landroid/widget/ImageView;" v)
                    (dex-invoke-virtual this :self "setViewImage"
                      "(Landroid/widget/ImageView;Ljava/lang/String;)V" img text)
                    (dex-throw (java-new "Ljava/lang/IllegalStateException;" "(Ljava/lang/String;)V"
                                 (java-string
                                   ("Ljava/lang/String;" (dex-invoke-virtual
                                                           (dex-invoke-virtual v "Landroid/view/View;"
                                                             "getClass" "()Ljava/lang/Class;")
                                                           "Ljava/lang/Class;" "getName"
                                                           "()Ljava/lang/String;"))
                                   " is not a view that can be bound by this SimpleCursorAdapter"))))))))))))
  (:method "getViewBinder" "()Landroid/widget/SimpleCursorAdapter$ViewBinder;" () (:public)
    (java-return (java-field "viewBinder" "Landroid/widget/SimpleCursorAdapter$ViewBinder;")))
  (:method "setViewBinder" "(Landroid/widget/SimpleCursorAdapter$ViewBinder;)V" (view-binder) (:public)
    (java-set-field "viewBinder" "Landroid/widget/SimpleCursorAdapter$ViewBinder;" view-binder))
  (:method "setViewImage" "(Landroid/widget/ImageView;Ljava/lang/String;)V" (v value) (:public)
    (dex-try
      (dex-invoke-virtual v "Landroid/widget/ImageView;" "setImageResource" "(I)V"
        (dex-invoke-static "Ljava/lang/Integer;" "parseInt" "(Ljava/lang/String;)I" value))
      (:catch ("Ljava/lang/NumberFormatException;") e
        (dex-invoke-virtual v "Landroid/widget/ImageView;" "setImageURI" "(Landroid/net/Uri;)V"
          (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;" value)))))
  (:method "setViewText" "(Landroid/widget/TextView;Ljava/lang/String;)V" (v text) (:public)
    (dex-invoke-virtual v "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V" text))
  (:method "getStringConversionColumn" "()I" () (:public)
    (java-return (java-field "stringConversionColumn" "I")))
  (:method "setStringConversionColumn" "(I)V" (string-conversion-column) (:public)
    (java-set-field "stringConversionColumn" "I" string-conversion-column))
  (:method "getCursorToStringConverter" "()Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;" ()
      (:public)
    (java-return (java-field "stringConverter" "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;")))
  (:method "setCursorToStringConverter" "(Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;)V"
      (cursor-to-string-converter) (:public)
    (java-set-field "stringConverter" "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;"
      cursor-to-string-converter))
  (:method "convertToString" "(Landroid/database/Cursor;)Ljava/lang/CharSequence;" (cursor) (:public)
    (when (dex-if-nez (java-field "stringConverter"
                        "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;"))
      (java-return (dex-invoke-interface
                     (java-field "stringConverter"
                       "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;")
                     "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;" "convertToString"
                     "(Landroid/database/Cursor;)Ljava/lang/CharSequence;" cursor)))
    (when (dex-if-gt (java-field "stringConversionColumn" "I") -1)
      (java-return (dex-invoke-interface cursor "Landroid/database/Cursor;" "getString"
                     "(I)Ljava/lang/String;" (java-field "stringConversionColumn" "I"))))
    (java-return (dex-invoke-super this "Landroid/widget/ResourceCursorAdapter;" "convertToString"
                   "(Landroid/database/Cursor;)Ljava/lang/CharSequence;" cursor)))
  (:method "swapCursor" "(Landroid/database/Cursor;)Landroid/database/Cursor;" (c) (:public)
    (dex-invoke-direct this :self "findColumns" "(Landroid/database/Cursor;[Ljava/lang/String;)V" c
      (java-field "originalFrom" "[Ljava/lang/String;"))
    (java-return (dex-invoke-super this "Landroid/widget/ResourceCursorAdapter;" "swapCursor"
                   "(Landroid/database/Cursor;)Landroid/database/Cursor;" c)))
  (:method "changeCursorAndColumns" "(Landroid/database/Cursor;[Ljava/lang/String;[I)V" (c from to) (:public)
    (java-set-field "originalFrom" "[Ljava/lang/String;" from)
    (java-set-field "mTo" "[I" to)
    (dex-invoke-direct this :self "findColumns" "(Landroid/database/Cursor;[Ljava/lang/String;)V" c
      (java-field "originalFrom" "[Ljava/lang/String;"))
    (dex-invoke-super this "Landroid/widget/ResourceCursorAdapter;" "changeCursor"
      "(Landroid/database/Cursor;)V" c)))
(java-class "Landroid/widget/SimpleCursorAdapter$ViewBinder;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/SimpleCursorAdapter.java" :outer "Landroid/widget/SimpleCursorAdapter;")
  (:method "setViewValue" "(Landroid/view/View;Landroid/database/Cursor;I)Z" (view cursor column-index)
      (:public :abstract)))
(java-class "Landroid/widget/SimpleCursorAdapter$CursorToStringConverter;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/SimpleCursorAdapter.java" :outer "Landroid/widget/SimpleCursorAdapter;")
  (:method "convertToString" "(Landroid/database/Cursor;)Ljava/lang/CharSequence;" (cursor)
      (:public :abstract)))
(java-class "Landroid/widget/Space;"
  (:super "Landroid/view/View;" :access (:public :final) :source "android/widget/Space.java")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (when (dex-if-eq (dex-invoke-virtual this :self "getVisibility" "()I")
            (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
      (dex-invoke-virtual this :self "setVisibility" "(I)V" (dex-sget "Landroid/view/View;" "INVISIBLE" "I"))))
  (:method "draw" "(Landroid/graphics/Canvas;)V" (canvas) (:public))
  (:method "size" "(II)I" (size spec) (:private :static)
    (let ((mode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" spec)))
      (let ((spec-size (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I" spec)))
        (java-return (if (dex-if-eq mode (dex-sget "Landroid/view/View$MeasureSpec;" "AT_MOST" "I"))
                       (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" size spec-size)
                       (if (dex-if-eq mode (dex-sget "Landroid/view/View$MeasureSpec;" "EXACTLY" "I"))
                         spec-size
                         size))))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
      (dex-invoke-static :self "size" "(II)I" (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")
        width-measure-spec) (dex-invoke-static :self "size" "(II)I"
                              (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")
                              height-measure-spec))))
(java-class "Landroid/widget/Spinner;"
  (:super "Landroid/widget/AbsSpinner;" :access (:public) :source "android/widget/Spinner.java")
  (:field "MODE_DIALOG" "I" (:public :static :final) 0)
  (:field "MODE_DROPDOWN" "I" (:public :static :final) 1)
  (:field "mode" "I" (:private :final))
  (:field "dropDownWidth" "I" (:private))
  (:field "dropDownHorizontalOffset" "I" (:private))
  (:field "dropDownVerticalOffset" "I" (:private))
  (:field "gravity" "I" (:private))
  (:field "popupBackground" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "prompt" "Ljava/lang/CharSequence;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;I)V" (context mode) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;III)V"
      context 0 0 0 mode))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;III)V"
      context attrs def-style-attr 0 -1))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr mode) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;III)V"
      context attrs def-style-attr 0 mode))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;III)V"
      (context attrs def-style-attr def-style-res mode) (:public :constructor)
    (dex-invoke-direct this :self "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;IIILandroid/content/res/Resources$Theme;)V"
      context attrs def-style-attr def-style-res mode 0))
  (:method "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;IIILandroid/content/res/Resources$Theme;)V"
      (context attrs def-style-attr def-style-res mode popup-theme) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/AbsSpinner;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "dropDownWidth" "I" -2)
    (java-set-field "gravity" "I" (dex-sget "Landroid/view/Gravity;" "CENTER" "I"))
    (when (dex-if-eq mode -1)
      (setq mode (if (dex-if-nez attrs)
                   (dex-invoke-interface attrs "Landroid/util/AttributeSet;" "getAttributeIntValue"
                     "(Ljava/lang/String;Ljava/lang/String;I)I"
                     (dex-const-string "http://schemas.android.com/apk/res/android")
                     (dex-const-string "spinnerMode") (dex-sget :self "MODE_DROPDOWN" "I"))
                   (dex-sget :self "MODE_DROPDOWN" "I"))))
    (java-set-field "mode" "I" mode)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setClickable" "(Z)V" 1))
  (:method "setAdapter" "(Landroid/widget/SpinnerAdapter;)V" (adapter) (:public)
    (when (and
            (dex-if-nez adapter)
            (dex-if-ne
              (dex-invoke-interface adapter "Landroid/widget/SpinnerAdapter;" "getViewTypeCount" "()I") 1))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "Spinner adapter view type count must be 1"))))
    (dex-invoke-super this "Landroid/widget/AbsSpinner;" "setAdapter" "(Landroid/widget/SpinnerAdapter;)V"
      adapter))
  (:method "getMode" "()I" () (:public) (java-return (java-field "mode" "I")))
  (:method "setPopupBackgroundDrawable" "(Landroid/graphics/drawable/Drawable;)V" (background) (:public)
    (java-set-field "popupBackground" "Landroid/graphics/drawable/Drawable;" background))
  (:method "setPopupBackgroundResource" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setPopupBackgroundDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "getPopupBackground" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "popupBackground" "Landroid/graphics/drawable/Drawable;")))
  (:method "setDropDownVerticalOffset" "(I)V" (pixels) (:public)
    (java-set-field "dropDownVerticalOffset" "I" pixels))
  (:method "getDropDownVerticalOffset" "()I" () (:public)
    (java-return (java-field "dropDownVerticalOffset" "I")))
  (:method "setDropDownHorizontalOffset" "(I)V" (pixels) (:public)
    (java-set-field "dropDownHorizontalOffset" "I" pixels))
  (:method "getDropDownHorizontalOffset" "()I" () (:public)
    (java-return (java-field "dropDownHorizontalOffset" "I")))
  (:method "setDropDownWidth" "(I)V" (pixels) (:public) (java-set-field "dropDownWidth" "I" pixels))
  (:method "getDropDownWidth" "()I" () (:public) (java-return (java-field "dropDownWidth" "I")))
  (:method "setGravity" "(I)V" (gravity) (:public)
    (when (dex-if-ne (java-field "gravity" "I") gravity)
      (progn (java-set-field "gravity" "I" gravity) (dex-invoke-virtual this :self "requestLayout" "()V"))))
  (:method "getGravity" "()I" () (:public) (java-return (java-field "gravity" "I")))
  (:method "setPrompt" "(Ljava/lang/CharSequence;)V" (prompt) (:public)
    (java-set-field "prompt" "Ljava/lang/CharSequence;" prompt))
  (:method "setPromptId" "(I)V" (prompt-id) (:public)
    (dex-invoke-virtual this :self "setPrompt" "(Ljava/lang/CharSequence;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" prompt-id)))
  (:method "getPrompt" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "prompt" "Ljava/lang/CharSequence;")))
  (:method "getBaseline" "()I" () (:public)
    (let ((c (dex-invoke-virtual this :self "getSelectedView" "()Landroid/view/View;")))
      (java-return (if (and
                         (dex-if-nez c)
                         (dex-if-gez (dex-invoke-virtual c "Landroid/view/View;" "getBaseline" "()I")))
                     (dex-add-int (dex-invoke-virtual c "Landroid/view/View;" "getTop" "()I")
                       (dex-invoke-virtual c "Landroid/view/View;" "getBaseline" "()I"))
                     -1))))
  (:method "performClick" "()Z" () (:public)
    (let ((handled (dex-invoke-super this "Landroid/widget/AbsSpinner;" "performClick" "()Z")))
      (java-return (b2i (or
                          (dex-if-nez handled)
                          (dex-if-gtz (dex-invoke-virtual this :self "getCount" "()I")))))))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (event) (:public)
    (when (not (dex-if-nez (dex-invoke-virtual this :self "isEnabled" "()Z")))
      (java-return (dex-invoke-virtual this :self "isClickable" "()Z")))
    (if (dex-if-eq (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getActionMasked" "()I")
          (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
      (dex-invoke-virtual this :self "setPressed" "(Z)V" 1)
      (if (dex-if-eq (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getActionMasked" "()I")
            (dex-sget "Landroid/view/MotionEvent;" "ACTION_UP" "I"))
        (progn
          (dex-invoke-virtual this :self "setPressed" "(Z)V" 0)
          (dex-invoke-virtual this :self "performClick" "()Z"))
        (when (dex-if-eq (dex-invoke-virtual event "Landroid/view/MotionEvent;" "getActionMasked" "()I")
                (dex-sget "Landroid/view/MotionEvent;" "ACTION_CANCEL" "I"))
          (dex-invoke-virtual this :self "setPressed" "(Z)V" 0))))
    (java-return 1))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((v (dex-invoke-virtual this :self "selectedItemView" "()Landroid/view/View;")))
      (let ((w 0))
        (let ((h 0))
          (when (dex-if-nez v)
            (progn
              (dex-invoke-virtual this :self "measureChild" "(Landroid/view/View;II)V" v width-measure-spec
                height-measure-spec)
              (setq w (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredWidth" "()I"))
              (setq h (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredHeight" "()I"))))
          (setq w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                    (dex-add-int (dex-add-int w (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                      (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                    (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")))
          (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                    (dex-add-int (dex-add-int h (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                      (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                    (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")))
          (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
            (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" w width-measure-spec 0)
            (dex-invoke-static "Landroid/view/View;" "resolveSizeAndState" "(III)I" h height-measure-spec 0))))))
  (:method "onLayout" "(ZIIII)V" (changed l t% r b) (:protected)
    (let ((v (dex-invoke-virtual this :self "getSelectedView" "()Landroid/view/View;")))
      (when (dex-if-eqz v) (java-return))
      (let ((w (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredWidth" "()I")))
        (let ((h (dex-invoke-virtual v "Landroid/view/View;" "getMeasuredHeight" "()I")))
          (let ((inner (dex-sub-int
                         (dex-sub-int (dex-sub-int r l) (dex-invoke-virtual this :self "getPaddingLeft" "()I"))
                         (dex-invoke-virtual this :self "getPaddingRight" "()I"))))
            (let ((x (dex-invoke-virtual this :self "getPaddingLeft" "()I")))
              (let ((hg (dex-and-int
                          (dex-invoke-static "Landroid/view/Gravity;" "getAbsoluteGravity" "(II)I"
                            (java-field "gravity" "I")
                            (dex-invoke-virtual this :self "getLayoutDirection" "()I"))
                          (dex-sget "Landroid/view/Gravity;" "HORIZONTAL_GRAVITY_MASK" "I"))))
                (if (dex-if-eq hg (dex-sget "Landroid/view/Gravity;" "CENTER_HORIZONTAL" "I"))
                  (setq x (dex-add-int x (dex-div-int (dex-sub-int inner w) 2)))
                  (when (dex-if-eq hg (dex-sget "Landroid/view/Gravity;" "RIGHT" "I"))
                    (setq x (dex-add-int x (dex-sub-int inner w)))))
                (let ((y (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                           (dex-div-int
                             (dex-sub-int
                               (dex-sub-int
                                 (dex-sub-int (dex-sub-int b t%)
                                   (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                                 (dex-invoke-virtual this :self "getPaddingBottom" "()I")) h) 2))))
                  (dex-invoke-virtual v "Landroid/view/View;" "layout" "(IIII)V" x y (dex-add-int x w)
                    (dex-add-int y h))))))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/SpinnerAdapter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/Adapter;") :access (:public :abstract :interface)
    :source "android/widget/SpinnerAdapter.java")
  (:method "getDropDownView" "(ILandroid/view/View;Landroid/view/ViewGroup;)Landroid/view/View;"
      (position convert-view parent) (:public :abstract)))
(java-class "Landroid/widget/Switch;"
  (:super "Landroid/widget/CompoundButton;" :access (:public) :source "android/widget/Switch.java")
  (:field "textOn" "Ljava/lang/CharSequence;" (:private))
  (:field "textOff" "Ljava/lang/CharSequence;" (:private))
  (:field "showText" "Z" (:private))
  (:field "splitTrack" "Z" (:private))
  (:field "thumb" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "track" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "thumbTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "trackTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "minWidth" "I" (:private))
  (:field "thumbPadding" "I" (:private))
  (:field "switchPadding" "I" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CompoundButton;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res))
  (:method "getTextOn" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "textOn" "Ljava/lang/CharSequence;")))
  (:method "setTextOn" "(Ljava/lang/CharSequence;)V" (text-on) (:public)
    (java-set-field "textOn" "Ljava/lang/CharSequence;" text-on)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getTextOff" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "textOff" "Ljava/lang/CharSequence;")))
  (:method "setTextOff" "(Ljava/lang/CharSequence;)V" (text-off) (:public)
    (java-set-field "textOff" "Ljava/lang/CharSequence;" text-off)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "setShowText" "(Z)V" (show-text) (:public)
    (java-set-field "showText" "Z" show-text)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getShowText" "()Z" () (:public) (java-return (java-field "showText" "Z")))
  (:method "setSplitTrack" "(Z)V" (split-track) (:public) (java-set-field "splitTrack" "Z" split-track))
  (:method "getSplitTrack" "()Z" () (:public) (java-return (java-field "splitTrack" "Z")))
  (:method "setThumbDrawable" "(Landroid/graphics/drawable/Drawable;)V" (thumb) (:public)
    (java-set-field "thumb" "Landroid/graphics/drawable/Drawable;" thumb)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "setThumbResource" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setThumbDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "getThumbDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "thumb" "Landroid/graphics/drawable/Drawable;")))
  (:method "setTrackDrawable" "(Landroid/graphics/drawable/Drawable;)V" (track) (:public)
    (java-set-field "track" "Landroid/graphics/drawable/Drawable;" track)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "setTrackResource" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setTrackDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "getTrackDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "track" "Landroid/graphics/drawable/Drawable;")))
  (:method "setThumbTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "thumbTint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "thumb" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "thumb" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getThumbTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "thumbTint" "Landroid/content/res/ColorStateList;")))
  (:method "setTrackTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "trackTint" "Landroid/content/res/ColorStateList;" tint)
    (when (dex-if-nez (java-field "track" "Landroid/graphics/drawable/Drawable;"))
      (dex-invoke-virtual (java-field "track" "Landroid/graphics/drawable/Drawable;")
        "Landroid/graphics/drawable/Drawable;" "setTintList" "(Landroid/content/res/ColorStateList;)V" tint)))
  (:method "getTrackTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "trackTint" "Landroid/content/res/ColorStateList;")))
  (:method "setSwitchMinWidth" "(I)V" (pixels) (:public)
    (java-set-field "minWidth" "I" pixels)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getSwitchMinWidth" "()I" () (:public) (java-return (java-field "minWidth" "I")))
  (:method "setThumbTextPadding" "(I)V" (pixels) (:public)
    (java-set-field "thumbPadding" "I" pixels)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getThumbTextPadding" "()I" () (:public) (java-return (java-field "thumbPadding" "I")))
  (:method "setSwitchPadding" "(I)V" (pixels) (:public)
    (java-set-field "switchPadding" "I" pixels)
    (dex-invoke-virtual this :self "requestLayout" "()V"))
  (:method "getSwitchPadding" "()I" () (:public) (java-return (java-field "switchPadding" "I")))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/TabHost;"
  (:super "Landroid/widget/FrameLayout;"
    :interfaces ("Landroid/view/ViewTreeObserver$OnTouchModeChangeListener;") :access (:public)
    :source "android/widget/TabHost.java")
  (:field "ID_TABS" "I" (:private :static :final) 16908307)
  (:field "ID_TABCONTENT" "I" (:private :static :final) 16908305)
  (:field "tabWidget" "Landroid/widget/TabWidget;" (:private))
  (:field "tabContent" "Landroid/widget/FrameLayout;" (:private))
  (:field "tabSpecs" "Ljava/util/ArrayList;" (:private :final))
  (:field "currentTab" "I" (:private))
  (:field "currentView" "Landroid/view/View;" (:private))
  (:field "onTabChangeListener" "Landroid/widget/TabHost$OnTabChangeListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "tabSpecs" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "(I)V" 2))
    (java-set-field "currentTab" "I" -1))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context attrs)
    (java-set-field "tabSpecs" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "(I)V" 2))
    (java-set-field "currentTab" "I" -1))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context attrs def-style-attr)
    (java-set-field "tabSpecs" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "(I)V" 2))
    (java-set-field "currentTab" "I" -1))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "tabSpecs" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "(I)V" 2))
    (java-set-field "currentTab" "I" -1))
  (:method "newTabSpec" "(Ljava/lang/String;)Landroid/widget/TabHost$TabSpec;" (tag) (:public)
    (when (dex-if-eqz tag)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "tag must be non-null"))))
    (java-return (java-new "Landroid/widget/TabHost$TabSpec;" "(Landroid/widget/TabHost;Ljava/lang/String;)V"
                   this tag)))
  (:method "setup" "()V" () (:public)
    (java-set-field "tabWidget" "Landroid/widget/TabWidget;"
      (dex-check-cast "Landroid/widget/TabWidget;"
        (dex-invoke-virtual this :self "findViewById" "(I)Landroid/view/View;" (dex-sget :self "ID_TABS" "I"))))
    (when (dex-if-eqz (java-field "tabWidget" "Landroid/widget/TabWidget;"))
      (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "Your TabHost must have a TabWidget whose id attribute is 'android.R.id.tabs'"))))
    (let* ((%object-1 (java-field "tabWidget" "Landroid/widget/TabWidget;")))
      (dex-iput-object %object-1 "Landroid/widget/TabWidget;" "selectionChangedListener"
        "Landroid/widget/TabWidget$OnTabSelectionChanged;"
        (dex-invoke-custom "Landroid/widget/TabWidget$OnTabSelectionChanged;" "onTabSelectionChanged" "(IZ)V"
          (:invoke-direct :self "lambda$setup$0" "(IZ)V") this)))
    (java-set-field "tabContent" "Landroid/widget/FrameLayout;"
      (dex-check-cast "Landroid/widget/FrameLayout;"
        (dex-invoke-virtual this :self "findViewById" "(I)Landroid/view/View;"
          (dex-sget :self "ID_TABCONTENT" "I"))))
    (when (dex-if-eqz (java-field "tabContent" "Landroid/widget/FrameLayout;"))
      (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                   (dex-const-string
                     "Your TabHost must have a FrameLayout whose id attribute is 'android.R.id.tabcontent'")))))
  (:method "addTab" "(Landroid/widget/TabHost$TabSpec;)V" (tab-spec) (:public)
    (when (dex-if-eqz (dex-iget-object tab-spec "Landroid/widget/TabHost$TabSpec;" "indicator"
                        "Landroid/view/View;"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "you must specify a way to create the tab indicator."))))
    (when (dex-if-eqz (dex-iget-object tab-spec "Landroid/widget/TabHost$TabSpec;" "content"
                        "Landroid/widget/TabHost$ContentStrategy;"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "you must specify a way to create the tab content"))))
    (dex-invoke-virtual (java-field "tabWidget" "Landroid/widget/TabWidget;") "Landroid/widget/TabWidget;"
      "addView" "(Landroid/view/View;)V"
      (dex-iget-object tab-spec "Landroid/widget/TabHost$TabSpec;" "indicator" "Landroid/view/View;"))
    (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" tab-spec)
    (when (dex-if-eq (java-field "currentTab" "I") -1)
      (dex-invoke-virtual this :self "setCurrentTab" "(I)V" 0)))
  (:method "clearAllTabs" "()V" () (:public)
    (dex-invoke-virtual (java-field "tabWidget" "Landroid/widget/TabWidget;") "Landroid/widget/TabWidget;"
      "removeAllViews" "()V")
    (dex-invoke-virtual (java-field "tabContent" "Landroid/widget/FrameLayout;")
      "Landroid/widget/FrameLayout;" "removeAllViews" "()V")
    (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "clear" "()V")
    (java-set-field "currentTab" "I" -1)
    (java-set-field "currentView" "Landroid/view/View;" 0)
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getTabWidget" "()Landroid/widget/TabWidget;" () (:public)
    (java-return (java-field "tabWidget" "Landroid/widget/TabWidget;")))
  (:method "getCurrentTab" "()I" () (:public) (java-return (java-field "currentTab" "I")))
  (:method "getCurrentTabTag" "()Ljava/lang/String;" () (:public)
    (java-return (if (and
                       (dex-if-gez (java-field "currentTab" "I"))
                       (dex-if-lt (java-field "currentTab" "I")
                         (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "size" "()I")))
                   (dex-iget-object
                     (dex-check-cast "Landroid/widget/TabHost$TabSpec;"
                       (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;")
                         "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" (java-field "currentTab" "I")))
                     "Landroid/widget/TabHost$TabSpec;" "tag" "Ljava/lang/String;")
                   0)))
  (:method "getCurrentTabView" "()Landroid/view/View;" () (:public)
    (java-return (if (and
                       (dex-if-gez (java-field "currentTab" "I"))
                       (dex-if-lt (java-field "currentTab" "I")
                         (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;")
                           "Ljava/util/ArrayList;" "size" "()I")))
                   (dex-invoke-virtual (java-field "tabWidget" "Landroid/widget/TabWidget;")
                     "Landroid/widget/TabWidget;" "getChildTabViewAt" "(I)Landroid/view/View;"
                     (java-field "currentTab" "I"))
                   0)))
  (:method "getCurrentView" "()Landroid/view/View;" () (:public)
    (java-return (java-field "currentView" "Landroid/view/View;")))
  (:method "getTabContentView" "()Landroid/widget/FrameLayout;" () (:public)
    (java-return (java-field "tabContent" "Landroid/widget/FrameLayout;")))
  (:method "setCurrentTabByTag" "(Ljava/lang/String;)V" (tag) (:public)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I"))
                  (setq i (dex-add-int i 1)))
        (when (dex-if-nez (dex-invoke-virtual
                            (dex-iget-object
                              (dex-check-cast "Landroid/widget/TabHost$TabSpec;"
                                (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;")
                                  "Ljava/util/ArrayList;" "get" "(I)Ljava/lang/Object;" i))
                              "Landroid/widget/TabHost$TabSpec;" "tag" "Ljava/lang/String;")
                            "Ljava/lang/String;" "equals" "(Ljava/lang/Object;)Z" tag))
          (progn (dex-invoke-virtual this :self "setCurrentTab" "(I)V" i) (java-return))))))
  (:method "setCurrentTab" "(I)V" (index) (:public)
    (when (or
            (or
              (dex-if-ltz index)
              (dex-if-ge index (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;")
                                 "Ljava/util/ArrayList;" "size" "()I")))
            (dex-if-eq index (java-field "currentTab" "I")))
      (java-return))
    (when (dex-if-ne (java-field "currentTab" "I") -1)
      (dex-invoke-interface
        (dex-iget-object
          (dex-check-cast "Landroid/widget/TabHost$TabSpec;"
            (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "get"
              "(I)Ljava/lang/Object;" (java-field "currentTab" "I"))) "Landroid/widget/TabHost$TabSpec;"
          "content" "Landroid/widget/TabHost$ContentStrategy;") "Landroid/widget/TabHost$ContentStrategy;"
        "tabClosed" "()V"))
    (java-set-field "currentTab" "I" index)
    (let ((spec (dex-check-cast "Landroid/widget/TabHost$TabSpec;"
                  (dex-invoke-virtual (java-field "tabSpecs" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;"
                    "get" "(I)Ljava/lang/Object;" index))))
      (dex-invoke-virtual (java-field "tabWidget" "Landroid/widget/TabWidget;") "Landroid/widget/TabWidget;"
        "focusCurrentTab" "(I)V" (java-field "currentTab" "I"))
      (java-set-field "currentView" "Landroid/view/View;"
        (dex-invoke-interface
          (dex-iget-object spec "Landroid/widget/TabHost$TabSpec;" "content"
            "Landroid/widget/TabHost$ContentStrategy;") "Landroid/widget/TabHost$ContentStrategy;"
          "getContentView" "()Landroid/view/View;"))
      (when (dex-if-eqz (dex-invoke-virtual (java-field "currentView" "Landroid/view/View;")
                          "Landroid/view/View;" "getParent" "()Landroid/view/ViewParent;"))
        (dex-invoke-virtual (java-field "tabContent" "Landroid/widget/FrameLayout;")
          "Landroid/widget/FrameLayout;" "addView"
          "(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V"
          (java-field "currentView" "Landroid/view/View;")
          (java-new "Landroid/view/ViewGroup$LayoutParams;" "(II)V"
            (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I")
            (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "MATCH_PARENT" "I"))))
      (when (not (dex-if-nez (dex-invoke-virtual (java-field "tabWidget" "Landroid/widget/TabWidget;")
                               "Landroid/widget/TabWidget;" "hasFocus" "()Z")))
        (dex-invoke-virtual (java-field "currentView" "Landroid/view/View;") "Landroid/view/View;"
          "requestFocus" "()Z"))
      (when (dex-if-nez (java-field "onTabChangeListener" "Landroid/widget/TabHost$OnTabChangeListener;"))
        (dex-invoke-interface
          (java-field "onTabChangeListener" "Landroid/widget/TabHost$OnTabChangeListener;")
          "Landroid/widget/TabHost$OnTabChangeListener;" "onTabChanged" "(Ljava/lang/String;)V"
          (dex-invoke-virtual this :self "getCurrentTabTag" "()Ljava/lang/String;")))))
  (:method "setOnTabChangedListener" "(Landroid/widget/TabHost$OnTabChangeListener;)V" (l) (:public)
    (java-set-field "onTabChangeListener" "Landroid/widget/TabHost$OnTabChangeListener;" l))
  (:method "onAttachedToWindow" "()V" () (:protected)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "onAttachedToWindow" "()V")
    (dex-invoke-virtual
      (dex-invoke-virtual this :self "getViewTreeObserver" "()Landroid/view/ViewTreeObserver;")
      "Landroid/view/ViewTreeObserver;" "addOnTouchModeChangeListener"
      "(Landroid/view/ViewTreeObserver$OnTouchModeChangeListener;)V" this))
  (:method "onDetachedFromWindow" "()V" () (:protected)
    (dex-invoke-super this "Landroid/widget/FrameLayout;" "onDetachedFromWindow" "()V")
    (dex-invoke-virtual
      (dex-invoke-virtual this :self "getViewTreeObserver" "()Landroid/view/ViewTreeObserver;")
      "Landroid/view/ViewTreeObserver;" "removeOnTouchModeChangeListener"
      "(Landroid/view/ViewTreeObserver$OnTouchModeChangeListener;)V" this))
  (:method "onTouchModeChanged" "(Z)V" (is-in-touch-mode) (:public))
  (:method "onSaveInstanceState" "()Landroid/os/Parcelable;" () (:protected)
    (java-return (java-new "Landroid/widget/TabHost$SavedState;"
                   "(Landroid/os/Parcelable;Ljava/lang/String;)V"
                   (dex-invoke-super this "Landroid/widget/FrameLayout;" "onSaveInstanceState"
                     "()Landroid/os/Parcelable;")
                   (dex-invoke-virtual this :self "getCurrentTabTag" "()Ljava/lang/String;"))))
  (:method "onRestoreInstanceState" "(Landroid/os/Parcelable;)V" (state) (:protected)
    :form
    (let ((s 0))
      (block method
        (when (not (java-instance s "Landroid/widget/TabHost$SavedState;" state))
          (progn
            (dex-invoke-super this "Landroid/widget/FrameLayout;" "onRestoreInstanceState"
              "(Landroid/os/Parcelable;)V" state)
            (java-return)))
        (dex-invoke-super this "Landroid/widget/FrameLayout;" "onRestoreInstanceState"
          "(Landroid/os/Parcelable;)V"
          (dex-invoke-virtual s "Landroid/widget/TabHost$SavedState;" "getSuperState"
            "()Landroid/os/Parcelable;"))
        (when (dex-if-nez (dex-iget-object s "Landroid/widget/TabHost$SavedState;" "currentTab"
                            "Ljava/lang/String;"))
          (dex-invoke-virtual this :self "setCurrentTabByTag" "(Ljava/lang/String;)V"
            (dex-iget-object s "Landroid/widget/TabHost$SavedState;" "currentTab" "Ljava/lang/String;"))))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "lambda$setup$0" "(IZ)V" (tab-index clicked) (:private :synthetic)
    (dex-invoke-virtual this :self "setCurrentTab" "(I)V" tab-index)))
(java-class "Landroid/widget/TabHost$OnTabChangeListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/TabHost.java" :outer "Landroid/widget/TabHost;")
  (:method "onTabChanged" "(Ljava/lang/String;)V" (tab-id) (:public :abstract)))
(java-class "Landroid/widget/TabHost$TabContentFactory;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/TabHost.java" :outer "Landroid/widget/TabHost;")
  (:method "createTabContent" "(Ljava/lang/String;)Landroid/view/View;" (tag) (:public :abstract)))
(java-class "Landroid/widget/TabHost$TabSpec;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/TabHost.java"
    :outer "Landroid/widget/TabHost;")
  (:field "this$0" "Landroid/widget/TabHost;" (:final :synthetic))
  (:field "tag" "Ljava/lang/String;" (:private :final))
  (:field "indicator" "Landroid/view/View;" (:private))
  (:field "content" "Landroid/widget/TabHost$ContentStrategy;" (:private))
  (:method "<init>" "(Landroid/widget/TabHost;Ljava/lang/String;)V" (%outer tag) (:private :constructor)
    (java-set-field "this$0" "Landroid/widget/TabHost;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "tag" "Ljava/lang/String;" tag))
  (:method "setIndicator" "(Ljava/lang/CharSequence;)Landroid/widget/TabHost$TabSpec;" (label) (:public)
    (java-return (dex-invoke-virtual this :self "setIndicator"
                   "(Ljava/lang/CharSequence;Landroid/graphics/drawable/Drawable;)Landroid/widget/TabHost$TabSpec;"
                   label 0)))
  (:method "setIndicator"
      "(Ljava/lang/CharSequence;Landroid/graphics/drawable/Drawable;)Landroid/widget/TabHost$TabSpec;"
      (label icon) (:public)
    (let ((t% (java-new "Landroid/widget/TextView;" "(Landroid/content/Context;)V"
                (dex-invoke-virtual (java-field "this$0" "Landroid/widget/TabHost;")
                  "Landroid/widget/TabHost;" "getContext" "()Landroid/content/Context;"))))
      (dex-invoke-virtual t% "Landroid/widget/TextView;" "setText" "(Ljava/lang/CharSequence;)V" label)
      (dex-invoke-virtual t% "Landroid/widget/TextView;" "setGravity" "(I)V"
        (dex-sget "Landroid/view/Gravity;" "CENTER" "I"))
      (when (dex-if-nez icon)
        (dex-invoke-virtual t% "Landroid/widget/TextView;" "setCompoundDrawablesWithIntrinsicBounds"
          "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
          0 icon 0 0))
      (dex-invoke-virtual t% "Landroid/widget/TextView;" "setLayoutParams"
        "(Landroid/view/ViewGroup$LayoutParams;)V"
        (java-new "Landroid/widget/LinearLayout$LayoutParams;" "(IIF)V" 0
          (dex-sget "Landroid/view/ViewGroup$LayoutParams;" "WRAP_CONTENT" "I") (dex-int-to-float 1)))
      (java-set-field "indicator" "Landroid/view/View;" t%)
      (java-return this)))
  (:method "setIndicator" "(Landroid/view/View;)Landroid/widget/TabHost$TabSpec;" (view) (:public)
    (java-set-field "indicator" "Landroid/view/View;" view)
    (java-return this))
  (:method "setContent" "(I)Landroid/widget/TabHost$TabSpec;" (view-id) (:public)
    (let ((v (dex-invoke-virtual
               (dex-iget-object (java-field "this$0" "Landroid/widget/TabHost;") "Landroid/widget/TabHost;"
                 "tabContent" "Landroid/widget/FrameLayout;") "Landroid/widget/FrameLayout;" "findViewById"
               "(I)Landroid/view/View;" view-id)))
      (when (dex-if-eqz v)
        (dex-throw (java-new "Ljava/lang/RuntimeException;" "(Ljava/lang/String;)V"
                     (java-string "Could not create tab content because could not find view with id "
                       ("I" view-id)))))
      (dex-invoke-virtual v "Landroid/view/View;" "setVisibility" "(I)V"
        (dex-sget "Landroid/view/View;" "GONE" "I"))
      (java-set-field "content" "Landroid/widget/TabHost$ContentStrategy;"
        (java-new "Landroid/widget/TabHost$TabSpec$1;"
          "(Landroid/widget/TabHost$TabSpec;Landroid/view/View;)V" this v))
      (java-return this)))
  (:method "setContent" "(Landroid/widget/TabHost$TabContentFactory;)Landroid/widget/TabHost$TabSpec;"
      (content-factory) (:public)
    (java-set-field "content" "Landroid/widget/TabHost$ContentStrategy;"
      (java-new "Landroid/widget/TabHost$TabSpec$2;"
        "(Landroid/widget/TabHost$TabSpec;Landroid/widget/TabHost$TabContentFactory;)V" this content-factory))
    (java-return this))
  (:method "setContent" "(Landroid/content/Intent;)Landroid/widget/TabHost$TabSpec;" (intent) (:public)
    (let ((empty (java-new "Landroid/view/View;" "(Landroid/content/Context;)V"
                   (dex-invoke-virtual (java-field "this$0" "Landroid/widget/TabHost;")
                     "Landroid/widget/TabHost;" "getContext" "()Landroid/content/Context;"))))
      (java-set-field "content" "Landroid/widget/TabHost$ContentStrategy;"
        (java-new "Landroid/widget/TabHost$TabSpec$3;"
          "(Landroid/widget/TabHost$TabSpec;Landroid/view/View;)V" this empty))
      (java-return this)))
  (:method "getTag" "()Ljava/lang/String;" () (:public) (java-return (java-field "tag" "Ljava/lang/String;"))))
(java-class "Landroid/widget/TabHost$TabSpec$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/TabHost$ContentStrategy;")
    :source "android/widget/TabHost.java")
  (:field "this$0" "Landroid/widget/TabHost$TabSpec;" (:final :synthetic))
  (:field "val$v" "Landroid/view/View;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/TabHost$TabSpec;Landroid/view/View;)V" (%outer v) (:constructor)
    (java-set-field "this$0" "Landroid/widget/TabHost$TabSpec;" %outer)
    (java-set-field "val$v" "Landroid/view/View;" v)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentView" "()Landroid/view/View;" () (:public)
    (dex-invoke-virtual (java-field "val$v" "Landroid/view/View;") "Landroid/view/View;" "setVisibility"
      "(I)V" (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
    (java-return (java-field "val$v" "Landroid/view/View;")))
  (:method "tabClosed" "()V" () (:public)
    (dex-invoke-virtual (java-field "val$v" "Landroid/view/View;") "Landroid/view/View;" "setVisibility"
      "(I)V" (dex-sget "Landroid/view/View;" "GONE" "I"))))
(java-class "Landroid/widget/TabHost$TabSpec$2;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/TabHost$ContentStrategy;")
    :source "android/widget/TabHost.java")
  (:field "this$0" "Landroid/widget/TabHost$TabSpec;" (:final :synthetic))
  (:field "val$contentFactory" "Landroid/widget/TabHost$TabContentFactory;" (:final :synthetic))
  (:field "view" "Landroid/view/View;" (:private))
  (:method "<init>" "(Landroid/widget/TabHost$TabSpec;Landroid/widget/TabHost$TabContentFactory;)V"
      (%outer content-factory) (:constructor)
    (java-set-field "this$0" "Landroid/widget/TabHost$TabSpec;" %outer)
    (java-set-field "val$contentFactory" "Landroid/widget/TabHost$TabContentFactory;" content-factory)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentView" "()Landroid/view/View;" () (:public)
    (when (dex-if-eqz (java-field "view" "Landroid/view/View;"))
      (java-set-field "view" "Landroid/view/View;"
        (dex-invoke-interface (java-field "val$contentFactory" "Landroid/widget/TabHost$TabContentFactory;")
          "Landroid/widget/TabHost$TabContentFactory;" "createTabContent"
          "(Ljava/lang/String;)Landroid/view/View;"
          (dex-iget-object (java-field "this$0" "Landroid/widget/TabHost$TabSpec;")
            "Landroid/widget/TabHost$TabSpec;" "tag" "Ljava/lang/String;"))))
    (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;" "setVisibility" "(I)V"
      (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
    (java-return (java-field "view" "Landroid/view/View;")))
  (:method "tabClosed" "()V" () (:public)
    (when (dex-if-nez (java-field "view" "Landroid/view/View;"))
      (dex-invoke-virtual (java-field "view" "Landroid/view/View;") "Landroid/view/View;" "setVisibility"
        "(I)V" (dex-sget "Landroid/view/View;" "GONE" "I")))))
(java-class "Landroid/widget/TabHost$TabSpec$3;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/TabHost$ContentStrategy;")
    :source "android/widget/TabHost.java")
  (:field "this$0" "Landroid/widget/TabHost$TabSpec;" (:final :synthetic))
  (:field "val$empty" "Landroid/view/View;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/TabHost$TabSpec;Landroid/view/View;)V" (%outer empty) (:constructor)
    (java-set-field "this$0" "Landroid/widget/TabHost$TabSpec;" %outer)
    (java-set-field "val$empty" "Landroid/view/View;" empty)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "getContentView" "()Landroid/view/View;" () (:public)
    (dex-invoke-virtual (java-field "val$empty" "Landroid/view/View;") "Landroid/view/View;" "setVisibility"
      "(I)V" (dex-sget "Landroid/view/View;" "VISIBLE" "I"))
    (java-return (java-field "val$empty" "Landroid/view/View;")))
  (:method "tabClosed" "()V" () (:public)
    (dex-invoke-virtual (java-field "val$empty" "Landroid/view/View;") "Landroid/view/View;" "setVisibility"
      "(I)V" (dex-sget "Landroid/view/View;" "GONE" "I"))))
(java-class "Landroid/widget/TabHost$ContentStrategy;"
  (:super "Ljava/lang/Object;" :access (:private :static :abstract :interface)
    :source "android/widget/TabHost.java" :outer "Landroid/widget/TabHost;")
  (:method "getContentView" "()Landroid/view/View;" () (:public :abstract))
  (:method "tabClosed" "()V" () (:public :abstract)))
(java-class "Landroid/widget/TabHost$SavedState;"
  (:super "Landroid/view/View$BaseSavedState;" :access (:static) :source "android/widget/TabHost.java"
    :outer "Landroid/widget/TabHost;")
  (:field "currentTab" "Ljava/lang/String;" (:final))
  (:field "CREATOR" "Landroid/os/Parcelable$Creator;" (:public :static :final))
  (:method "<init>" "(Landroid/os/Parcelable;Ljava/lang/String;)V" (super-state current-tab) (:constructor)
    (dex-invoke-direct this "Landroid/view/View$BaseSavedState;" "<init>" "(Landroid/os/Parcelable;)V"
      super-state)
    (java-set-field "currentTab" "Ljava/lang/String;" current-tab))
  (:method "<init>" "(Landroid/os/Parcel;)V" (in) (:constructor)
    (dex-invoke-direct this "Landroid/view/View$BaseSavedState;" "<init>" "(Landroid/os/Parcel;)V" in)
    (java-set-field "currentTab" "Ljava/lang/String;"
      (dex-invoke-virtual in "Landroid/os/Parcel;" "readString" "()Ljava/lang/String;")))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (out flags) (:public)
    (dex-invoke-super this "Landroid/view/View$BaseSavedState;" "writeToParcel" "(Landroid/os/Parcel;I)V" out
      flags)
    (dex-invoke-virtual out "Landroid/os/Parcel;" "writeString" "(Ljava/lang/String;)V"
      (java-field "currentTab" "Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "CREATOR" "Landroid/os/Parcelable$Creator;"
      (java-new "Landroid/widget/TabHost$SavedState$1;" "()V"))))
(java-class "Landroid/widget/TabHost$SavedState$1;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable$Creator;")
    :source "android/widget/TabHost.java")
  (:method "<init>" "()V" () (:constructor) (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "createFromParcel" "(Landroid/os/Parcel;)Landroid/widget/TabHost$SavedState;" (in) (:public)
    (java-return (java-new "Landroid/widget/TabHost$SavedState;" "(Landroid/os/Parcel;)V" in)))
  (:method "newArray" "(I)[Landroid/widget/TabHost$SavedState;" (size) (:public)
    (java-return (dex-new-array "[Landroid/widget/TabHost$SavedState;" size))))
(java-class "Landroid/widget/TabWidget;"
  (:super "Landroid/widget/LinearLayout;" :access (:public) :source "android/widget/TabWidget.java")
  (:field "selectedTab" "I" (:private))
  (:field "stripEnabled" "Z" (:private))
  (:field "leftStrip" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "rightStrip" "Landroid/graphics/drawable/Drawable;" (:private))
  (:field "selectionChangedListener" "Landroid/widget/TabWidget$OnTabSelectionChanged;")
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/LinearLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "selectedTab" "I" -1)
    (java-set-field "stripEnabled" "Z" 1)
    (dex-invoke-virtual this :self "setOrientation" "(I)V"
      (dex-sget "Landroid/widget/LinearLayout;" "HORIZONTAL" "I")))
  (:method "getChildTabViewAt" "(I)Landroid/view/View;" (index) (:public)
    (java-return (dex-invoke-virtual this :self "getChildAt" "(I)Landroid/view/View;" index)))
  (:method "getTabCount" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getChildCount" "()I")))
  (:method "setDividerDrawable" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public)
    (dex-invoke-super this "Landroid/widget/LinearLayout;" "setDividerDrawable"
      "(Landroid/graphics/drawable/Drawable;)V" drawable))
  (:method "setDividerDrawable" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setDividerDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "setLeftStripDrawable" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public)
    (java-set-field "leftStrip" "Landroid/graphics/drawable/Drawable;" drawable)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setLeftStripDrawable" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setLeftStripDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "getLeftStripDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "leftStrip" "Landroid/graphics/drawable/Drawable;")))
  (:method "setRightStripDrawable" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public)
    (java-set-field "rightStrip" "Landroid/graphics/drawable/Drawable;" drawable)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setRightStripDrawable" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setRightStripDrawable" "(Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res-id)))
  (:method "getRightStripDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "rightStrip" "Landroid/graphics/drawable/Drawable;")))
  (:method "setStripEnabled" "(Z)V" (strip-enabled) (:public)
    (java-set-field "stripEnabled" "Z" strip-enabled)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "isStripEnabled" "()Z" () (:public) (java-return (java-field "stripEnabled" "Z")))
  (:method "setCurrentTab" "(I)V" (index) (:public)
    (when (or
            (or (dex-if-ltz index) (dex-if-ge index (dex-invoke-virtual this :self "getTabCount" "()I")))
            (dex-if-eq index (java-field "selectedTab" "I")))
      (java-return))
    (when (and
            (dex-if-gez (java-field "selectedTab" "I"))
            (dex-if-lt (java-field "selectedTab" "I") (dex-invoke-virtual this :self "getTabCount" "()I")))
      (dex-invoke-virtual
        (dex-invoke-virtual this :self "getChildTabViewAt" "(I)Landroid/view/View;"
          (java-field "selectedTab" "I")) "Landroid/view/View;" "setSelected" "(Z)V" 0))
    (java-set-field "selectedTab" "I" index)
    (dex-invoke-virtual (dex-invoke-virtual this :self "getChildTabViewAt" "(I)Landroid/view/View;" index)
      "Landroid/view/View;" "setSelected" "(Z)V" 1))
  (:method "focusCurrentTab" "(I)V" (index) (:public)
    (dex-invoke-virtual this :self "setCurrentTab" "(I)V" index)
    (let ((v (dex-invoke-virtual this :self "getChildTabViewAt" "(I)Landroid/view/View;" index)))
      (when (dex-if-nez v) (dex-invoke-virtual v "Landroid/view/View;" "requestFocus" "()Z"))))
  (:method "setEnabled" "(Z)V" (enabled) (:public)
    (dex-invoke-super this "Landroid/widget/LinearLayout;" "setEnabled" "(Z)V" enabled)
    (let* ((i 0))
      (java-loop ((dex-if-lt i (dex-invoke-virtual this :self "getTabCount" "()I"))
                  (setq i (dex-add-int i 1)))
        (dex-invoke-virtual (dex-invoke-virtual this :self "getChildTabViewAt" "(I)Landroid/view/View;" i)
          "Landroid/view/View;" "setEnabled" "(Z)V" enabled))))
  (:method "onViewAdded" "(Landroid/view/View;)V" (child) (:protected)
    (dex-invoke-super this "Landroid/widget/LinearLayout;" "onViewAdded" "(Landroid/view/View;)V" child)
    (dex-invoke-virtual child "Landroid/view/View;" "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual child "Landroid/view/View;" "setClickable" "(Z)V" 1)
    (dex-invoke-virtual child "Landroid/view/View;" "setOnClickListener"
      "(Landroid/view/View$OnClickListener;)V"
      (dex-invoke-custom "Landroid/view/View$OnClickListener;" "onClick" "(Landroid/view/View;)V"
        (:invoke-direct :self "lambda$onViewAdded$0" "(Landroid/view/View;)V") this)))
  (:method "removeAllViews" "()V" () (:public)
    (dex-invoke-super this "Landroid/widget/LinearLayout;" "removeAllViews" "()V")
    (java-set-field "selectedTab" "I" -1))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "lambda$onViewAdded$0" "(Landroid/view/View;)V" (v) (:private :synthetic)
    (when (dex-if-nez (java-field "selectionChangedListener"
                        "Landroid/widget/TabWidget$OnTabSelectionChanged;"))
      (dex-invoke-interface
        (java-field "selectionChangedListener" "Landroid/widget/TabWidget$OnTabSelectionChanged;")
        "Landroid/widget/TabWidget$OnTabSelectionChanged;" "onTabSelectionChanged" "(IZ)V"
        (dex-invoke-virtual this :self "indexOfChild" "(Landroid/view/View;)I" v) 1))))
(java-class "Landroid/widget/TabWidget$OnTabSelectionChanged;"
  (:super "Ljava/lang/Object;" :access (:static :abstract :interface) :source "android/widget/TabWidget.java"
    :outer "Landroid/widget/TabWidget;")
  (:method "onTabSelectionChanged" "(IZ)V" (tab-index clicked) (:public :abstract)))
(java-class "Landroid/widget/TextView;"
  (:super "Landroid/view/View;" :access (:public) :source "android/widget/TextView.java")
  (:field "AUTO_SIZE_TEXT_TYPE_NONE" "I" (:public :static :final) 0)
  (:field "AUTO_SIZE_TEXT_TYPE_UNIFORM" "I" (:public :static :final) 1)
  (:field "NO_FILTERS" "[Landroid/text/InputFilter;" (:private :static :final))
  (:field "APPEARANCE_ATTRS" "[I" (:private :static :final))
  (:field "text" "Ljava/lang/CharSequence;" (:private))
  (:field "hint" "Ljava/lang/CharSequence;" (:private))
  (:field "paint" "Landroid/text/TextPaint;" (:private :final))
  (:field "layout" "Landroid/text/Layout;" (:private))
  (:field "textColors" "Landroid/content/res/ColorStateList;" (:private))
  (:field "hintColors" "Landroid/content/res/ColorStateList;" (:private))
  (:field "linkColors" "Landroid/content/res/ColorStateList;" (:private))
  (:field "gravity" "I" (:private))
  (:field "maxLines" "I" (:private))
  (:field "minLines" "I" (:private))
  (:field "maxWidth" "I" (:private))
  (:field "singleLine" "Z" (:private))
  (:field "allCaps" "Z" (:private))
  (:field "includePad" "Z" (:private))
  (:field "linksClickable" "Z" (:private))
  (:field "horizontallyScrolling" "Z" (:private))
  (:field "ellipsize" "Landroid/text/TextUtils$TruncateAt;" (:private))
  (:field "spacingAdd" "F" (:private))
  (:field "spacingMult" "F" (:private))
  (:field "breakStrategy" "I" (:private))
  (:field "hyphenationFrequency" "I" (:private))
  (:field "justificationMode" "I" (:private))
  (:field "highlightColor" "I" (:private))
  (:field "filters" "[Landroid/text/InputFilter;" (:private))
  (:field "transformation" "Landroid/text/method/TransformationMethod;" (:private))
  (:field "keyListener" "Landroid/text/method/KeyListener;" (:private))
  (:field "inputType" "I" (:private))
  (:field "imeOptions" "I" (:private))
  (:field "editorActionListener" "Landroid/widget/TextView$OnEditorActionListener;" (:private))
  (:field "listeners" "Ljava/util/ArrayList;" (:private))
  (:field "editableFactory" "Landroid/text/Editable$Factory;" (:private))
  (:field "spannableFactory" "Landroid/text/Spannable$Factory;" (:private))
  (:field "compound" "[Landroid/graphics/drawable/Drawable;" (:private :final))
  (:field "drawablePadding" "I" (:private))
  (:field "compoundTint" "Landroid/content/res/ColorStateList;" (:private))
  (:field "compoundTintMode" "Landroid/graphics/PorterDuff$Mode;" (:private))
  (:field "autoSizeType" "I" (:private))
  (:field "autoSizeGranularity" "I" (:private))
  (:field "autoSizes" "[I" (:private))
  (:field "textLocale" "Ljava/util/Locale;" (:private))
  (:field "selectionCallback" "Landroid/view/ActionMode$Callback;" (:private))
  (:field "textClassifier" "Landroid/view/textclassifier/TextClassifier;" (:private))
  (:field "fontVariation" "Ljava/lang/String;" (:private))
  (:field "stateListAnimator" "Landroid/animation/StateListAnimator;" (:private))
  (:field "batchDepth" "I" (:private))
  (:field "TEXT_VIEW_STYLE" "I" (:private :static :final) 16842884)
  (:field "TEXT_ATTRS" "[I" (:private :static :final))
  (:field "showSoftInputOnFocus" "Z" (:private))
  (:field "imeActionLabel" "Ljava/lang/CharSequence;" (:private))
  (:field "imeActionId" "I" (:private))
  (:field "privateImeOptions" "Ljava/lang/String;" (:private))
  (:field "selectAllOnFocus" "Z" (:private))
  (:field "movementMethod" "Landroid/text/method/MovementMethod;" (:private))
  (:field "minWidth" "I" (:private))
  (:field "minHeight" "I" (:private))
  (:field "minEms" "I" (:private))
  (:field "maxEms" "I" (:private))
  (:field "maxHeight" "I" (:private))
  (:field "marqueeRepeatLimit" "I" (:private))
  (:field "cursorDrawable" "Landroid/graphics/drawable/Drawable;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>" "(Landroid/content/Context;)V" context)
    (java-set-field "text" "Ljava/lang/CharSequence;" (dex-const-string ""))
    (java-set-field "paint" "Landroid/text/TextPaint;"
      (java-new "Landroid/text/TextPaint;" "(I)V" (dex-sget "Landroid/graphics/Paint;" "ANTI_ALIAS_FLAG" "I")))
    (java-set-field "textColors" "Landroid/content/res/ColorStateList;"
      (dex-invoke-static "Landroid/content/res/ColorStateList;" "valueOf"
        "(I)Landroid/content/res/ColorStateList;" -16777216))
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
        (dex-sget "Landroid/view/Gravity;" "START" "I")))
    (java-set-field "maxLines" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "includePad" "Z" 1)
    (java-set-field "linksClickable" "Z" 1)
    (java-set-field "spacingMult" "F" (dex-int-to-float 1))
    (java-set-field "highlightColor" "I" 1714664933)
    (java-set-field "filters" "[Landroid/text/InputFilter;"
      (dex-sget-object :self "NO_FILTERS" "[Landroid/text/InputFilter;"))
    (java-set-field "inputType" "I" (dex-sget "Landroid/text/InputType;" "TYPE_NULL" "I"))
    (java-set-field "imeOptions" "I" (dex-sget "Landroid/view/inputmethod/EditorInfo;" "IME_NULL" "I"))
    (java-set-field "editableFactory" "Landroid/text/Editable$Factory;"
      (dex-invoke-static "Landroid/text/Editable$Factory;" "getInstance" "()Landroid/text/Editable$Factory;"))
    (java-set-field "spannableFactory" "Landroid/text/Spannable$Factory;"
      (dex-invoke-static "Landroid/text/Spannable$Factory;" "getInstance" "()Landroid/text/Spannable$Factory;"))
    (java-set-field "compound" "[Landroid/graphics/drawable/Drawable;"
      (dex-new-array "[Landroid/graphics/drawable/Drawable;" 4))
    (java-set-field "autoSizeType" "I" (dex-sget :self "AUTO_SIZE_TEXT_TYPE_NONE" "I"))
    (java-set-field "autoSizeGranularity" "I" -1)
    (java-set-field "autoSizes" "[I" (dex-new-array "[I" 0))
    (java-set-field "showSoftInputOnFocus" "Z" 1)
    (java-set-field "maxEms" "I" -1)
    (java-set-field "maxHeight" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "marqueeRepeatLimit" "I" 3)
    (dex-invoke-direct this :self "defaults" "(Landroid/content/Context;)V" context))
  (:method "defaults" "(Landroid/content/Context;)V" (context) (:private)
    (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
      "setTextSize" "(F)V" (dex-mul-float (dex-int-to-float 14)
                             (dex-iget
                               (dex-invoke-virtual
                                 (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
                                   "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;"
                                 "getDisplayMetrics" "()Landroid/util/DisplayMetrics;")
                               "Landroid/util/DisplayMetrics;" "scaledDensity" "F")))
    (let* ((%object-1 (java-field "paint" "Landroid/text/TextPaint;")))
      (dex-iput %object-1 "Landroid/text/TextPaint;" "density" "F"
        (dex-iget
          (dex-invoke-virtual
            (dex-invoke-virtual context "Landroid/content/Context;" "getResources"
              "()Landroid/content/res/Resources;") "Landroid/content/res/Resources;" "getDisplayMetrics"
            "()Landroid/util/DisplayMetrics;") "Landroid/util/DisplayMetrics;" "density" "F"))))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs (dex-sget :self "TEXT_VIEW_STYLE" "I")))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/View;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "text" "Ljava/lang/CharSequence;" (dex-const-string ""))
    (java-set-field "paint" "Landroid/text/TextPaint;"
      (java-new "Landroid/text/TextPaint;" "(I)V" (dex-sget "Landroid/graphics/Paint;" "ANTI_ALIAS_FLAG" "I")))
    (java-set-field "textColors" "Landroid/content/res/ColorStateList;"
      (dex-invoke-static "Landroid/content/res/ColorStateList;" "valueOf"
        "(I)Landroid/content/res/ColorStateList;" -16777216))
    (java-set-field "gravity" "I"
      (dex-or-int (dex-sget "Landroid/view/Gravity;" "TOP" "I")
        (dex-sget "Landroid/view/Gravity;" "START" "I")))
    (java-set-field "maxLines" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "includePad" "Z" 1)
    (java-set-field "linksClickable" "Z" 1)
    (java-set-field "spacingMult" "F" (dex-int-to-float 1))
    (java-set-field "highlightColor" "I" 1714664933)
    (java-set-field "filters" "[Landroid/text/InputFilter;"
      (dex-sget-object :self "NO_FILTERS" "[Landroid/text/InputFilter;"))
    (java-set-field "inputType" "I" (dex-sget "Landroid/text/InputType;" "TYPE_NULL" "I"))
    (java-set-field "imeOptions" "I" (dex-sget "Landroid/view/inputmethod/EditorInfo;" "IME_NULL" "I"))
    (java-set-field "editableFactory" "Landroid/text/Editable$Factory;"
      (dex-invoke-static "Landroid/text/Editable$Factory;" "getInstance" "()Landroid/text/Editable$Factory;"))
    (java-set-field "spannableFactory" "Landroid/text/Spannable$Factory;"
      (dex-invoke-static "Landroid/text/Spannable$Factory;" "getInstance" "()Landroid/text/Spannable$Factory;"))
    (java-set-field "compound" "[Landroid/graphics/drawable/Drawable;"
      (dex-new-array "[Landroid/graphics/drawable/Drawable;" 4))
    (java-set-field "autoSizeType" "I" (dex-sget :self "AUTO_SIZE_TEXT_TYPE_NONE" "I"))
    (java-set-field "autoSizeGranularity" "I" -1)
    (java-set-field "autoSizes" "[I" (dex-new-array "[I" 0))
    (java-set-field "showSoftInputOnFocus" "Z" 1)
    (java-set-field "maxEms" "I" -1)
    (java-set-field "maxHeight" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (java-set-field "marqueeRepeatLimit" "I" 3)
    (dex-invoke-direct this :self "defaults" "(Landroid/content/Context;)V" context)
    (when (dex-if-nez attrs)
      (dex-invoke-direct this :self "attributes" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
        context attrs def-style-attr def-style-res)))
  (:method "attributes" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:private)
    (let ((a (dex-invoke-virtual context "Landroid/content/Context;" "obtainStyledAttributes"
               "(Landroid/util/AttributeSet;[III)Landroid/content/res/TypedArray;" attrs
               (dex-sget-object :self "TEXT_ATTRS" "[I") def-style-attr def-style-res)))
      (dex-try
        (let ((appearance (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getResourceId" "(II)I" 0 0)))
          (when (dex-if-nez appearance)
            (dex-invoke-virtual this :self "setTextAppearance" "(Landroid/content/Context;I)V" context
              appearance))
          (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 3))
            (dex-invoke-direct this :self "setRawTextSize" "(F)V"
              (dex-int-to-float (dex-invoke-virtual a "Landroid/content/res/TypedArray;"
                                  "getDimensionPixelSize" "(II)I" 3
                                  (dex-float-to-int (dex-invoke-virtual this :self "getTextSize" "()F"))))))
          (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 4))
            (let ((c (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getColorStateList"
                       "(I)Landroid/content/res/ColorStateList;" 4)))
              (when (dex-if-nez c)
                (dex-invoke-virtual this :self "setTextColor" "(Landroid/content/res/ColorStateList;)V" c))))
          (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 2))
            (dex-invoke-virtual this :self "setHint" "(Ljava/lang/CharSequence;)V"
              (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getText" "(I)Ljava/lang/CharSequence;"
                2)))
          (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 1))
            (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
              (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getText" "(I)Ljava/lang/CharSequence;"
                1))))
        (:finally (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "recycle" "()V")))))
  (:method "setText" "(Ljava/lang/CharSequence;)V" (text) (:public)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V"
      text (dex-sget-object "Landroid/widget/TextView$BufferType;" "NORMAL"
             "Landroid/widget/TextView$BufferType;")))
  (:method "setTextKeepState" "(Ljava/lang/CharSequence;)V" (text) (:public :final)
    (dex-invoke-virtual this :self "setTextKeepState"
      "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" text
      (dex-sget-object "Landroid/widget/TextView$BufferType;" "NORMAL" "Landroid/widget/TextView$BufferType;")))
  (:method "setTextKeepState" "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" (text type)
      (:public :final)
    :form
    (let ((s 0))
      (block method
        (let ((start (dex-invoke-virtual this :self "getSelectionStart" "()I")))
          (let ((end (dex-invoke-virtual this :self "getSelectionEnd" "()I")))
            (dex-invoke-virtual this :self "setText"
              "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" text type)
            (when (and
                    (or (dex-if-gez start) (dex-if-gez end))
                    (java-instance s "Landroid/text/Spannable;" (java-field "text" "Ljava/lang/CharSequence;")))
              (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;II)V" s
                (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                  (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" start
                    (dex-invoke-interface s "Landroid/text/Spannable;" "length" "()I")))
                (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                  (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" end
                    (dex-invoke-interface s "Landroid/text/Spannable;" "length" "()I"))))))))))
  (:method "setShowSoftInputOnFocus" "(Z)V" (show) (:public :final)
    (java-set-field "showSoftInputOnFocus" "Z" show))
  (:method "getShowSoftInputOnFocus" "()Z" () (:public :final)
    (java-return (java-field "showSoftInputOnFocus" "Z")))
  (:method "setText" "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V" (text type) (:public)
    :form
    (let ((e-2 0))
      (block method
        (when (dex-if-eqz text) (setq text (dex-const-string "")))
        (java-for-each (f "[Landroid/text/InputFilter;" (java-field "filters" "[Landroid/text/InputFilter;"))
          (let ((out (dex-invoke-interface f "Landroid/text/InputFilter;" "filter"
                       "(Ljava/lang/CharSequence;IILandroid/text/Spanned;II)Ljava/lang/CharSequence;" text 0
                       (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I")
                       (java-new "Landroid/text/SpannableStringBuilder;" "()V") 0 0)))
            (when (dex-if-nez out) (setq text out))))
        (let ((old (java-field "text" "Ljava/lang/CharSequence;")))
          (let ((old-length (dex-invoke-interface old "Ljava/lang/CharSequence;" "length" "()I")))
            (dex-invoke-direct this :self "sendBeforeTextChanged" "(Ljava/lang/CharSequence;III)V" old 0
              old-length (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I"))
            (if (or
                  (or
                    (dex-if-eq type (dex-sget-object "Landroid/widget/TextView$BufferType;" "EDITABLE"
                                      "Landroid/widget/TextView$BufferType;"))
                    (dex-if-nez (dex-invoke-virtual this :self "getDefaultEditable" "()Z")))
                  (dex-if-nez (java-field "keyListener" "Landroid/text/method/KeyListener;")))
              (let ((e (dex-invoke-virtual (java-field "editableFactory" "Landroid/text/Editable$Factory;")
                         "Landroid/text/Editable$Factory;" "newEditable"
                         "(Ljava/lang/CharSequence;)Landroid/text/Editable;" text)))
                (dex-invoke-interface e "Landroid/text/Editable;" "setFilters"
                  "([Landroid/text/InputFilter;)V" (java-field "filters" "[Landroid/text/InputFilter;"))
                (dex-invoke-interface e "Landroid/text/Editable;" "setSpan" "(Ljava/lang/Object;III)V"
                  (java-new "Landroid/widget/TextView$ChangeWatcher;" "(Landroid/widget/TextView;)V" this) 0
                  (dex-invoke-interface e "Landroid/text/Editable;" "length" "()I")
                  (dex-or-int (dex-sget "Landroid/text/Spanned;" "SPAN_INCLUSIVE_INCLUSIVE" "I")
                    (dex-shl-int 100 (dex-sget "Landroid/text/Spanned;" "SPAN_PRIORITY_SHIFT" "I"))))
                (setq text e))
              (when (dex-if-eq type (dex-sget-object "Landroid/widget/TextView$BufferType;" "SPANNABLE"
                                      "Landroid/widget/TextView$BufferType;"))
                (setq text (dex-invoke-virtual
                             (java-field "spannableFactory" "Landroid/text/Spannable$Factory;")
                             "Landroid/text/Spannable$Factory;" "newSpannable"
                             "(Ljava/lang/CharSequence;)Landroid/text/Spannable;" text))))
            (java-set-field "text" "Ljava/lang/CharSequence;" text)
            (dex-invoke-direct this :self "textChanged" "()V")
            (dex-invoke-direct this :self "sendOnTextChanged" "(Ljava/lang/CharSequence;III)V" text 0
              old-length (dex-invoke-interface text "Ljava/lang/CharSequence;" "length" "()I"))
            (dex-invoke-direct this :self "sendAfterTextChanged" "(Landroid/text/Editable;)V"
              (if (java-instance e-2 "Landroid/text/Editable;" text) e-2 0)))))))
  (:method "setText" "([CII)V" (text start len) (:public :final)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
      (java-new "Ljava/lang/String;" "([CII)V" text start len)))
  (:method "setText" "(I)V" (resid) (:public :final)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" resid)))
  (:method "setText" "(ILandroid/widget/TextView$BufferType;)V" (resid type) (:public :final)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;Landroid/widget/TextView$BufferType;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" resid) type))
  (:method "getText" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "length" "()I" () (:public)
    (java-return (dex-invoke-interface (java-field "text" "Ljava/lang/CharSequence;")
                   "Ljava/lang/CharSequence;" "length" "()I")))
  (:method "getEditableText" "()Landroid/text/Editable;" () (:public)
    :form
    (let ((e 0))
      (block method
        (java-return (if (java-instance e "Landroid/text/Editable;"
                           (java-field "text" "Ljava/lang/CharSequence;"))
                       e
                       0)))))
  (:method "getDefaultEditable" "()Z" () (:protected) (java-return 0))
  (:method "setEditableFactory" "(Landroid/text/Editable$Factory;)V" (factory) (:public :final)
    (java-set-field "editableFactory" "Landroid/text/Editable$Factory;" factory)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
      (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "setSpannableFactory" "(Landroid/text/Spannable$Factory;)V" (factory) (:public :final)
    (java-set-field "spannableFactory" "Landroid/text/Spannable$Factory;" factory)
    (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
      (java-field "text" "Ljava/lang/CharSequence;")))
  (:method "textChanged" "()V" () (:private)
    (java-set-field "layout" "Landroid/text/Layout;" 0)
    (dex-invoke-virtual this :self "requestLayout" "()V")
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setTextAlignment" "(I)V" (text-alignment) (:public)
    (dex-invoke-super this "Landroid/view/View;" "setTextAlignment" "(I)V" text-alignment)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setHint" "(Ljava/lang/CharSequence;)V" (hint) (:public :final)
    (java-set-field "hint" "Ljava/lang/CharSequence;" hint)
    (when (dex-if-eqz (dex-invoke-interface (java-field "text" "Ljava/lang/CharSequence;")
                        "Ljava/lang/CharSequence;" "length" "()I"))
      (dex-invoke-direct this :self "textChanged" "()V")))
  (:method "setHint" "(I)V" (resid) (:public :final)
    (dex-invoke-virtual this :self "setHint" "(Ljava/lang/CharSequence;)V"
      (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
        "Landroid/content/Context;" "getText" "(I)Ljava/lang/CharSequence;" resid)))
  (:method "getHint" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "hint" "Ljava/lang/CharSequence;")))
  (:method "addTextChangedListener" "(Landroid/text/TextWatcher;)V" (watcher) (:public)
    (when (dex-if-eqz (java-field "listeners" "Ljava/util/ArrayList;"))
      (java-set-field "listeners" "Ljava/util/ArrayList;" (java-new "Ljava/util/ArrayList;" "()V")))
    (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "add"
      "(Ljava/lang/Object;)Z" watcher))
  (:method "removeTextChangedListener" "(Landroid/text/TextWatcher;)V" (watcher) (:public)
    (when (dex-if-nez (java-field "listeners" "Ljava/util/ArrayList;"))
      (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;") "Ljava/util/ArrayList;" "remove"
        "(Ljava/lang/Object;)Z" watcher)))
  (:method "watchers" "()[Landroid/text/TextWatcher;" () (:private)
    (java-return (if (dex-if-eqz (java-field "listeners" "Ljava/util/ArrayList;"))
                   (dex-new-array "[Landroid/text/TextWatcher;" 0)
                   (dex-check-cast "[Landroid/text/TextWatcher;"
                     (dex-invoke-virtual (java-field "listeners" "Ljava/util/ArrayList;")
                       "Ljava/util/ArrayList;" "toArray" "([Ljava/lang/Object;)[Ljava/lang/Object;"
                       (dex-new-array "[Landroid/text/TextWatcher;" 0))))))
  (:method "sendBeforeTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before after) (:private)
    (java-for-each (w "[Landroid/text/TextWatcher;"
                     (dex-invoke-direct this :self "watchers" "()[Landroid/text/TextWatcher;"))
      (dex-invoke-interface w "Landroid/text/TextWatcher;" "beforeTextChanged"
        "(Ljava/lang/CharSequence;III)V" s start before after)))
  (:method "sendOnTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before after) (:private)
    (dex-invoke-virtual this :self "onTextChanged" "(Ljava/lang/CharSequence;III)V" s start before after)
    (java-for-each (w "[Landroid/text/TextWatcher;"
                     (dex-invoke-direct this :self "watchers" "()[Landroid/text/TextWatcher;"))
      (dex-invoke-interface w "Landroid/text/TextWatcher;" "onTextChanged" "(Ljava/lang/CharSequence;III)V" s
        start before after)))
  (:method "sendAfterTextChanged" "(Landroid/text/Editable;)V" (s) (:private)
    (when (dex-if-nez s)
      (java-for-each (w "[Landroid/text/TextWatcher;"
                       (dex-invoke-direct this :self "watchers" "()[Landroid/text/TextWatcher;"))
        (dex-invoke-interface w "Landroid/text/TextWatcher;" "afterTextChanged" "(Landroid/text/Editable;)V" s))))
  (:method "onTextChanged" "(Ljava/lang/CharSequence;III)V" (text start length-before length-after)
      (:protected))
  (:method "beginBatchEdit" "()V" () (:public)
    (java-set-field "batchDepth" "I" (dex-add-int (java-field "batchDepth" "I") 1)))
  (:method "endBatchEdit" "()V" () (:public)
    (when (dex-if-gtz (java-field "batchDepth" "I"))
      (java-set-field "batchDepth" "I" (dex-sub-int (java-field "batchDepth" "I") 1))))
  (:method "getSelectionStart" "()I" () (:public)
    (java-return (dex-invoke-static "Landroid/text/Selection;" "getSelectionStart"
                   "(Ljava/lang/CharSequence;)I" (java-field "text" "Ljava/lang/CharSequence;"))))
  (:method "getSelectionEnd" "()I" () (:public)
    (java-return (dex-invoke-static "Landroid/text/Selection;" "getSelectionEnd" "(Ljava/lang/CharSequence;)I"
                   (java-field "text" "Ljava/lang/CharSequence;"))))
  (:method "hasSelection" "()Z" () (:public)
    (let ((s (dex-invoke-virtual this :self "getSelectionStart" "()I")))
      (let ((e (dex-invoke-virtual this :self "getSelectionEnd" "()I")))
        (java-return (b2i (and (dex-if-gez s) (dex-if-ne s e)))))))
  (:method "onTextContextMenuItem" "(I)Z" (id) (:public)
    :form
    (let ((s 0))
      (block method
        (when (and
                (dex-if-eq id 16908319)
                (java-instance s "Landroid/text/Spannable;" (java-field "text" "Ljava/lang/CharSequence;")))
          (progn
            (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;II)V" s 0
              (dex-invoke-interface s "Landroid/text/Spannable;" "length" "()I"))
            (java-return 1)))
        (java-return 0))))
  (:method "setCustomSelectionActionModeCallback" "(Landroid/view/ActionMode$Callback;)V"
      (action-mode-callback) (:public)
    (java-set-field "selectionCallback" "Landroid/view/ActionMode$Callback;" action-mode-callback))
  (:method "getCustomSelectionActionModeCallback" "()Landroid/view/ActionMode$Callback;" () (:public)
    (java-return (java-field "selectionCallback" "Landroid/view/ActionMode$Callback;")))
  (:method "setHighlightColor" "(I)V" (color) (:public)
    (java-set-field "highlightColor" "I" color)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getHighlightColor" "()I" () (:public) (java-return (java-field "highlightColor" "I")))
  (:method "setTextClassifier" "(Landroid/view/textclassifier/TextClassifier;)V" (text-classifier) (:public)
    (java-set-field "textClassifier" "Landroid/view/textclassifier/TextClassifier;" text-classifier))
  (:method "getTextClassifier" "()Landroid/view/textclassifier/TextClassifier;" () (:public)
    (java-return (if (dex-if-nez (java-field "textClassifier" "Landroid/view/textclassifier/TextClassifier;"))
                   (java-field "textClassifier" "Landroid/view/textclassifier/TextClassifier;")
                   (dex-sget-object "Landroid/view/textclassifier/TextClassifier;" "NO_OP"
                     "Landroid/view/textclassifier/TextClassifier;"))))
  (:method "setInputType" "(I)V" (type) (:public)
    (java-set-field "inputType" "I" type)
    (let ((multi-line (b2i (dex-if-eq
                             (dex-and-int type (dex-or-int
                                                 (dex-sget "Landroid/text/InputType;" "TYPE_MASK_CLASS" "I")
                                                 (dex-sget "Landroid/text/InputType;"
                                                   "TYPE_TEXT_FLAG_MULTI_LINE" "I")))
                             (dex-or-int (dex-sget "Landroid/text/InputType;" "TYPE_CLASS_TEXT" "I")
                               (dex-sget "Landroid/text/InputType;" "TYPE_TEXT_FLAG_MULTI_LINE" "I"))))))
      (when (dex-if-eq (dex-and-int type (dex-sget "Landroid/text/InputType;" "TYPE_MASK_CLASS" "I"))
              (dex-sget "Landroid/text/InputType;" "TYPE_CLASS_TEXT" "I"))
        (java-set-field "singleLine" "Z" (b2i (not (dex-if-nez multi-line)))))
      (dex-invoke-direct this :self "textChanged" "()V")))
  (:method "setRawInputType" "(I)V" (type) (:public) (java-set-field "inputType" "I" type))
  (:method "getInputType" "()I" () (:public) (java-return (java-field "inputType" "I")))
  (:method "setImeOptions" "(I)V" (ime-options) (:public) (java-set-field "imeOptions" "I" ime-options))
  (:method "getImeOptions" "()I" () (:public) (java-return (java-field "imeOptions" "I")))
  (:method "setImeActionLabel" "(Ljava/lang/CharSequence;I)V" (label action-id) (:public)
    (java-set-field "imeActionLabel" "Ljava/lang/CharSequence;" label)
    (java-set-field "imeActionId" "I" action-id))
  (:method "getImeActionLabel" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "imeActionLabel" "Ljava/lang/CharSequence;")))
  (:method "getImeActionId" "()I" () (:public) (java-return (java-field "imeActionId" "I")))
  (:method "setPrivateImeOptions" "(Ljava/lang/String;)V" (type) (:public)
    (java-set-field "privateImeOptions" "Ljava/lang/String;" type))
  (:method "getPrivateImeOptions" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "privateImeOptions" "Ljava/lang/String;")))
  (:method "setSelectAllOnFocus" "(Z)V" (select-all-on-focus) (:public)
    (java-set-field "selectAllOnFocus" "Z" select-all-on-focus))
  (:method "onFocusChanged" "(ZILandroid/graphics/Rect;)V" (focused direction previously-focused-rect)
      (:protected)
    :form
    (let ((s 0))
      (block method
        (dex-invoke-super this "Landroid/view/View;" "onFocusChanged" "(ZILandroid/graphics/Rect;)V" focused
          direction previously-focused-rect)
        (when (and
                (and (dex-if-nez focused) (dex-if-nez (java-field "selectAllOnFocus" "Z")))
                (java-instance s "Landroid/text/Spannable;" (java-field "text" "Ljava/lang/CharSequence;")))
          (dex-invoke-static "Landroid/text/Selection;" "setSelection" "(Landroid/text/Spannable;II)V" s 0
            (dex-invoke-interface s "Landroid/text/Spannable;" "length" "()I"))))))
  (:method "setOnEditorActionListener" "(Landroid/widget/TextView$OnEditorActionListener;)V" (l) (:public)
    (java-set-field "editorActionListener" "Landroid/widget/TextView$OnEditorActionListener;" l))
  (:method "onEditorAction" "(I)V" (action-code) (:public)
    (when (and
            (dex-if-nez (java-field "editorActionListener" "Landroid/widget/TextView$OnEditorActionListener;"))
            (dex-if-nez (dex-invoke-interface
                          (java-field "editorActionListener"
                            "Landroid/widget/TextView$OnEditorActionListener;")
                          "Landroid/widget/TextView$OnEditorActionListener;" "onEditorAction"
                          "(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z" this action-code 0)))
      (java-return))
    (if (dex-if-eq action-code (dex-sget "Landroid/view/inputmethod/EditorInfo;" "IME_ACTION_NEXT" "I"))
      (let ((v (dex-invoke-virtual this :self "focusSearch" "(I)Landroid/view/View;"
                 (dex-sget "Landroid/view/View;" "FOCUS_FORWARD" "I"))))
        (when (dex-if-nez v)
          (dex-invoke-virtual v "Landroid/view/View;" "requestFocus" "(I)Z"
            (dex-sget "Landroid/view/View;" "FOCUS_FORWARD" "I"))))
      (when (dex-if-eq action-code (dex-sget "Landroid/view/inputmethod/EditorInfo;" "IME_ACTION_DONE" "I"))
        (dex-invoke-virtual this :self "clearFocus" "()V"))))
  (:method "setKeyListener" "(Landroid/text/method/KeyListener;)V" (input) (:public)
    (java-set-field "keyListener" "Landroid/text/method/KeyListener;" input)
    (when (and
            (dex-if-nez input)
            (not (dex-if-nez (dex-instance-of (java-field "text" "Ljava/lang/CharSequence;")
                               "Landroid/text/Editable;"))))
      (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V"
        (java-field "text" "Ljava/lang/CharSequence;")))
    (java-set-field "inputType" "I"
      (if (dex-if-nez input)
        (dex-invoke-interface input "Landroid/text/method/KeyListener;" "getInputType" "()I")
        (dex-sget "Landroid/text/InputType;" "TYPE_NULL" "I")))
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" (b2i (dex-if-nez input)))
    (dex-invoke-virtual this :self "setFocusableInTouchMode" "(Z)V" (b2i (dex-if-nez input))))
  (:method "getKeyListener" "()Landroid/text/method/KeyListener;" () (:public :final)
    (java-return (java-field "keyListener" "Landroid/text/method/KeyListener;")))
  (:method "setFilters" "([Landroid/text/InputFilter;)V" (filters) (:public)
    :form
    (let ((e 0))
      (block method
        (when (dex-if-eqz filters) (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "()V")))
        (java-set-field "filters" "[Landroid/text/InputFilter;" filters)
        (when (java-instance e "Landroid/text/Editable;" (java-field "text" "Ljava/lang/CharSequence;"))
          (dex-invoke-interface e "Landroid/text/Editable;" "setFilters" "([Landroid/text/InputFilter;)V"
            filters)))))
  (:method "getFilters" "()[Landroid/text/InputFilter;" () (:public)
    (java-return (java-field "filters" "[Landroid/text/InputFilter;")))
  (:method "onKeyDown" "(ILandroid/view/KeyEvent;)Z" (key-code event) (:public)
    :form
    (let ((e 0))
      (block method
        (when (or
                (or
                  (not (java-instance e "Landroid/text/Editable;"
                         (java-field "text" "Ljava/lang/CharSequence;")))
                  (not (dex-if-nez (dex-invoke-virtual this :self "isEnabled" "()Z"))))
                (not (or
                       (dex-if-nez (dex-invoke-virtual this :self "getDefaultEditable" "()Z"))
                       (dex-if-nez (java-field "keyListener" "Landroid/text/method/KeyListener;")))))
          (java-return (dex-invoke-super this "Landroid/view/View;" "onKeyDown" "(ILandroid/view/KeyEvent;)Z"
                         key-code event)))
        (let ((a (dex-invoke-static "Landroid/text/Selection;" "getSelectionStart"
                   "(Ljava/lang/CharSequence;)I" e)))
          (let ((b (dex-invoke-static "Landroid/text/Selection;" "getSelectionEnd"
                     "(Ljava/lang/CharSequence;)I" e)))
            (when (dex-if-ltz a)
              (setq a (setq b (dex-invoke-interface e "Landroid/text/Editable;" "length" "()I"))))
            (let ((start (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" a b)))
              (let ((end (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" a b)))
                (when (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_DEL" "I"))
                  (progn
                    (when (and (dex-if-eq start end) (dex-if-gtz start))
                      (setq start (dex-invoke-static "Ljava/lang/Character;" "offsetByCodePoints"
                                    "(Ljava/lang/CharSequence;II)I" e start -1)))
                    (when (dex-if-ne start end)
                      (dex-invoke-interface e "Landroid/text/Editable;" "delete" "(II)Landroid/text/Editable;"
                        start end))
                    (java-return 1)))
                (when (or
                        (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_ENTER" "I"))
                        (dex-if-eq key-code (dex-sget "Landroid/view/KeyEvent;" "KEYCODE_NUMPAD_ENTER" "I")))
                  (when (dex-if-nez (java-field "singleLine" "Z"))
                    (let ((action (dex-and-int (java-field "imeOptions" "I")
                                    (dex-sget "Landroid/view/inputmethod/EditorInfo;" "IME_MASK_ACTION" "I"))))
                      (dex-invoke-virtual this :self "onEditorAction" "(I)V"
                        (if (dex-if-eq action (dex-sget "Landroid/view/inputmethod/EditorInfo;"
                                                "IME_ACTION_UNSPECIFIED" "I"))
                          (dex-sget "Landroid/view/inputmethod/EditorInfo;" "IME_ACTION_DONE" "I")
                          action))
                      (java-return 1))))
                (let ((c (dex-invoke-virtual event "Landroid/view/KeyEvent;" "getUnicodeChar" "()I")))
                  (when (dex-if-eqz c)
                    (java-return (dex-invoke-super this "Landroid/view/View;" "onKeyDown"
                                   "(ILandroid/view/KeyEvent;)Z" key-code event)))
                  (dex-invoke-interface e "Landroid/text/Editable;" "replace"
                    "(IILjava/lang/CharSequence;)Landroid/text/Editable;" start end
                    (java-new "Ljava/lang/String;" "([C)V"
                      (dex-invoke-static "Ljava/lang/Character;" "toChars" "(I)[C" c)))
                  (java-return 1)))))))))
  (:method "setTextColor" "(I)V" (color) (:public)
    (dex-invoke-virtual this :self "setTextColor" "(Landroid/content/res/ColorStateList;)V"
      (dex-invoke-static "Landroid/content/res/ColorStateList;" "valueOf"
        "(I)Landroid/content/res/ColorStateList;" color)))
  (:method "setTextColor" "(Landroid/content/res/ColorStateList;)V" (colors) (:public)
    (when (dex-if-eqz colors) (dex-throw (java-new "Ljava/lang/NullPointerException;" "()V")))
    (java-set-field "textColors" "Landroid/content/res/ColorStateList;" colors)
    (dex-invoke-direct this :self "updateTextColor" "()V"))
  (:method "getTextColors" "()Landroid/content/res/ColorStateList;" () (:public :final)
    (java-return (java-field "textColors" "Landroid/content/res/ColorStateList;")))
  (:method "getCurrentTextColor" "()I" () (:public :final)
    (java-return (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                   "Landroid/text/TextPaint;" "getColor" "()I")))
  (:method "setHintTextColor" "(I)V" (color) (:public :final)
    (java-set-field "hintColors" "Landroid/content/res/ColorStateList;"
      (dex-invoke-static "Landroid/content/res/ColorStateList;" "valueOf"
        "(I)Landroid/content/res/ColorStateList;" color))
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "setHintTextColor" "(Landroid/content/res/ColorStateList;)V" (colors) (:public :final)
    (java-set-field "hintColors" "Landroid/content/res/ColorStateList;" colors)
    (dex-invoke-virtual this :self "invalidate" "()V"))
  (:method "getHintTextColors" "()Landroid/content/res/ColorStateList;" () (:public :final)
    (java-return (java-field "hintColors" "Landroid/content/res/ColorStateList;")))
  (:method "setLinkTextColor" "(I)V" (color) (:public :final)
    (dex-invoke-virtual this :self "setLinkTextColor" "(Landroid/content/res/ColorStateList;)V"
      (dex-invoke-static "Landroid/content/res/ColorStateList;" "valueOf"
        "(I)Landroid/content/res/ColorStateList;" color)))
  (:method "setLinkTextColor" "(Landroid/content/res/ColorStateList;)V" (colors) (:public :final)
    (java-set-field "linkColors" "Landroid/content/res/ColorStateList;" colors)
    (dex-invoke-direct this :self "updateTextColor" "()V"))
  (:method "getLinkTextColors" "()Landroid/content/res/ColorStateList;" () (:public :final)
    (java-return (java-field "linkColors" "Landroid/content/res/ColorStateList;")))
  (:method "updateTextColor" "()V" () (:private)
    (let ((state (dex-invoke-virtual this :self "getDrawableState" "()[I")))
      (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
        "setColor" "(I)V" (dex-invoke-virtual (java-field "textColors" "Landroid/content/res/ColorStateList;")
                            "Landroid/content/res/ColorStateList;" "getColorForState" "([II)I" state
                            (dex-invoke-virtual
                              (java-field "textColors" "Landroid/content/res/ColorStateList;")
                              "Landroid/content/res/ColorStateList;" "getDefaultColor" "()I")))
      (when (dex-if-nez (java-field "linkColors" "Landroid/content/res/ColorStateList;"))
        (let* ((%object-1 (java-field "paint" "Landroid/text/TextPaint;")))
          (dex-iput %object-1 "Landroid/text/TextPaint;" "linkColor" "I"
            (dex-invoke-virtual (java-field "linkColors" "Landroid/content/res/ColorStateList;")
              "Landroid/content/res/ColorStateList;" "getColorForState" "([II)I" state
              (dex-invoke-virtual (java-field "linkColors" "Landroid/content/res/ColorStateList;")
                "Landroid/content/res/ColorStateList;" "getDefaultColor" "()I")))))
      (let* ((%object-2 (java-field "paint" "Landroid/text/TextPaint;")))
        (dex-iput-object %object-2 "Landroid/text/TextPaint;" "drawableState" "[I" state))
      (dex-invoke-virtual this :self "invalidate" "()V")))
  (:method "drawableStateChanged" "()V" () (:protected)
    (dex-invoke-super this "Landroid/view/View;" "drawableStateChanged" "()V")
    (when (dex-if-nez (java-field "textColors" "Landroid/content/res/ColorStateList;"))
      (dex-invoke-direct this :self "updateTextColor" "()V"))
    (let ((state (dex-invoke-virtual this :self "getDrawableState" "()[I")))
      (when (dex-if-nez (java-field "compound" "[Landroid/graphics/drawable/Drawable;"))
        (java-for-each (d "[Landroid/graphics/drawable/Drawable;"
                         (java-field "compound" "[Landroid/graphics/drawable/Drawable;"))
          (when (and
                  (dex-if-nez d)
                  (dex-if-nez (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z")))
            (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setState" "([I)Z" state))))))
  (:method "setTextSize" "(F)V" (size) (:public)
    (dex-invoke-virtual this :self "setTextSize" "(IF)V"
      (dex-sget "Landroid/util/TypedValue;" "COMPLEX_UNIT_SP" "I") size))
  (:method "setTextSize" "(IF)V" (unit size) (:public)
    (dex-invoke-direct this :self "setRawTextSize" "(F)V"
      (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension" "(IFLandroid/util/DisplayMetrics;)F"
        unit size (dex-invoke-virtual
                    (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                    "Landroid/content/res/Resources;" "getDisplayMetrics" "()Landroid/util/DisplayMetrics;"))))
  (:method "setRawTextSize" "(F)V" (px) (:private)
    (when (dex-if-nez (dex-cmpl-float px (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                                           "Landroid/text/TextPaint;" "getTextSize" "()F")))
      (progn
        (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
          "setTextSize" "(F)V" px)
        (dex-invoke-direct this :self "textChanged" "()V"))))
  (:method "getTextSize" "()F" () (:public)
    (java-return (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                   "Landroid/text/TextPaint;" "getTextSize" "()F")))
  (:method "getPaint" "()Landroid/text/TextPaint;" () (:public)
    (java-return (java-field "paint" "Landroid/text/TextPaint;")))
  (:method "getPaintFlags" "()I" () (:public)
    (java-return (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                   "Landroid/text/TextPaint;" "getFlags" "()I")))
  (:method "setPaintFlags" "(I)V" (flags) (:public)
    (when (dex-if-eq
            (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
              "getFlags" "()I") flags)
      (java-return))
    (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;" "setFlags"
      "(I)V" flags)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getLayout" "()Landroid/text/Layout;" () (:public :final)
    (java-return (java-field "layout" "Landroid/text/Layout;")))
  (:method "setTypeface" "(Landroid/graphics/Typeface;)V" (tf) (:public)
    (when (dex-if-ne
            (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
              "getTypeface" "()Landroid/graphics/Typeface;") tf)
      (progn
        (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
          "setTypeface" "(Landroid/graphics/Typeface;)Landroid/graphics/Typeface;" tf)
        (dex-invoke-direct this :self "textChanged" "()V"))))
  (:method "setTypeface" "(Landroid/graphics/Typeface;I)V" (tf style) (:public)
    (when (dex-if-lez style)
      (progn
        (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
          "setFakeBoldText" "(Z)V" 0)
        (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
          "setTextSkewX" "(F)V" (dex-int-to-float 0))
        (dex-invoke-virtual this :self "setTypeface" "(Landroid/graphics/Typeface;)V" tf)
        (java-return)))
    (setq tf (if (dex-if-eqz tf)
               (dex-invoke-static "Landroid/graphics/Typeface;" "defaultFromStyle"
                 "(I)Landroid/graphics/Typeface;" style)
               (dex-invoke-static "Landroid/graphics/Typeface;" "create"
                 "(Landroid/graphics/Typeface;I)Landroid/graphics/Typeface;" tf style)))
    (dex-invoke-virtual this :self "setTypeface" "(Landroid/graphics/Typeface;)V" tf)
    (let ((need (dex-and-int style (dex-not-int (if (dex-if-nez tf)
                                                  (dex-invoke-virtual tf "Landroid/graphics/Typeface;"
                                                    "getStyle" "()I")
                                                  0)))))
      (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
        "setFakeBoldText" "(Z)V"
        (b2i (dex-if-nez (dex-and-int need (dex-sget "Landroid/graphics/Typeface;" "BOLD" "I")))))
      (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
        "setTextSkewX" "(F)V" (if (dex-if-nez (dex-and-int need (dex-sget "Landroid/graphics/Typeface;"
                                                                  "ITALIC" "I")))
                                (dex-neg-float (dex-const-float #x3E800000))
                                (dex-int-to-float 0)))))
  (:method "getTypeface" "()Landroid/graphics/Typeface;" () (:public)
    (java-return (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                   "Landroid/text/TextPaint;" "getTypeface" "()Landroid/graphics/Typeface;")))
  (:method "setFontVariationSettings" "(Ljava/lang/String;)Z" (font-variation-settings) (:public)
    (java-set-field "fontVariation" "Ljava/lang/String;" font-variation-settings)
    (java-return (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                   "Landroid/text/TextPaint;" "setFontVariationSettings" "(Ljava/lang/String;)Z"
                   font-variation-settings)))
  (:method "getFontVariationSettings" "()Ljava/lang/String;" () (:public)
    (java-return (java-field "fontVariation" "Ljava/lang/String;")))
  (:method "setTextAppearance" "(I)V" (res-id) (:public)
    (dex-invoke-virtual this :self "setTextAppearance" "(Landroid/content/Context;I)V"
      (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;") res-id))
  (:method "setTextAppearance" "(Landroid/content/Context;I)V" (context res-id) (:public)
    (let ((a (dex-invoke-virtual context "Landroid/content/Context;" "obtainStyledAttributes"
               "(I[I)Landroid/content/res/TypedArray;" res-id (dex-sget-object :self "APPEARANCE_ATTRS" "[I"))))
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 0))
        (dex-invoke-direct this :self "setRawTextSize" "(F)V"
          (dex-int-to-float (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getDimensionPixelSize"
                              "(II)I" 0 (dex-float-to-int (dex-invoke-virtual this :self "getTextSize" "()F"))))))
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 1))
        (dex-invoke-virtual this :self "setTypeface" "(Landroid/graphics/Typeface;I)V"
          (dex-invoke-virtual this :self "getTypeface" "()Landroid/graphics/Typeface;")
          (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getInt" "(II)I" 1
            (dex-sget "Landroid/graphics/Typeface;" "NORMAL" "I"))))
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 2))
        (let ((c (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getColorStateList"
                   "(I)Landroid/content/res/ColorStateList;" 2)))
          (when (dex-if-nez c)
            (dex-invoke-virtual this :self "setTextColor" "(Landroid/content/res/ColorStateList;)V" c))))
      (when (dex-if-nez (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "hasValue" "(I)Z" 3))
        (dex-invoke-virtual this :self "setAllCaps" "(Z)V"
          (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "getBoolean" "(IZ)Z" 3 0)))
      (dex-invoke-virtual a "Landroid/content/res/TypedArray;" "recycle" "()V")))
  (:method "setAllCaps" "(Z)V" (all-caps) (:public)
    (java-set-field "allCaps" "Z" all-caps)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "isAllCaps" "()Z" () (:public) (java-return (java-field "allCaps" "Z")))
  (:method "setTransformationMethod" "(Landroid/text/method/TransformationMethod;)V" (method) (:public :final)
    (java-set-field "transformation" "Landroid/text/method/TransformationMethod;" method)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getTransformationMethod" "()Landroid/text/method/TransformationMethod;" () (:public :final)
    (java-return (java-field "transformation" "Landroid/text/method/TransformationMethod;")))
  (:method "setTextLocale" "(Ljava/util/Locale;)V" (locale) (:public)
    (java-set-field "textLocale" "Ljava/util/Locale;" locale)
    (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
      "setTextLocale" "(Ljava/util/Locale;)V" locale)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setTextLocales" "(Landroid/os/LocaleList;)V" (locales) (:public)
    (java-set-field "textLocale" "Ljava/util/Locale;"
      (if (and
            (dex-if-nez locales)
            (dex-if-gtz (dex-invoke-virtual locales "Landroid/os/LocaleList;" "size" "()I")))
        (dex-invoke-virtual locales "Landroid/os/LocaleList;" "get" "(I)Ljava/util/Locale;" 0)
        0))
    (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
      "setTextLocales" "(Landroid/os/LocaleList;)V" locales)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getTextLocale" "()Ljava/util/Locale;" () (:public)
    (java-return (if (dex-if-nez (java-field "textLocale" "Ljava/util/Locale;"))
                   (java-field "textLocale" "Ljava/util/Locale;")
                   (dex-invoke-static "Ljava/util/Locale;" "getDefault" "()Ljava/util/Locale;"))))
  (:method "getTextLocales" "()Landroid/os/LocaleList;" () (:public)
    (java-return (java-new "Landroid/os/LocaleList;" "([Ljava/util/Locale;)V"
                   (java-array "[Ljava/util/Locale;"
                     (dex-invoke-virtual this :self "getTextLocale" "()Ljava/util/Locale;")))))
  (:method "getTextDirectionHeuristic" "()Landroid/text/TextDirectionHeuristic;" () (:public)
    (java-return (dex-sget-object "Landroid/text/TextDirectionHeuristics;" "FIRSTSTRONG_LTR"
                   "Landroid/text/TextDirectionHeuristic;")))
  (:method "getTextMetricsParams" "()Landroid/text/PrecomputedText$Params;" () (:public)
    (java-return (dex-invoke-virtual
                   (java-new "Landroid/text/PrecomputedText$Params$Builder;" "(Landroid/text/TextPaint;)V"
                     (java-field "paint" "Landroid/text/TextPaint;"))
                   "Landroid/text/PrecomputedText$Params$Builder;" "build"
                   "()Landroid/text/PrecomputedText$Params;")))
  (:method "setMovementMethod" "(Landroid/text/method/MovementMethod;)V" (movement) (:public :final)
    (java-set-field "movementMethod" "Landroid/text/method/MovementMethod;" movement))
  (:method "getMovementMethod" "()Landroid/text/method/MovementMethod;" () (:public :final)
    (java-return (java-field "movementMethod" "Landroid/text/method/MovementMethod;")))
  (:method "setLinksClickable" "(Z)V" (whether) (:public :final)
    (java-set-field "linksClickable" "Z" whether))
  (:method "getLinksClickable" "()Z" () (:public :final) (java-return (java-field "linksClickable" "Z")))
  (:method "setStateListAnimator" "(Landroid/animation/StateListAnimator;)V" (state-list-animator) (:public)
    (java-set-field "stateListAnimator" "Landroid/animation/StateListAnimator;" state-list-animator))
  (:method "getStateListAnimator" "()Landroid/animation/StateListAnimator;" () (:public)
    (java-return (java-field "stateListAnimator" "Landroid/animation/StateListAnimator;")))
  (:method "setGravity" "(I)V" (gravity) (:public)
    (when (dex-if-eqz (dex-and-int gravity (dex-sget "Landroid/view/Gravity;"
                                             "RELATIVE_HORIZONTAL_GRAVITY_MASK" "I")))
      (setq gravity (dex-or-int gravity (dex-sget "Landroid/view/Gravity;" "START" "I"))))
    (when (dex-if-eqz (dex-and-int gravity (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I")))
      (setq gravity (dex-or-int gravity (dex-sget "Landroid/view/Gravity;" "TOP" "I"))))
    (when (dex-if-ne gravity (java-field "gravity" "I"))
      (progn (java-set-field "gravity" "I" gravity) (dex-invoke-direct this :self "textChanged" "()V"))))
  (:method "getGravity" "()I" () (:public) (java-return (java-field "gravity" "I")))
  (:method "setSingleLine" "()V" () (:public) (dex-invoke-virtual this :self "setSingleLine" "(Z)V" 1))
  (:method "setSingleLine" "(Z)V" (single-line) (:public)
    (java-set-field "singleLine" "Z" single-line)
    (if (dex-if-nez single-line)
      (java-set-field "maxLines" "I" 1)
      (when (dex-if-eq (java-field "maxLines" "I") 1)
        (java-set-field "maxLines" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))))
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setLines" "(I)V" (lines) (:public)
    (java-set-field "maxLines" "I" (let ((%value-1 lines)) (java-set-field "minLines" "I" %value-1) %value-1))
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setMaxLines" "(I)V" (max-lines) (:public)
    (java-set-field "maxLines" "I" max-lines)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMaxLines" "()I" () (:public) (java-return (java-field "maxLines" "I")))
  (:method "setMinLines" "(I)V" (min-lines) (:public)
    (java-set-field "minLines" "I" min-lines)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMinLines" "()I" () (:public) (java-return (java-field "minLines" "I")))
  (:method "setMaxWidth" "(I)V" (max-pixels) (:public)
    (java-set-field "maxWidth" "I" max-pixels)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMaxWidth" "()I" () (:public) (java-return (java-field "maxWidth" "I")))
  (:method "setMinWidth" "(I)V" (min-pixels) (:public)
    (java-set-field "minWidth" "I" min-pixels)
    (java-set-field "minEms" "I" 0)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMinWidth" "()I" () (:public) (java-return (java-field "minWidth" "I")))
  (:method "setMinHeight" "(I)V" (min-pixels) (:public)
    (java-set-field "minHeight" "I" min-pixels)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMinHeight" "()I" () (:public) (java-return (java-field "minHeight" "I")))
  (:method "setMaxHeight" "(I)V" (max-pixels) (:public)
    (java-set-field "maxHeight" "I" max-pixels)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMaxHeight" "()I" () (:public) (java-return (java-field "maxHeight" "I")))
  (:method "setHeight" "(I)V" (pixels) (:public)
    (java-set-field "minHeight" "I"
      (let ((%value-1 pixels)) (java-set-field "maxHeight" "I" %value-1) %value-1))
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setWidth" "(I)V" (pixels) (:public)
    (java-set-field "minWidth" "I" (let ((%value-1 pixels)) (java-set-field "maxWidth" "I" %value-1) %value-1))
    (java-set-field "minEms" "I" 0)
    (java-set-field "maxEms" "I" -1)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setMinEms" "(I)V" (min-ems) (:public)
    (java-set-field "minEms" "I" min-ems)
    (java-set-field "minWidth" "I" 0)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMinEms" "()I" () (:public) (java-return (java-field "minEms" "I")))
  (:method "setMaxEms" "(I)V" (max-ems) (:public)
    (java-set-field "maxEms" "I" max-ems)
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getMaxEms" "()I" () (:public) (java-return (java-field "maxEms" "I")))
  (:method "setEms" "(I)V" (ems) (:public)
    (java-set-field "minEms" "I" (let ((%value-1 ems)) (java-set-field "maxEms" "I" %value-1) %value-1))
    (java-set-field "minWidth" "I" 0)
    (java-set-field "maxWidth" "I" (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getLineCount" "()I" () (:public)
    (java-return (if (dex-if-nez (java-field "layout" "Landroid/text/Layout;"))
                   (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                     "getLineCount" "()I")
                   0)))
  (:method "getLineBounds" "(ILandroid/graphics/Rect;)I" (line bounds) (:public)
    (when (dex-if-eqz (java-field "layout" "Landroid/text/Layout;"))
      (progn
        (when (dex-if-nez bounds)
          (dex-invoke-virtual bounds "Landroid/graphics/Rect;" "set" "(IIII)V" 0 0 0 0))
        (java-return 0)))
    (let ((base (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                  "getLineBounds" "(ILandroid/graphics/Rect;)I" line bounds)))
      (let ((dx (dex-invoke-virtual this :self "getCompoundPaddingLeft" "()I")))
        (let ((dy (dex-invoke-virtual this :self "getTotalPaddingTop" "()I")))
          (when (dex-if-nez bounds)
            (dex-invoke-virtual bounds "Landroid/graphics/Rect;" "offset" "(II)V" dx dy))
          (java-return (dex-add-int base dy))))))
  (:method "getLetterSpacing" "()F" () (:public)
    (java-return (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                   "Landroid/text/TextPaint;" "getLetterSpacing" "()F")))
  (:method "setLetterSpacing" "(F)V" (letter-spacing) (:public)
    (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
      "setLetterSpacing" "(F)V" letter-spacing)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "setImeHintLocales" "(Landroid/os/LocaleList;)V" (hint-locales) (:public))
  (:method "getImeHintLocales" "()Landroid/os/LocaleList;" () (:public) (java-return 0))
  (:method "setMarqueeRepeatLimit" "(I)V" (marquee-limit) (:public)
    (java-set-field "marqueeRepeatLimit" "I" marquee-limit))
  (:method "getMarqueeRepeatLimit" "()I" () (:public) (java-return (java-field "marqueeRepeatLimit" "I")))
  (:method "getTextCursorDrawable" "()Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (java-field "cursorDrawable" "Landroid/graphics/drawable/Drawable;")))
  (:method "setTextCursorDrawable" "(Landroid/graphics/drawable/Drawable;)V" (drawable) (:public)
    (java-set-field "cursorDrawable" "Landroid/graphics/drawable/Drawable;" drawable))
  (:method "setTextCursorDrawable" "(I)V" (res) (:public)
    (java-set-field "cursorDrawable" "Landroid/graphics/drawable/Drawable;"
      (if (dex-if-nez res)
        (dex-invoke-virtual (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
          "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" res)
        0)))
  (:method "setEllipsize" "(Landroid/text/TextUtils$TruncateAt;)V" (where) (:public)
    (java-set-field "ellipsize" "Landroid/text/TextUtils$TruncateAt;" where)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getEllipsize" "()Landroid/text/TextUtils$TruncateAt;" () (:public)
    (java-return (java-field "ellipsize" "Landroid/text/TextUtils$TruncateAt;")))
  (:method "setLineSpacing" "(FF)V" (add mult) (:public)
    (java-set-field "spacingAdd" "F" add)
    (java-set-field "spacingMult" "F" mult)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getLineSpacingExtra" "()F" () (:public) (java-return (java-field "spacingAdd" "F")))
  (:method "getLineSpacingMultiplier" "()F" () (:public) (java-return (java-field "spacingMult" "F")))
  (:method "setLineHeight" "(I)V" (line-height) (:public)
    (when (dex-if-ltz line-height)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "line height must not be negative"))))
    (let ((font-height (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                         "Landroid/text/TextPaint;" "getFontMetricsInt"
                         "(Landroid/graphics/Paint$FontMetricsInt;)I" 0)))
      (when (dex-if-ne line-height font-height)
        (dex-invoke-virtual this :self "setLineSpacing" "(FF)V"
          (dex-int-to-float (dex-sub-int line-height font-height)) (dex-const-float #x3F800000)))))
  (:method "setLineHeight" "(IF)V" (unit line-height) (:public)
    (dex-invoke-virtual this :self "setLineHeight" "(I)V"
      (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
        (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension" "(IFLandroid/util/DisplayMetrics;)F"
          unit line-height (dex-invoke-virtual
                             (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                             "Landroid/content/res/Resources;" "getDisplayMetrics"
                             "()Landroid/util/DisplayMetrics;")))))
  (:method "getLineHeight" "()I" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                   (dex-add-float
                     (dex-mul-float
                       (dex-int-to-float (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                                           "Landroid/text/TextPaint;" "getFontMetricsInt"
                                           "(Landroid/graphics/Paint$FontMetricsInt;)I" 0))
                       (java-field "spacingMult" "F")) (java-field "spacingAdd" "F")))))
  (:method "setIncludeFontPadding" "(Z)V" (includepad) (:public)
    (java-set-field "includePad" "Z" includepad)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getIncludeFontPadding" "()Z" () (:public) (java-return (java-field "includePad" "Z")))
  (:method "setBreakStrategy" "(I)V" (break-strategy) (:public)
    (java-set-field "breakStrategy" "I" break-strategy)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getBreakStrategy" "()I" () (:public) (java-return (java-field "breakStrategy" "I")))
  (:method "setHyphenationFrequency" "(I)V" (hyphenation-frequency) (:public)
    (java-set-field "hyphenationFrequency" "I" hyphenation-frequency)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getHyphenationFrequency" "()I" () (:public) (java-return (java-field "hyphenationFrequency" "I")))
  (:method "setJustificationMode" "(I)V" (justification-mode) (:public)
    (java-set-field "justificationMode" "I" justification-mode)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getJustificationMode" "()I" () (:public) (java-return (java-field "justificationMode" "I")))
  (:method "setHorizontallyScrolling" "(Z)V" (whether) (:public)
    (java-set-field "horizontallyScrolling" "Z" whether)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "isHorizontallyScrollable" "()Z" () (:public :final)
    (java-return (java-field "horizontallyScrolling" "Z")))
  (:method "setFirstBaselineToTopHeight" "(I)V" (first-baseline-to-top-height) (:public)
    (when (dex-if-ltz first-baseline-to-top-height)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "firstBaselineToTopHeight must be non-negative"))))
    (let ((fm (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
                "getFontMetricsInt" "()Landroid/graphics/Paint$FontMetricsInt;")))
      (let ((top (if (dex-if-nez (java-field "includePad" "Z"))
                   (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "top" "I")
                   (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "ascent" "I"))))
        (when (dex-if-gt first-baseline-to-top-height (dex-invoke-static "Ljava/lang/Math;" "abs" "(I)I" top))
          (dex-invoke-virtual this :self "setPadding" "(IIII)V"
            (dex-invoke-virtual this :self "getPaddingLeft" "()I")
            (dex-add-int first-baseline-to-top-height top)
            (dex-invoke-virtual this :self "getPaddingRight" "()I")
            (dex-invoke-virtual this :self "getPaddingBottom" "()I"))))))
  (:method "setLastBaselineToBottomHeight" "(I)V" (last-baseline-to-bottom-height) (:public)
    (when (dex-if-ltz last-baseline-to-bottom-height)
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (dex-const-string "lastBaselineToBottomHeight must be non-negative"))))
    (let ((fm (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;") "Landroid/text/TextPaint;"
                "getFontMetricsInt" "()Landroid/graphics/Paint$FontMetricsInt;")))
      (let ((bottom (if (dex-if-nez (java-field "includePad" "Z"))
                      (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "bottom" "I")
                      (dex-iget fm "Landroid/graphics/Paint$FontMetricsInt;" "descent" "I"))))
        (when (dex-if-gt last-baseline-to-bottom-height
                (dex-invoke-static "Ljava/lang/Math;" "abs" "(I)I" bottom))
          (dex-invoke-virtual this :self "setPadding" "(IIII)V"
            (dex-invoke-virtual this :self "getPaddingLeft" "()I")
            (dex-invoke-virtual this :self "getPaddingTop" "()I")
            (dex-invoke-virtual this :self "getPaddingRight" "()I")
            (dex-sub-int last-baseline-to-bottom-height bottom))))))
  (:method "setAutoSizeTextTypeWithDefaults" "(I)V" (auto-size-text-type) (:public)
    (when (dex-if-eq auto-size-text-type (dex-sget :self "AUTO_SIZE_TEXT_TYPE_NONE" "I"))
      (progn (dex-invoke-direct this :self "clearAutoSize" "()V") (java-return)))
    (when (dex-if-ne auto-size-text-type (dex-sget :self "AUTO_SIZE_TEXT_TYPE_UNIFORM" "I"))
      (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                   (java-string "Unknown auto-size text type: " ("I" auto-size-text-type)))))
    (let ((dm (dex-invoke-virtual
                (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                "Landroid/content/res/Resources;" "getDisplayMetrics" "()Landroid/util/DisplayMetrics;")))
      (dex-invoke-direct this :self "setUniform" "(FFF)V"
        (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension" "(IFLandroid/util/DisplayMetrics;)F"
          (dex-sget "Landroid/util/TypedValue;" "COMPLEX_UNIT_SP" "I") (dex-int-to-float 12) dm)
        (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension" "(IFLandroid/util/DisplayMetrics;)F"
          (dex-sget "Landroid/util/TypedValue;" "COMPLEX_UNIT_SP" "I") (dex-int-to-float 112) dm)
        (dex-int-to-float 1))))
  (:method "setAutoSizeTextTypeUniformWithConfiguration" "(IIII)V"
      (auto-size-min-text-size auto-size-max-text-size auto-size-step-granularity unit) (:public)
    (let ((dm (dex-invoke-virtual
                (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                "Landroid/content/res/Resources;" "getDisplayMetrics" "()Landroid/util/DisplayMetrics;")))
      (let ((min (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension"
                   "(IFLandroid/util/DisplayMetrics;)F" unit (dex-int-to-float auto-size-min-text-size) dm)))
        (let ((max (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension"
                     "(IFLandroid/util/DisplayMetrics;)F" unit (dex-int-to-float auto-size-max-text-size) dm)))
          (let ((step (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension"
                        "(IFLandroid/util/DisplayMetrics;)F" unit
                        (dex-int-to-float auto-size-step-granularity) dm)))
            (when (dex-if-lez (dex-cmpg-float min (dex-int-to-float 0)))
              (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                           (java-string "Minimum auto-size text size (" ("F" min)
                             "px) is less or equal to (0px)"))))
            (when (dex-if-lez (dex-cmpg-float max min))
              (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                           (java-string "Maximum auto-size text size (" ("F" max)
                             "px) is less or equal to minimum auto-size text size (" ("F" min) "px)"))))
            (when (dex-if-lez (dex-cmpg-float step (dex-int-to-float 0)))
              (dex-throw (java-new "Ljava/lang/IllegalArgumentException;" "(Ljava/lang/String;)V"
                           (java-string "The auto-size step granularity (" ("F" step)
                             "px) is less or equal to (0px)"))))
            (dex-invoke-direct this :self "setUniform" "(FFF)V" min max step))))))
  (:method "setAutoSizeTextTypeUniformWithPresetSizes" "([II)V" (preset-sizes unit) (:public)
    (when (or (dex-if-eqz preset-sizes) (dex-if-eqz (dex-array-length preset-sizes)))
      (progn
        (dex-invoke-virtual this :self "setAutoSizeTextTypeWithDefaults" "(I)V"
          (dex-sget :self "AUTO_SIZE_TEXT_TYPE_UNIFORM" "I"))
        (java-return)))
    (let ((px (dex-new-array "[I" (dex-array-length preset-sizes))))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-array-length px)) (setq i (dex-add-int i 1)))
          (let* ((%array-3 px) (%index-4 i))
            (dex-aput %array-3 %index-4
              (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                (dex-invoke-static "Landroid/util/TypedValue;" "applyDimension"
                  "(IFLandroid/util/DisplayMetrics;)F" unit (dex-int-to-float (dex-aget preset-sizes i))
                  (dex-invoke-virtual
                    (dex-invoke-virtual this :self "getResources" "()Landroid/content/res/Resources;")
                    "Landroid/content/res/Resources;" "getDisplayMetrics" "()Landroid/util/DisplayMetrics;")))))))
      (dex-invoke-static "Ljava/util/Arrays;" "sort" "([I)V" px)
      (java-set-field "autoSizes" "[I"
        (dex-invoke-interface
          (dex-invoke-interface
            (dex-invoke-interface
              (dex-invoke-static "Ljava/util/Arrays;" "stream" "([I)Ljava/util/stream/IntStream;" px)
              "Ljava/util/stream/IntStream;" "filter"
              "(Ljava/util/function/IntPredicate;)Ljava/util/stream/IntStream;"
              (dex-invoke-custom "Ljava/util/function/IntPredicate;" "test" "(I)Z"
                (:invoke-static :self "lambda$setAutoSizeTextTypeUniformWithPresetSizes$0" "(I)Z")))
            "Ljava/util/stream/IntStream;" "distinct" "()Ljava/util/stream/IntStream;")
          "Ljava/util/stream/IntStream;" "toArray" "()[I"))
      (java-set-field "autoSizeGranularity" "I" -1)
      (java-set-field "autoSizeType" "I" (dex-sget :self "AUTO_SIZE_TEXT_TYPE_UNIFORM" "I"))
      (dex-invoke-direct this :self "textChanged" "()V")))
  (:method "setUniform" "(FFF)V" (min max step) (:private)
    (let ((n (dex-add-int
               (dex-double-to-int (dex-invoke-static "Ljava/lang/Math;" "floor" "(D)D"
                                    (dex-float-to-double (dex-div-float (dex-sub-float max min) step)))) 1)))
      (java-set-field "autoSizes" "[I" (dex-new-array "[I" n))
      (let* ((i 0))
        (java-loop ((dex-if-lt i n) (setq i (dex-add-int i 1)))
          (let* ((%array-3 (java-field "autoSizes" "[I")) (%index-4 i))
            (dex-aput %array-3 %index-4
              (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I"
                (dex-add-float min (dex-mul-float (dex-int-to-float i) step)))))))
      (java-set-field "autoSizes" "[I"
        (dex-invoke-interface
          (dex-invoke-interface
            (dex-invoke-static "Ljava/util/Arrays;" "stream" "([I)Ljava/util/stream/IntStream;"
              (java-field "autoSizes" "[I")) "Ljava/util/stream/IntStream;" "distinct"
            "()Ljava/util/stream/IntStream;") "Ljava/util/stream/IntStream;" "toArray" "()[I"))
      (java-set-field "autoSizeGranularity" "I" (dex-invoke-static "Ljava/lang/Math;" "round" "(F)I" step))
      (java-set-field "autoSizeType" "I" (dex-sget :self "AUTO_SIZE_TEXT_TYPE_UNIFORM" "I"))
      (dex-invoke-direct this :self "textChanged" "()V")))
  (:method "clearAutoSize" "()V" () (:private)
    (java-set-field "autoSizeType" "I" (dex-sget :self "AUTO_SIZE_TEXT_TYPE_NONE" "I"))
    (java-set-field "autoSizes" "[I" (dex-new-array "[I" 0))
    (java-set-field "autoSizeGranularity" "I" -1))
  (:method "getAutoSizeTextType" "()I" () (:public) (java-return (java-field "autoSizeType" "I")))
  (:method "getAutoSizeStepGranularity" "()I" () (:public)
    (java-return (java-field "autoSizeGranularity" "I")))
  (:method "getAutoSizeMinTextSize" "()I" () (:public)
    (java-return (if (dex-if-gtz (dex-array-length (java-field "autoSizes" "[I")))
                   (dex-aget (java-field "autoSizes" "[I") 0)
                   -1)))
  (:method "getAutoSizeMaxTextSize" "()I" () (:public)
    (java-return (if (dex-if-gtz (dex-array-length (java-field "autoSizes" "[I")))
                   (dex-aget (java-field "autoSizes" "[I")
                     (dex-sub-int (dex-array-length (java-field "autoSizes" "[I")) 1))
                   -1)))
  (:method "getAutoSizeTextAvailableSizes" "()[I" () (:public)
    (java-return (dex-check-cast "[I" (dex-invoke-virtual (java-field "autoSizes" "[I") "[I" "clone"
                                        "()Ljava/lang/Object;"))))
  (:method "setCompoundDrawables"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      (left top right bottom) (:public)
    (let ((d (java-array "[Landroid/graphics/drawable/Drawable;" left top right bottom)))
      (let* ((i 0))
        (java-loop ((dex-if-lt i 4) (setq i (dex-add-int i 1)))
          (when (and
                  (dex-if-nez (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;")
                                i))
                  (dex-if-ne
                    (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i)
                    (dex-aget-object d i)))
            (dex-invoke-virtual
              (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i)
              "Landroid/graphics/drawable/Drawable;" "setCallback"
              "(Landroid/graphics/drawable/Drawable$Callback;)V" 0))
          (let* ((%array-3 (java-field "compound" "[Landroid/graphics/drawable/Drawable;")) (%index-4 i))
            (dex-aput-object %array-3 %index-4 (dex-aget-object d i)))
          (when (dex-if-nez (dex-aget-object d i))
            (progn
              (dex-invoke-virtual (dex-aget-object d i) "Landroid/graphics/drawable/Drawable;" "setCallback"
                "(Landroid/graphics/drawable/Drawable$Callback;)V" this)
              (when (dex-if-nez (java-field "compoundTint" "Landroid/content/res/ColorStateList;"))
                (dex-invoke-virtual (dex-aget-object d i) "Landroid/graphics/drawable/Drawable;" "setTintList"
                  "(Landroid/content/res/ColorStateList;)V"
                  (java-field "compoundTint" "Landroid/content/res/ColorStateList;")))
              (when (dex-if-nez (java-field "compoundTintMode" "Landroid/graphics/PorterDuff$Mode;"))
                (dex-invoke-virtual (dex-aget-object d i) "Landroid/graphics/drawable/Drawable;" "setTintMode"
                  "(Landroid/graphics/PorterDuff$Mode;)V"
                  (java-field "compoundTintMode" "Landroid/graphics/PorterDuff$Mode;")))
              (when (dex-if-nez (dex-invoke-virtual (dex-aget-object d i)
                                  "Landroid/graphics/drawable/Drawable;" "isStateful" "()Z"))
                (dex-invoke-virtual (dex-aget-object d i) "Landroid/graphics/drawable/Drawable;" "setState"
                  "([I)Z" (dex-invoke-virtual this :self "getDrawableState" "()[I")))))))
      (dex-invoke-direct this :self "textChanged" "()V")))
  (:method "setCompoundDrawablesWithIntrinsicBounds"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      (left top right bottom) (:public)
    (java-for-each (d "[Landroid/graphics/drawable/Drawable;"
                     (java-array "[Landroid/graphics/drawable/Drawable;" left top right bottom))
      (when (dex-if-nez d)
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setBounds" "(IIII)V" 0 0
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicWidth" "()I")
          (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getIntrinsicHeight" "()I"))))
    (dex-invoke-virtual this :self "setCompoundDrawables"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      left top right bottom))
  (:method "setCompoundDrawablesWithIntrinsicBounds" "(IIII)V" (left top right bottom) (:public)
    (dex-invoke-virtual this :self "setCompoundDrawablesWithIntrinsicBounds"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      (dex-invoke-direct this :self "load" "(I)Landroid/graphics/drawable/Drawable;" left)
      (dex-invoke-direct this :self "load" "(I)Landroid/graphics/drawable/Drawable;" top)
      (dex-invoke-direct this :self "load" "(I)Landroid/graphics/drawable/Drawable;" right)
      (dex-invoke-direct this :self "load" "(I)Landroid/graphics/drawable/Drawable;" bottom)))
  (:method "load" "(I)Landroid/graphics/drawable/Drawable;" (id) (:private)
    (java-return (if (dex-if-nez id)
                   (dex-invoke-virtual
                     (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")
                     "Landroid/content/Context;" "getDrawable" "(I)Landroid/graphics/drawable/Drawable;" id)
                   0)))
  (:method "setCompoundDrawablesRelative"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      (start top end bottom) (:public)
    (dex-invoke-virtual this :self "setCompoundDrawables"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      start top end bottom))
  (:method "setCompoundDrawablesRelativeWithIntrinsicBounds"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      (start top end bottom) (:public)
    (dex-invoke-virtual this :self "setCompoundDrawablesWithIntrinsicBounds"
      "(Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;Landroid/graphics/drawable/Drawable;)V"
      start top end bottom))
  (:method "setCompoundDrawablesRelativeWithIntrinsicBounds" "(IIII)V" (start top end bottom) (:public)
    (dex-invoke-virtual this :self "setCompoundDrawablesWithIntrinsicBounds" "(IIII)V" start top end bottom))
  (:method "getCompoundDrawables" "()[Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (dex-check-cast "[Landroid/graphics/drawable/Drawable;"
                   (dex-invoke-virtual (java-field "compound" "[Landroid/graphics/drawable/Drawable;")
                     "[Landroid/graphics/drawable/Drawable;" "clone" "()Ljava/lang/Object;"))))
  (:method "getCompoundDrawablesRelative" "()[Landroid/graphics/drawable/Drawable;" () (:public)
    (java-return (dex-check-cast "[Landroid/graphics/drawable/Drawable;"
                   (dex-invoke-virtual (java-field "compound" "[Landroid/graphics/drawable/Drawable;")
                     "[Landroid/graphics/drawable/Drawable;" "clone" "()Ljava/lang/Object;"))))
  (:method "setCompoundDrawablePadding" "(I)V" (pad) (:public)
    (java-set-field "drawablePadding" "I" pad)
    (dex-invoke-direct this :self "textChanged" "()V"))
  (:method "getCompoundDrawablePadding" "()I" () (:public) (java-return (java-field "drawablePadding" "I")))
  (:method "setCompoundDrawableTintList" "(Landroid/content/res/ColorStateList;)V" (tint) (:public)
    (java-set-field "compoundTint" "Landroid/content/res/ColorStateList;" tint)
    (java-for-each (d "[Landroid/graphics/drawable/Drawable;"
                     (java-field "compound" "[Landroid/graphics/drawable/Drawable;"))
      (when (dex-if-nez d)
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintList"
          "(Landroid/content/res/ColorStateList;)V" tint))))
  (:method "getCompoundDrawableTintList" "()Landroid/content/res/ColorStateList;" () (:public)
    (java-return (java-field "compoundTint" "Landroid/content/res/ColorStateList;")))
  (:method "setCompoundDrawableTintMode" "(Landroid/graphics/PorterDuff$Mode;)V" (tint-mode) (:public)
    (java-set-field "compoundTintMode" "Landroid/graphics/PorterDuff$Mode;" tint-mode)
    (java-for-each (d "[Landroid/graphics/drawable/Drawable;"
                     (java-field "compound" "[Landroid/graphics/drawable/Drawable;"))
      (when (dex-if-nez d)
        (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "setTintMode"
          "(Landroid/graphics/PorterDuff$Mode;)V" tint-mode))))
  (:method "getCompoundDrawableTintMode" "()Landroid/graphics/PorterDuff$Mode;" () (:public)
    (java-return (java-field "compoundTintMode" "Landroid/graphics/PorterDuff$Mode;")))
  (:method "verifyDrawable" "(Landroid/graphics/drawable/Drawable;)Z" (who) (:protected)
    (java-for-each (d "[Landroid/graphics/drawable/Drawable;"
                     (java-field "compound" "[Landroid/graphics/drawable/Drawable;"))
      (when (dex-if-eq d who) (java-return 1)))
    (java-return (dex-invoke-super this "Landroid/view/View;" "verifyDrawable"
                   "(Landroid/graphics/drawable/Drawable;)Z" who)))
  (:method "side" "(IZ)I" (i horizontal) (:private)
    (let ((d (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i)))
      (when (dex-if-eqz d) (java-return 0))
      (java-return (dex-add-int
                     (if (dex-if-nez horizontal)
                       (dex-invoke-virtual
                         (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getBounds"
                           "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "width" "()I")
                       (dex-invoke-virtual
                         (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "getBounds"
                           "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "height" "()I"))
                     (java-field "drawablePadding" "I")))))
  (:method "getCompoundPaddingLeft" "()I" () (:public)
    (java-return (dex-add-int (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                   (dex-invoke-direct this :self "side" "(IZ)I" 0 1))))
  (:method "getCompoundPaddingTop" "()I" () (:public)
    (java-return (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                   (dex-invoke-direct this :self "side" "(IZ)I" 1 0))))
  (:method "getCompoundPaddingRight" "()I" () (:public)
    (java-return (dex-add-int (dex-invoke-virtual this :self "getPaddingRight" "()I")
                   (dex-invoke-direct this :self "side" "(IZ)I" 2 1))))
  (:method "getCompoundPaddingBottom" "()I" () (:public)
    (java-return (dex-add-int (dex-invoke-virtual this :self "getPaddingBottom" "()I")
                   (dex-invoke-direct this :self "side" "(IZ)I" 3 0))))
  (:method "getCompoundPaddingStart" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getCompoundPaddingLeft" "()I")))
  (:method "getCompoundPaddingEnd" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getCompoundPaddingRight" "()I")))
  (:method "getTotalPaddingLeft" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getCompoundPaddingLeft" "()I")))
  (:method "getTotalPaddingRight" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getCompoundPaddingRight" "()I")))
  (:method "getTotalPaddingStart" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getTotalPaddingLeft" "()I")))
  (:method "getTotalPaddingEnd" "()I" () (:public)
    (java-return (dex-invoke-virtual this :self "getTotalPaddingRight" "()I")))
  (:method "getTotalPaddingTop" "()I" () (:public)
    (java-return (dex-add-int (dex-invoke-virtual this :self "getCompoundPaddingTop" "()I")
                   (dex-invoke-direct this :self "verticalOffset" "()I"))))
  (:method "getTotalPaddingBottom" "()I" () (:public)
    (let ((inner (dex-sub-int
                   (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
                     (dex-invoke-virtual this :self "getCompoundPaddingTop" "()I"))
                   (dex-invoke-virtual this :self "getCompoundPaddingBottom" "()I"))))
      (java-return (dex-add-int (dex-invoke-virtual this :self "getCompoundPaddingBottom" "()I")
                     (if (dex-if-eqz (java-field "layout" "Landroid/text/Layout;"))
                       0
                       (dex-sub-int
                         (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                           (dex-sub-int inner (dex-invoke-virtual
                                                (java-field "layout" "Landroid/text/Layout;")
                                                "Landroid/text/Layout;" "getHeight" "()I")))
                         (dex-invoke-direct this :self "verticalOffset" "()I")))))))
  (:method "verticalOffset" "()I" () (:private)
    (when (dex-if-eqz (java-field "layout" "Landroid/text/Layout;")) (java-return 0))
    (let ((space (dex-sub-int
                   (dex-sub-int
                     (dex-sub-int (dex-invoke-virtual this :self "getHeight" "()I")
                       (dex-invoke-virtual this :self "getCompoundPaddingTop" "()I"))
                     (dex-invoke-virtual this :self "getCompoundPaddingBottom" "()I"))
                   (dex-invoke-direct this :self "shownHeight" "()I"))))
      (when (dex-if-lez space) (java-return 0))
      (let ((g (dex-and-int (java-field "gravity" "I")
                 (dex-sget "Landroid/view/Gravity;" "VERTICAL_GRAVITY_MASK" "I"))))
        (java-return (if (dex-if-eq g (dex-sget "Landroid/view/Gravity;" "BOTTOM" "I"))
                       space
                       (if (dex-if-eq g (dex-sget "Landroid/view/Gravity;" "CENTER_VERTICAL" "I"))
                         (dex-div-int space 2)
                         0))))))
  (:method "shownText" "()Ljava/lang/CharSequence;" () (:private)
    (let ((t% (if (and
                    (dex-if-eqz (dex-invoke-interface (java-field "text" "Ljava/lang/CharSequence;")
                                  "Ljava/lang/CharSequence;" "length" "()I"))
                    (dex-if-nez (java-field "hint" "Ljava/lang/CharSequence;")))
                (java-field "hint" "Ljava/lang/CharSequence;")
                (java-field "text" "Ljava/lang/CharSequence;"))))
      (when (dex-if-nez (java-field "transformation" "Landroid/text/method/TransformationMethod;"))
        (setq t% (dex-invoke-interface
                   (java-field "transformation" "Landroid/text/method/TransformationMethod;")
                   "Landroid/text/method/TransformationMethod;" "getTransformation"
                   "(Ljava/lang/CharSequence;Landroid/view/View;)Ljava/lang/CharSequence;" t% this)))
      (when (dex-if-nez (java-field "allCaps" "Z"))
        (setq t% (dex-invoke-virtual
                   (dex-invoke-interface t% "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "toUpperCase" "(Ljava/util/Locale;)Ljava/lang/String;"
                   (dex-invoke-virtual this :self "getTextLocale" "()Ljava/util/Locale;"))))
      (when (and
              (and
                (dex-if-nez (java-field "singleLine" "Z"))
                (dex-if-eqz (java-field "transformation" "Landroid/text/method/TransformationMethod;")))
              (dex-if-gez (dex-invoke-static "Landroid/text/TextUtils;" "indexOf"
                            "(Ljava/lang/CharSequence;C)I" t% 10)))
        (setq t% (dex-invoke-virtual
                   (dex-invoke-interface t% "Ljava/lang/CharSequence;" "toString" "()Ljava/lang/String;")
                   "Ljava/lang/String;" "replace" "(CC)Ljava/lang/String;" 10 32)))
      (java-return t%)))
  (:method "makeLayout" "(Ljava/lang/CharSequence;I)Landroid/text/Layout;" (t% width) (:private)
    (let ((rtl (b2i (dex-if-eq (dex-invoke-virtual this :self "getLayoutDirection" "()I")
                      (dex-sget "Landroid/view/View;" "LAYOUT_DIRECTION_RTL" "I")))))
      (let ((align (block switch-1
                     (let ((%switch-2 (dex-invoke-virtual this :self "getTextAlignment" "()I")))
                       (tagbody
                         (dex-sparse-switch %switch-2 ((2) case-3) ((3) case-4) ((4) case-5) ((5) case-6)
                           ((6) case-7) (:default case-8))
                         case-3
                         (return-from switch-1 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                 "ALIGN_NORMAL" "Landroid/text/Layout$Alignment;"))
                         case-4
                         (return-from switch-1 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                 "ALIGN_OPPOSITE" "Landroid/text/Layout$Alignment;"))
                         case-5
                         (return-from switch-1 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                 "ALIGN_CENTER" "Landroid/text/Layout$Alignment;"))
                         case-6
                         (return-from switch-1 (if (dex-if-nez rtl)
                                                 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                   "ALIGN_OPPOSITE" "Landroid/text/Layout$Alignment;")
                                                 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                   "ALIGN_NORMAL" "Landroid/text/Layout$Alignment;")))
                         case-7
                         (return-from switch-1 (if (dex-if-nez rtl)
                                                 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                   "ALIGN_NORMAL" "Landroid/text/Layout$Alignment;")
                                                 (dex-sget-object "Landroid/text/Layout$Alignment;"
                                                   "ALIGN_OPPOSITE" "Landroid/text/Layout$Alignment;")))
                         case-8
                         (return-from switch-1 (block switch-9
                                                 (let ((%switch-10 (dex-and-int
                                                                     (dex-invoke-static
                                                                       "Landroid/view/Gravity;"
                                                                       "getAbsoluteGravity" "(II)I"
                                                                       (java-field "gravity" "I")
                                                                       (dex-invoke-virtual this
                                                                         :self "getLayoutDirection" "()I"))
                                                                     (dex-sget "Landroid/view/Gravity;"
                                                                       "HORIZONTAL_GRAVITY_MASK" "I"))))
                                                   (tagbody
                                                     (dex-sparse-switch %switch-10 ((1) case-11) ((5) case-12)
                                                       (:default case-13))
                                                     case-11
                                                     (return-from switch-9 (dex-sget-object
                                                                             "Landroid/text/Layout$Alignment;"
                                                                             "ALIGN_CENTER"
                                                                             "Landroid/text/Layout$Alignment;"))
                                                     case-12
                                                     (return-from switch-9 (dex-sget-object
                                                                             "Landroid/text/Layout$Alignment;"
                                                                             "ALIGN_OPPOSITE"
                                                                             "Landroid/text/Layout$Alignment;"))
                                                     case-13
                                                     (return-from switch-9 (dex-sget-object
                                                                             "Landroid/text/Layout$Alignment;"
                                                                             "ALIGN_NORMAL"
                                                                             "Landroid/text/Layout$Alignment;")))))))))))
        (let ((b (dex-invoke-virtual
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-invoke-virtual
                         (dex-invoke-virtual
                           (dex-invoke-virtual
                             (dex-invoke-static "Landroid/text/StaticLayout$Builder;" "obtain"
                               "(Ljava/lang/CharSequence;IILandroid/text/TextPaint;I)Landroid/text/StaticLayout$Builder;"
                               t% 0 (dex-invoke-interface t% "Ljava/lang/CharSequence;" "length" "()I")
                               (java-field "paint" "Landroid/text/TextPaint;")
                               (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 width))
                             "Landroid/text/StaticLayout$Builder;" "setAlignment"
                             "(Landroid/text/Layout$Alignment;)Landroid/text/StaticLayout$Builder;" align)
                           "Landroid/text/StaticLayout$Builder;" "setLineSpacing"
                           "(FF)Landroid/text/StaticLayout$Builder;" (java-field "spacingAdd" "F")
                           (java-field "spacingMult" "F")) "Landroid/text/StaticLayout$Builder;"
                         "setIncludePad" "(Z)Landroid/text/StaticLayout$Builder;"
                         (java-field "includePad" "Z")) "Landroid/text/StaticLayout$Builder;"
                       "setBreakStrategy" "(I)Landroid/text/StaticLayout$Builder;"
                       (java-field "breakStrategy" "I")) "Landroid/text/StaticLayout$Builder;"
                     "setHyphenationFrequency" "(I)Landroid/text/StaticLayout$Builder;"
                     (java-field "hyphenationFrequency" "I")) "Landroid/text/StaticLayout$Builder;"
                   "setJustificationMode" "(I)Landroid/text/StaticLayout$Builder;"
                   (java-field "justificationMode" "I"))))
          (when (dex-if-ne (java-field "maxLines" "I") (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
            (dex-invoke-virtual b "Landroid/text/StaticLayout$Builder;" "setMaxLines"
              "(I)Landroid/text/StaticLayout$Builder;" (java-field "maxLines" "I")))
          (when (dex-if-nez (java-field "ellipsize" "Landroid/text/TextUtils$TruncateAt;"))
            (dex-invoke-virtual
              (dex-invoke-virtual b "Landroid/text/StaticLayout$Builder;" "setEllipsize"
                "(Landroid/text/TextUtils$TruncateAt;)Landroid/text/StaticLayout$Builder;"
                (java-field "ellipsize" "Landroid/text/TextUtils$TruncateAt;"))
              "Landroid/text/StaticLayout$Builder;" "setEllipsizedWidth"
              "(I)Landroid/text/StaticLayout$Builder;" width))
          (java-return (dex-invoke-virtual b "Landroid/text/StaticLayout$Builder;" "build"
                         "()Landroid/text/StaticLayout;"))))))
  (:method "shownHeight" "()I" () (:private)
    (let ((lines (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                   "getLineCount" "()I")))
      (let ((h (if (dex-if-gt lines (java-field "maxLines" "I"))
                 (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                   "getLineTop" "(I)I" (java-field "maxLines" "I"))
                 (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                   "getHeight" "()I"))))
        (when (dex-if-lt lines (java-field "minLines" "I"))
          (setq h (dex-add-int h (dex-mul-int (dex-sub-int (java-field "minLines" "I") lines)
                                   (dex-invoke-virtual this :self "getLineHeight" "()I")))))
        (java-return h))))
  (:method "textWidth" "(Landroid/text/Layout;)I" (l) (:private :static)
    (let ((w (dex-int-to-float 0)))
      (let* ((i 0))
        (java-loop ((dex-if-lt i (dex-invoke-virtual l "Landroid/text/Layout;" "getLineCount" "()I"))
                    (setq i (dex-add-int i 1)))
          (setq w (dex-invoke-static "Ljava/lang/Math;" "max" "(FF)F" w
                    (dex-invoke-virtual l "Landroid/text/Layout;" "getLineWidth" "(I)F" i)))))
      (java-return (dex-double-to-int (dex-invoke-static "Ljava/lang/Math;" "ceil" "(D)D"
                                        (dex-float-to-double w))))))
  (:method "onMeasure" "(II)V" (width-measure-spec height-measure-spec) (:protected)
    (let ((wmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" width-measure-spec)))
      (let ((wsize (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I" width-measure-spec)))
        (let ((hmode (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getMode" "(I)I" height-measure-spec)))
          (let ((hsize (dex-invoke-static "Landroid/view/View$MeasureSpec;" "getSize" "(I)I"
                         height-measure-spec)))
            (let ((pad-h (dex-add-int (dex-invoke-virtual this :self "getCompoundPaddingLeft" "()I")
                           (dex-invoke-virtual this :self "getCompoundPaddingRight" "()I"))))
              (let ((pad-v (dex-add-int (dex-invoke-virtual this :self "getCompoundPaddingTop" "()I")
                             (dex-invoke-virtual this :self "getCompoundPaddingBottom" "()I"))))
                (let ((avail (if (or
                                   (dex-if-eq wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED"
                                                      "I"))
                                   (dex-if-nez (java-field "horizontallyScrolling" "Z")))
                               (dex-div-int (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I") 4)
                               (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0 (dex-sub-int wsize pad-h)))))
                  (setq avail (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" avail
                                (if (dex-if-eq (java-field "maxWidth" "I")
                                      (dex-sget "Ljava/lang/Integer;" "MAX_VALUE" "I"))
                                  avail
                                  (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                    (dex-sub-int (java-field "maxWidth" "I") pad-h)))))
                  (when (dex-if-gtz (java-field "maxEms" "I"))
                    (setq avail (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" avail
                                  (dex-mul-int (java-field "maxEms" "I")
                                    (dex-invoke-virtual this :self "getLineHeight" "()I")))))
                  (let ((t% (dex-invoke-direct this :self "shownText" "()Ljava/lang/CharSequence;")))
                    (when (and
                            (and
                              (and
                                (dex-if-eq (java-field "autoSizeType" "I")
                                  (dex-sget :self "AUTO_SIZE_TEXT_TYPE_UNIFORM" "I"))
                                (dex-if-ne wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")))
                              (dex-if-ne hmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I")))
                            (dex-if-gtz (dex-array-length (java-field "autoSizes" "[I"))))
                      (let ((avail-h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                       (dex-sub-int hsize pad-v))))
                        (let* ((i (dex-sub-int (dex-array-length (java-field "autoSizes" "[I")) 1)))
                          (java-loop ((dex-if-gez i) (setq i (dex-sub-int i 1)))
                            (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                              "Landroid/text/TextPaint;" "setTextSize" "(F)V"
                              (dex-int-to-float (dex-aget (java-field "autoSizes" "[I") i)))
                            (let ((l (dex-invoke-direct this :self "makeLayout"
                                       "(Ljava/lang/CharSequence;I)Landroid/text/Layout;" t% avail)))
                              (when (or
                                      (dex-if-eqz i)
                                      (and
                                        (and
                                          (dex-if-le
                                            (dex-invoke-virtual l "Landroid/text/Layout;" "getHeight" "()I")
                                            avail-h)
                                          (dex-if-le
                                            (dex-invoke-virtual l "Landroid/text/Layout;" "getLineCount" "()I")
                                            (java-field "maxLines" "I")))
                                        (dex-if-le
                                          (dex-invoke-static :self "textWidth" "(Landroid/text/Layout;)I" l)
                                          avail)))
                                (return-from break)))))))
                    (java-set-field "layout" "Landroid/text/Layout;"
                      (dex-invoke-direct this :self "makeLayout"
                        "(Ljava/lang/CharSequence;I)Landroid/text/Layout;" t% avail))
                    (let ((w (dex-add-int
                               (dex-invoke-static :self "textWidth" "(Landroid/text/Layout;)I"
                                 (java-field "layout" "Landroid/text/Layout;")) pad-h)))
                      (let ((h (dex-add-int (dex-invoke-direct this :self "shownHeight" "()I") pad-v)))
                        (when (dex-if-nez (dex-aget-object
                                            (java-field "compound" "[Landroid/graphics/drawable/Drawable;") 0))
                          (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" h
                                    (dex-add-int
                                      (dex-add-int
                                        (dex-invoke-virtual
                                          (dex-invoke-virtual
                                            (dex-aget-object
                                              (java-field "compound" "[Landroid/graphics/drawable/Drawable;")
                                              0) "Landroid/graphics/drawable/Drawable;" "getBounds"
                                            "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "height"
                                          "()I") (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                                      (dex-invoke-virtual this :self "getPaddingBottom" "()I")))))
                        (when (dex-if-nez (dex-aget-object
                                            (java-field "compound" "[Landroid/graphics/drawable/Drawable;") 2))
                          (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" h
                                    (dex-add-int
                                      (dex-add-int
                                        (dex-invoke-virtual
                                          (dex-invoke-virtual
                                            (dex-aget-object
                                              (java-field "compound" "[Landroid/graphics/drawable/Drawable;")
                                              2) "Landroid/graphics/drawable/Drawable;" "getBounds"
                                            "()Landroid/graphics/Rect;") "Landroid/graphics/Rect;" "height"
                                          "()I") (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                                      (dex-invoke-virtual this :self "getPaddingBottom" "()I")))))
                        (setq w (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" w
                                  (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                    (dex-invoke-virtual this :self "getSuggestedMinimumWidth" "()I")
                                    (if (dex-if-gtz (java-field "minEms" "I"))
                                      (dex-add-int
                                        (dex-mul-int (java-field "minEms" "I")
                                          (dex-invoke-virtual this :self "getLineHeight" "()I")) pad-h)
                                      (java-field "minWidth" "I")))))
                        (setq h (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                  (dex-invoke-static "Ljava/lang/Math;" "min" "(II)I" h
                                    (java-field "maxHeight" "I"))
                                  (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I"
                                    (dex-invoke-virtual this :self "getSuggestedMinimumHeight" "()I")
                                    (java-field "minHeight" "I"))))
                        (when (and
                                (dex-if-ne wmode (dex-sget "Landroid/view/View$MeasureSpec;" "UNSPECIFIED" "I"))
                                (dex-if-gt w wsize))
                          (setq w wsize))
                        (dex-invoke-virtual this :self "setMeasuredDimension" "(II)V"
                          (dex-invoke-static "Landroid/view/View;" "resolveSize" "(II)I" w width-measure-spec)
                          (dex-invoke-static "Landroid/view/View;" "resolveSize" "(II)I" h height-measure-spec))
                        (let ((inner (dex-invoke-static "Ljava/lang/Math;" "max" "(II)I" 0
                                       (dex-sub-int (dex-invoke-virtual this :self "getMeasuredWidth" "()I")
                                         pad-h))))
                          (when (and
                                  (dex-if-ne inner avail)
                                  (not (dex-if-nez (java-field "horizontallyScrolling" "Z"))))
                            (java-set-field "layout" "Landroid/text/Layout;"
                              (dex-invoke-direct this :self "makeLayout"
                                "(Ljava/lang/CharSequence;I)Landroid/text/Layout;" t% inner)))))))))))))))
  (:method "getOffsetForPosition" "(FF)I" (x y) (:public)
    (when (dex-if-eqz (java-field "layout" "Landroid/text/Layout;")) (java-return -1))
    (let ((line (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                  "getLineForVertical" "(I)I"
                  (dex-float-to-int (dex-add-float
                                      (dex-sub-float y (dex-int-to-float (dex-invoke-virtual this
                                                                           :self "getTotalPaddingTop" "()I")))
                                      (dex-int-to-float (dex-invoke-virtual this :self "getScrollY" "()I")))))))
      (java-return (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                     "getOffsetForHorizontal" "(IF)I" line
                     (dex-add-float
                       (dex-sub-float x (dex-int-to-float (dex-invoke-virtual this :self "getTotalPaddingLeft"
                                                            "()I")))
                       (dex-int-to-float (dex-invoke-virtual this :self "getScrollX" "()I")))))))
  (:method "onDraw" "(Landroid/graphics/Canvas;)V" (canvas) (:protected)
    (let ((w (dex-invoke-virtual this :self "getWidth" "()I")))
      (let ((h (dex-invoke-virtual this :self "getHeight" "()I")))
        (let ((top (dex-invoke-virtual this :self "getCompoundPaddingTop" "()I")))
          (let ((bottom (dex-sub-int h (dex-invoke-virtual this :self "getCompoundPaddingBottom" "()I"))))
            (let ((left (dex-invoke-virtual this :self "getCompoundPaddingLeft" "()I")))
              (let ((right (dex-sub-int w (dex-invoke-virtual this :self "getCompoundPaddingRight" "()I"))))
                (dex-invoke-direct this :self "drawCompound" "(Landroid/graphics/Canvas;III)V" canvas 0
                  (dex-invoke-virtual this :self "getPaddingLeft" "()I")
                  (dex-add-int top (dex-div-int
                                     (dex-sub-int (dex-sub-int bottom top)
                                       (dex-invoke-direct this :self "height" "(I)I" 0)) 2)))
                (dex-invoke-direct this :self "drawCompound" "(Landroid/graphics/Canvas;III)V" canvas 2
                  (dex-sub-int (dex-sub-int w (dex-invoke-virtual this :self "getPaddingRight" "()I"))
                    (dex-invoke-direct this :self "width" "(I)I" 2))
                  (dex-add-int top (dex-div-int
                                     (dex-sub-int (dex-sub-int bottom top)
                                       (dex-invoke-direct this :self "height" "(I)I" 2)) 2)))
                (dex-invoke-direct this :self "drawCompound" "(Landroid/graphics/Canvas;III)V" canvas 1
                  (dex-add-int left (dex-div-int
                                      (dex-sub-int (dex-sub-int right left)
                                        (dex-invoke-direct this :self "width" "(I)I" 1)) 2))
                  (dex-invoke-virtual this :self "getPaddingTop" "()I"))
                (dex-invoke-direct this :self "drawCompound" "(Landroid/graphics/Canvas;III)V" canvas 3
                  (dex-add-int left (dex-div-int
                                      (dex-sub-int (dex-sub-int right left)
                                        (dex-invoke-direct this :self "width" "(I)I" 3)) 2))
                  (dex-sub-int (dex-sub-int h (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                    (dex-invoke-direct this :self "height" "(I)I" 3)))
                (when (dex-if-eqz (java-field "layout" "Landroid/text/Layout;")) (java-return))
                (let ((show-hint (b2i (and
                                        (and
                                          (dex-if-eqz (dex-invoke-interface
                                                        (java-field "text" "Ljava/lang/CharSequence;")
                                                        "Ljava/lang/CharSequence;" "length" "()I"))
                                          (dex-if-nez (java-field "hint" "Ljava/lang/CharSequence;")))
                                        (dex-if-nez (java-field "hintColors"
                                                      "Landroid/content/res/ColorStateList;"))))))
                  (let ((color (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                                 "Landroid/text/TextPaint;" "getColor" "()I")))
                    (when (dex-if-nez show-hint)
                      (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                        "Landroid/text/TextPaint;" "setColor" "(I)V"
                        (dex-invoke-virtual (java-field "hintColors" "Landroid/content/res/ColorStateList;")
                          "Landroid/content/res/ColorStateList;" "getColorForState" "([II)I"
                          (dex-invoke-virtual this :self "getDrawableState" "()[I")
                          (dex-invoke-virtual (java-field "hintColors" "Landroid/content/res/ColorStateList;")
                            "Landroid/content/res/ColorStateList;" "getDefaultColor" "()I"))))
                    (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "save" "()I")
                    (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "clipRect" "(IIII)Z"
                      (dex-add-int left (dex-invoke-virtual this :self "getScrollX" "()I"))
                      (dex-add-int (dex-invoke-virtual this :self "getPaddingTop" "()I")
                        (dex-invoke-virtual this :self "getScrollY" "()I"))
                      (dex-add-int right (dex-invoke-virtual this :self "getScrollX" "()I"))
                      (dex-add-int (dex-sub-int h (dex-invoke-virtual this :self "getPaddingBottom" "()I"))
                        (dex-invoke-virtual this :self "getScrollY" "()I")))
                    (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "translate" "(FF)V"
                      (dex-int-to-float left)
                      (dex-int-to-float (dex-add-int top (dex-invoke-direct this :self "verticalOffset" "()I"))))
                    (dex-invoke-virtual (java-field "layout" "Landroid/text/Layout;") "Landroid/text/Layout;"
                      "draw" "(Landroid/graphics/Canvas;)V" canvas)
                    (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "restore" "()V")
                    (dex-invoke-virtual (java-field "paint" "Landroid/text/TextPaint;")
                      "Landroid/text/TextPaint;" "setColor" "(I)V" color))))))))))
  (:method "width" "(I)I" (i) (:private)
    (java-return (if (dex-if-nez (dex-aget-object
                                   (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i))
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i)
                       "Landroid/graphics/drawable/Drawable;" "getBounds" "()Landroid/graphics/Rect;")
                     "Landroid/graphics/Rect;" "width" "()I")
                   0)))
  (:method "height" "(I)I" (i) (:private)
    (java-return (if (dex-if-nez (dex-aget-object
                                   (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i))
                   (dex-invoke-virtual
                     (dex-invoke-virtual
                       (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i)
                       "Landroid/graphics/drawable/Drawable;" "getBounds" "()Landroid/graphics/Rect;")
                     "Landroid/graphics/Rect;" "height" "()I")
                   0)))
  (:method "drawCompound" "(Landroid/graphics/Canvas;III)V" (canvas i x y) (:private)
    (let ((d (dex-aget-object (java-field "compound" "[Landroid/graphics/drawable/Drawable;") i)))
      (when (dex-if-eqz d) (java-return))
      (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "save" "()I")
      (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "translate" "(FF)V"
        (dex-int-to-float (dex-sub-int x (dex-iget
                                           (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;"
                                             "getBounds" "()Landroid/graphics/Rect;")
                                           "Landroid/graphics/Rect;" "left" "I")))
        (dex-int-to-float (dex-sub-int y (dex-iget
                                           (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;"
                                             "getBounds" "()Landroid/graphics/Rect;")
                                           "Landroid/graphics/Rect;" "top" "I"))))
      (dex-invoke-virtual d "Landroid/graphics/drawable/Drawable;" "draw" "(Landroid/graphics/Canvas;)V"
        canvas)
      (dex-invoke-virtual canvas "Landroid/graphics/Canvas;" "restore" "()V")))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;")))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NO_FILTERS" "[Landroid/text/InputFilter;"
      (dex-new-array "[Landroid/text/InputFilter;" 0))
    (dex-sput-object :self "APPEARANCE_ATTRS" "[I" (java-array "[I" 16842901 16842903 16842904 16843660))
    (dex-sput-object :self "TEXT_ATTRS" "[I" (java-array "[I" 16842804 16843087 16843088 16842901 16842904)))
  (:method "lambda$setAutoSizeTextTypeUniformWithPresetSizes$0" "(I)Z" (v) (:private :static :synthetic)
    (java-return (b2i (dex-if-gtz v)))))
(java-class "Landroid/widget/TextView$BufferType;"
  (:super "Ljava/lang/Enum;" :access (:public :static :final :enum) :source "android/widget/TextView.java"
    :outer "Landroid/widget/TextView;")
  (:field "NORMAL" "Landroid/widget/TextView$BufferType;" (:public :static :final :enum))
  (:field "SPANNABLE" "Landroid/widget/TextView$BufferType;" (:public :static :final :enum))
  (:field "EDITABLE" "Landroid/widget/TextView$BufferType;" (:public :static :final :enum))
  (:field "$VALUES" "[Landroid/widget/TextView$BufferType;" (:private :static :final :synthetic))
  (:method "<init>" "(Ljava/lang/String;I)V" (%name %ordinal) (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Enum;" "<init>" "(Ljava/lang/String;I)V"))
  (:method "values" "()[Landroid/widget/TextView$BufferType;" () (:public :static)
    :form
    (dex-check-cast "[Landroid/widget/TextView$BufferType;"
      (dex-invoke-virtual (dex-sget-object :self "$VALUES" "[Landroid/widget/TextView$BufferType;")
        "[Landroid/widget/TextView$BufferType;" "clone" "()Ljava/lang/Object;")))
  (:method "valueOf" "(Ljava/lang/String;)Landroid/widget/TextView$BufferType;" (name) (:public :static)
    :form
    (dex-check-cast
      :self (dex-invoke-static "Ljava/lang/Enum;" "valueOf"
              "(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;" (dex-const-class :self) name)))
  (:method "<clinit>" "()V" () (:static :constructor)
    (dex-sput-object :self "NORMAL"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "NORMAL") 0))
    (dex-sput-object :self "SPANNABLE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "SPANNABLE") 1))
    (dex-sput-object :self "EDITABLE"
      :self (java-new :self "(Ljava/lang/String;I)V" (dex-const-string "EDITABLE") 2))
    (let ((%values (dex-new-array "[Landroid/widget/TextView$BufferType;" 3)))
      (dex-aput-object %values 0 (dex-sget-object :self "NORMAL" :self))
      (dex-aput-object %values 1 (dex-sget-object :self "SPANNABLE" :self))
      (dex-aput-object %values 2 (dex-sget-object :self "EDITABLE" :self))
      (dex-sput-object :self "$VALUES" "[Landroid/widget/TextView$BufferType;" %values))))
(java-class "Landroid/widget/TextView$OnEditorActionListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/TextView.java" :outer "Landroid/widget/TextView;")
  (:method "onEditorAction" "(Landroid/widget/TextView;ILandroid/view/KeyEvent;)Z" (v action-id event)
      (:public :abstract)))
(java-class "Landroid/widget/TextView$ChangeWatcher;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/text/TextWatcher;" "Landroid/text/NoCopySpan;")
    :access (:private :final) :source "android/widget/TextView.java" :outer "Landroid/widget/TextView;")
  (:field "this$0" "Landroid/widget/TextView;" (:final :synthetic))
  (:method "<init>" "(Landroid/widget/TextView;)V" (%outer) (:private :constructor)
    (java-set-field "this$0" "Landroid/widget/TextView;" %outer)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "beforeTextChanged" "(Ljava/lang/CharSequence;III)V" (s start count after) (:public)
    (when (dex-if-eq s (dex-iget-object (java-field "this$0" "Landroid/widget/TextView;")
                         "Landroid/widget/TextView;" "text" "Ljava/lang/CharSequence;"))
      (dex-invoke-direct (java-field "this$0" "Landroid/widget/TextView;") "Landroid/widget/TextView;"
        "sendBeforeTextChanged" "(Ljava/lang/CharSequence;III)V" s start count after)))
  (:method "onTextChanged" "(Ljava/lang/CharSequence;III)V" (s start before count) (:public)
    (when (dex-if-eq s (dex-iget-object (java-field "this$0" "Landroid/widget/TextView;")
                         "Landroid/widget/TextView;" "text" "Ljava/lang/CharSequence;"))
      (progn
        (dex-invoke-direct (java-field "this$0" "Landroid/widget/TextView;") "Landroid/widget/TextView;"
          "textChanged" "()V")
        (dex-invoke-direct (java-field "this$0" "Landroid/widget/TextView;") "Landroid/widget/TextView;"
          "sendOnTextChanged" "(Ljava/lang/CharSequence;III)V" s start before count))))
  (:method "afterTextChanged" "(Landroid/text/Editable;)V" (s) (:public)
    (when (dex-if-eq s (dex-iget-object (java-field "this$0" "Landroid/widget/TextView;")
                         "Landroid/widget/TextView;" "text" "Ljava/lang/CharSequence;"))
      (dex-invoke-direct (java-field "this$0" "Landroid/widget/TextView;") "Landroid/widget/TextView;"
        "sendAfterTextChanged" "(Landroid/text/Editable;)V" s))))
(java-class "Landroid/widget/ThemedSpinnerAdapter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/SpinnerAdapter;")
    :access (:public :abstract :interface) :source "android/widget/ThemedSpinnerAdapter.java")
  (:method "setDropDownViewTheme" "(Landroid/content/res/Resources$Theme;)V" (theme) (:public :abstract))
  (:method "getDropDownViewTheme" "()Landroid/content/res/Resources$Theme;" () (:public :abstract)))
(java-class "Landroid/widget/TimePicker;"
  (:super "Landroid/widget/FrameLayout;" :access (:public) :source "android/widget/TimePicker.java")
  (:field "hour" "I" (:private))
  (:field "minute" "I" (:private))
  (:field "is24Hour" "Z" (:private))
  (:field "listener" "Landroid/widget/TimePicker$OnTimeChangedListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/FrameLayout;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "is24Hour" "Z"
      (dex-invoke-static "Landroid/text/format/DateFormat;" "is24HourFormat" "(Landroid/content/Context;)Z"
        (dex-invoke-virtual this :self "getContext" "()Landroid/content/Context;")))
    (let ((c (dex-invoke-static "Ljava/util/Calendar;" "getInstance" "()Ljava/util/Calendar;")))
      (java-set-field "hour" "I"
        (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
          (dex-sget "Ljava/util/Calendar;" "HOUR_OF_DAY" "I")))
      (java-set-field "minute" "I"
        (dex-invoke-virtual c "Ljava/util/Calendar;" "get" "(I)I"
          (dex-sget "Ljava/util/Calendar;" "MINUTE" "I")))))
  (:method "setHour" "(I)V" (hour) (:public)
    (when (and (and (dex-if-gez hour) (dex-if-le hour 23)) (dex-if-ne hour (java-field "hour" "I")))
      (progn (java-set-field "hour" "I" hour) (dex-invoke-direct this :self "changed" "()V"))))
  (:method "getHour" "()I" () (:public) (java-return (java-field "hour" "I")))
  (:method "setMinute" "(I)V" (minute) (:public)
    (when (and (and (dex-if-gez minute) (dex-if-le minute 59)) (dex-if-ne minute (java-field "minute" "I")))
      (progn (java-set-field "minute" "I" minute) (dex-invoke-direct this :self "changed" "()V"))))
  (:method "getMinute" "()I" () (:public) (java-return (java-field "minute" "I")))
  (:method "setCurrentHour" "(Ljava/lang/Integer;)V" (current-hour) (:public)
    (dex-invoke-virtual this :self "setHour" "(I)V"
      (dex-invoke-virtual current-hour "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "getCurrentHour" "()Ljava/lang/Integer;" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                   (java-field "hour" "I"))))
  (:method "setCurrentMinute" "(Ljava/lang/Integer;)V" (current-minute) (:public)
    (dex-invoke-virtual this :self "setMinute" "(I)V"
      (dex-invoke-virtual current-minute "Ljava/lang/Integer;" "intValue" "()I")))
  (:method "getCurrentMinute" "()Ljava/lang/Integer;" () (:public)
    (java-return (dex-invoke-static "Ljava/lang/Integer;" "valueOf" "(I)Ljava/lang/Integer;"
                   (java-field "minute" "I"))))
  (:method "setIs24HourView" "(Ljava/lang/Boolean;)V" (is24-hour-view) (:public)
    (when (dex-if-nez is24-hour-view)
      (java-set-field "is24Hour" "Z"
        (dex-invoke-virtual is24-hour-view "Ljava/lang/Boolean;" "booleanValue" "()Z"))))
  (:method "is24HourView" "()Z" () (:public) (java-return (java-field "is24Hour" "Z")))
  (:method "setOnTimeChangedListener" "(Landroid/widget/TimePicker$OnTimeChangedListener;)V"
      (on-time-changed-listener) (:public)
    (java-set-field "listener" "Landroid/widget/TimePicker$OnTimeChangedListener;" on-time-changed-listener))
  (:method "changed" "()V" () (:private)
    (when (dex-if-nez (java-field "listener" "Landroid/widget/TimePicker$OnTimeChangedListener;"))
      (dex-invoke-interface (java-field "listener" "Landroid/widget/TimePicker$OnTimeChangedListener;")
        "Landroid/widget/TimePicker$OnTimeChangedListener;" "onTimeChanged" "(Landroid/widget/TimePicker;II)V"
        this (java-field "hour" "I") (java-field "minute" "I"))))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/TimePicker$OnTimeChangedListener;"
  (:super "Ljava/lang/Object;" :access (:public :static :abstract :interface)
    :source "android/widget/TimePicker.java" :outer "Landroid/widget/TimePicker;")
  (:method "onTimeChanged" "(Landroid/widget/TimePicker;II)V" (view hour-of-day minute) (:public :abstract)))
(java-class "Landroid/widget/Toast;"
  (:super "Ljava/lang/Object;" :access (:public) :source "android/widget/Toast.java")
  (:field "LENGTH_SHORT" "I" (:public :static :final) 0)
  (:field "LENGTH_LONG" "I" (:public :static :final) 1)
  (:field "text" "Ljava/lang/CharSequence;" (:private))
  (:field "duration" "I" (:private))
  (:field "view" "Landroid/view/View;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V"))
  (:method "makeText" "(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;"
      (context text duration) (:public :static)
    (let ((t% (java-new :self "(Landroid/content/Context;)V" context)))
      (dex-iput-object t% :self "text" "Ljava/lang/CharSequence;" text)
      (dex-iput t% :self "duration" "I" duration)
      (java-return t%)))
  (:method "makeText" "(Landroid/content/Context;II)Landroid/widget/Toast;" (context res-id duration)
      (:public :static)
    (java-return (dex-invoke-static :self "makeText"
                   "(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;" context
                   (dex-invoke-virtual context "Landroid/content/Context;" "getText"
                     "(I)Ljava/lang/CharSequence;" res-id) duration)))
  (:method "show" "()V" () (:public)
    (dex-invoke-static "Landroid/util/Log;" "i" "(Ljava/lang/String;Ljava/lang/String;)I"
      (dex-const-string "Toast")
      (dex-invoke-static "Ljava/lang/String;" "valueOf" "(Ljava/lang/Object;)Ljava/lang/String;"
        (java-field "text" "Ljava/lang/CharSequence;"))))
  (:method "cancel" "()V" () (:public))
  (:method "setText" "(Ljava/lang/CharSequence;)V" (s) (:public)
    (java-set-field "text" "Ljava/lang/CharSequence;" s))
  (:method "setText" "(I)V" (res-id) (:public))
  (:method "setDuration" "(I)V" (duration) (:public) (java-set-field "duration" "I" duration))
  (:method "getDuration" "()I" () (:public) (java-return (java-field "duration" "I")))
  (:method "setGravity" "(III)V" (gravity x-offset y-offset) (:public))
  (:method "setView" "(Landroid/view/View;)V" (view) (:public)
    (java-set-field "view" "Landroid/view/View;" view))
  (:method "getView" "()Landroid/view/View;" () (:public)
    (java-return (java-field "view" "Landroid/view/View;"))))
(java-class "Landroid/widget/ToggleButton;"
  (:super "Landroid/widget/CompoundButton;" :access (:public) :source "android/widget/ToggleButton.java")
  (:field "textOn" "Ljava/lang/CharSequence;" (:private))
  (:field "textOff" "Ljava/lang/CharSequence;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/widget/CompoundButton;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (java-set-field "textOn" "Ljava/lang/CharSequence;" (dex-const-string "ON"))
    (java-set-field "textOff" "Ljava/lang/CharSequence;" (dex-const-string "OFF"))
    (dex-invoke-direct this :self "syncText" "()V"))
  (:method "setChecked" "(Z)V" (checked) (:public)
    (dex-invoke-super this "Landroid/widget/CompoundButton;" "setChecked" "(Z)V" checked)
    (dex-invoke-direct this :self "syncText" "()V"))
  (:method "syncText" "()V" () (:private)
    (let ((t% (if (dex-if-nez (dex-invoke-virtual this :self "isChecked" "()Z"))
                (java-field "textOn" "Ljava/lang/CharSequence;")
                (java-field "textOff" "Ljava/lang/CharSequence;"))))
      (when (dex-if-nez t%) (dex-invoke-virtual this :self "setText" "(Ljava/lang/CharSequence;)V" t%))))
  (:method "getTextOn" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "textOn" "Ljava/lang/CharSequence;")))
  (:method "setTextOn" "(Ljava/lang/CharSequence;)V" (text-on) (:public)
    (java-set-field "textOn" "Ljava/lang/CharSequence;" text-on))
  (:method "getTextOff" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (java-field "textOff" "Ljava/lang/CharSequence;")))
  (:method "setTextOff" "(Ljava/lang/CharSequence;)V" (text-off) (:public)
    (java-set-field "textOff" "Ljava/lang/CharSequence;" text-off))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/VideoView;"
  (:super "Landroid/view/SurfaceView;" :interfaces ("Landroid/widget/MediaController$MediaPlayerControl;")
    :access (:public) :source "android/widget/VideoView.java")
  (:field "MEDIA_ERROR_UNKNOWN" "I" (:private :static :final) 1)
  (:field "MEDIA_ERROR_UNSUPPORTED" "I" (:private :static :final) -1010)
  (:field "uri" "Landroid/net/Uri;" (:private))
  (:field "controller" "Landroid/widget/MediaController;" (:private))
  (:field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;" (:private))
  (:field "onError" "Landroid/media/MediaPlayer$OnErrorListener;" (:private))
  (:method "<init>" "(Landroid/content/Context;)V" (context) (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" context 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;)V" (context attrs)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" context
      attrs 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;I)V" (context attrs def-style-attr)
      (:public :constructor)
    (dex-invoke-direct this :self "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context
      attrs def-style-attr 0))
  (:method "<init>" "(Landroid/content/Context;Landroid/util/AttributeSet;II)V"
      (context attrs def-style-attr def-style-res) (:public :constructor)
    (dex-invoke-direct this "Landroid/view/SurfaceView;" "<init>"
      "(Landroid/content/Context;Landroid/util/AttributeSet;II)V" context attrs def-style-attr def-style-res)
    (dex-invoke-virtual this :self "setFocusable" "(Z)V" 1)
    (dex-invoke-virtual this :self "setFocusableInTouchMode" "(Z)V" 1))
  (:method "resolveAdjustedSize" "(II)I" (desired-size measure-spec) (:public)
    (java-return (dex-invoke-static "Landroid/view/View;" "getDefaultSize" "(II)I" desired-size measure-spec)))
  (:method "setVideoPath" "(Ljava/lang/String;)V" (path) (:public)
    (dex-invoke-virtual this :self "setVideoURI" "(Landroid/net/Uri;)V"
      (dex-invoke-static "Landroid/net/Uri;" "parse" "(Ljava/lang/String;)Landroid/net/Uri;" path)))
  (:method "setVideoURI" "(Landroid/net/Uri;)V" (uri) (:public)
    (dex-invoke-virtual this :self "setVideoURI" "(Landroid/net/Uri;Ljava/util/Map;)V" uri 0))
  (:method "setVideoURI" "(Landroid/net/Uri;Ljava/util/Map;)V" (uri headers) (:public)
    (java-set-field "uri" "Landroid/net/Uri;" uri)
    (when (dex-if-nez uri)
      (dex-invoke-virtual this :self "post" "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "failOpen" "()V") this))))
  (:method "failOpen" "()V" () (:private)
    (when (dex-if-eqz (java-field "uri" "Landroid/net/Uri;")) (java-return))
    (dex-invoke-static "Landroid/util/Log;" "w" "(Ljava/lang/String;Ljava/lang/String;)I"
      (dex-const-string "VideoView")
      (java-string "Unable to play video: " ("Ljava/lang/Object;" (java-field "uri" "Landroid/net/Uri;"))
        ": no media player"))
    (when (and
            (dex-if-nez (java-field "onError" "Landroid/media/MediaPlayer$OnErrorListener;"))
            (dex-if-nez (dex-invoke-interface
                          (java-field "onError" "Landroid/media/MediaPlayer$OnErrorListener;")
                          "Landroid/media/MediaPlayer$OnErrorListener;" "onError"
                          "(Landroid/media/MediaPlayer;II)Z" 0 (dex-sget :self "MEDIA_ERROR_UNKNOWN" "I")
                          (dex-sget :self "MEDIA_ERROR_UNSUPPORTED" "I"))))
      (java-return))
    (when (dex-if-nez (java-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;"))
      (dex-invoke-interface (java-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;")
        "Landroid/media/MediaPlayer$OnCompletionListener;" "onCompletion" "(Landroid/media/MediaPlayer;)V" 0)))
  (:method "setAudioFocusRequest" "(I)V" (focus-gain) (:public))
  (:method "stopPlayback" "()V" () (:public) (java-set-field "uri" "Landroid/net/Uri;" 0))
  (:method "setMediaController" "(Landroid/widget/MediaController;)V" (controller) (:public)
    (when (dex-if-nez (java-field "controller" "Landroid/widget/MediaController;"))
      (dex-invoke-virtual (java-field "controller" "Landroid/widget/MediaController;")
        "Landroid/widget/MediaController;" "hide" "()V"))
    (java-set-field "controller" "Landroid/widget/MediaController;" controller)
    (when (dex-if-nez controller)
      (progn
        (dex-invoke-virtual controller "Landroid/widget/MediaController;" "setMediaPlayer"
          "(Landroid/widget/MediaController$MediaPlayerControl;)V" this)
        (dex-invoke-virtual controller "Landroid/widget/MediaController;" "setAnchorView"
          "(Landroid/view/View;)V" this))))
  (:method "setOnPreparedListener" "(Landroid/media/MediaPlayer$OnPreparedListener;)V" (l) (:public))
  (:method "setOnCompletionListener" "(Landroid/media/MediaPlayer$OnCompletionListener;)V" (l) (:public)
    (java-set-field "onCompletion" "Landroid/media/MediaPlayer$OnCompletionListener;" l))
  (:method "setOnErrorListener" "(Landroid/media/MediaPlayer$OnErrorListener;)V" (l) (:public)
    (java-set-field "onError" "Landroid/media/MediaPlayer$OnErrorListener;" l))
  (:method "setOnInfoListener" "(Landroid/media/MediaPlayer$OnInfoListener;)V" (l) (:public))
  (:method "onTouchEvent" "(Landroid/view/MotionEvent;)Z" (ev) (:public)
    (when (and
            (dex-if-eq (dex-invoke-virtual ev "Landroid/view/MotionEvent;" "getActionMasked" "()I")
              (dex-sget "Landroid/view/MotionEvent;" "ACTION_DOWN" "I"))
            (dex-if-nez (java-field "controller" "Landroid/widget/MediaController;")))
      (if (dex-if-nez (dex-invoke-virtual (java-field "controller" "Landroid/widget/MediaController;")
                        "Landroid/widget/MediaController;" "isShowing" "()Z"))
        (dex-invoke-virtual (java-field "controller" "Landroid/widget/MediaController;")
          "Landroid/widget/MediaController;" "hide" "()V")
        (dex-invoke-virtual (java-field "controller" "Landroid/widget/MediaController;")
          "Landroid/widget/MediaController;" "show" "()V")))
    (java-return (dex-invoke-super this "Landroid/view/SurfaceView;" "onTouchEvent"
                   "(Landroid/view/MotionEvent;)Z" ev)))
  (:method "start" "()V" () (:public))
  (:method "pause" "()V" () (:public))
  (:method "suspend" "()V" () (:public))
  (:method "resume" "()V" () (:public)
    (when (dex-if-nez (java-field "uri" "Landroid/net/Uri;"))
      (dex-invoke-virtual this :self "post" "(Ljava/lang/Runnable;)Z"
        (dex-invoke-custom "Ljava/lang/Runnable;" "run" "()V" (:invoke-virtual :self "failOpen" "()V") this))))
  (:method "getDuration" "()I" () (:public) (java-return -1))
  (:method "getCurrentPosition" "()I" () (:public) (java-return 0))
  (:method "seekTo" "(I)V" (msec) (:public))
  (:method "isPlaying" "()Z" () (:public) (java-return 0))
  (:method "getBufferPercentage" "()I" () (:public) (java-return 0))
  (:method "canPause" "()Z" () (:public) (java-return 0))
  (:method "canSeekBackward" "()Z" () (:public) (java-return 0))
  (:method "canSeekForward" "()Z" () (:public) (java-return 0))
  (:method "getAudioSessionId" "()I" () (:public) (java-return 0))
  (:method "getAccessibilityClassName" "()Ljava/lang/CharSequence;" () (:public)
    (java-return (dex-invoke-virtual (dex-const-class :self) "Ljava/lang/Class;" "getName"
                   "()Ljava/lang/String;"))))
(java-class "Landroid/widget/WrapperListAdapter;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/widget/ListAdapter;")
    :access (:public :abstract :interface) :source "android/widget/WrapperListAdapter.java")
  (:method "getWrappedAdapter" "()Landroid/widget/ListAdapter;" () (:public :abstract)))
(java-class "Landroid/widget/inline/InlinePresentationSpec;"
  (:super "Ljava/lang/Object;" :interfaces ("Landroid/os/Parcelable;") :access (:public :final)
    :source "android/widget/inline/InlinePresentationSpec.java")
  (:field "min" "Landroid/util/Size;" (:private :final))
  (:field "max" "Landroid/util/Size;" (:private :final))
  (:field "style" "Landroid/os/Bundle;" (:private :final))
  (:method "<init>" "(Landroid/util/Size;Landroid/util/Size;Landroid/os/Bundle;)V" (min max style)
      (:private :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "min" "Landroid/util/Size;" min)
    (java-set-field "max" "Landroid/util/Size;" max)
    (java-set-field "style" "Landroid/os/Bundle;" style))
  (:method "getMinSize" "()Landroid/util/Size;" () (:public)
    (java-return (java-field "min" "Landroid/util/Size;")))
  (:method "getMaxSize" "()Landroid/util/Size;" () (:public)
    (java-return (java-field "max" "Landroid/util/Size;")))
  (:method "getStyle" "()Landroid/os/Bundle;" () (:public)
    (java-return (java-field "style" "Landroid/os/Bundle;")))
  (:method "describeContents" "()I" () (:public) (java-return 0))
  (:method "writeToParcel" "(Landroid/os/Parcel;I)V" (dest flags) (:public)
    (dex-invoke-virtual dest "Landroid/os/Parcel;" "writeValue" "(Ljava/lang/Object;)V" this)))
(java-class "Landroid/widget/inline/InlinePresentationSpec$Builder;"
  (:super "Ljava/lang/Object;" :access (:public :static :final)
    :source "android/widget/inline/InlinePresentationSpec.java"
    :outer "Landroid/widget/inline/InlinePresentationSpec;")
  (:field "min" "Landroid/util/Size;" (:private :final))
  (:field "max" "Landroid/util/Size;" (:private :final))
  (:field "style" "Landroid/os/Bundle;" (:private))
  (:method "<init>" "(Landroid/util/Size;Landroid/util/Size;)V" (min-size max-size) (:public :constructor)
    (dex-invoke-direct this "Ljava/lang/Object;" "<init>" "()V")
    (java-set-field "style" "Landroid/os/Bundle;"
      (dex-sget-object "Landroid/os/Bundle;" "EMPTY" "Landroid/os/Bundle;"))
    (java-set-field "min" "Landroid/util/Size;" min-size)
    (java-set-field "max" "Landroid/util/Size;" max-size))
  (:method "setStyle" "(Landroid/os/Bundle;)Landroid/widget/inline/InlinePresentationSpec$Builder;" (style)
      (:public)
    (java-set-field "style" "Landroid/os/Bundle;" style)
    (java-return this))
  (:method "build" "()Landroid/widget/inline/InlinePresentationSpec;" () (:public)
    (java-return (java-new "Landroid/widget/inline/InlinePresentationSpec;"
                   "(Landroid/util/Size;Landroid/util/Size;Landroid/os/Bundle;)V"
                   (java-field "min" "Landroid/util/Size;") (java-field "max" "Landroid/util/Size;")
                   (java-field "style" "Landroid/os/Bundle;")))))
