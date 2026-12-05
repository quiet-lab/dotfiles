; extends

; Markdown в комментариях документации Rust. Строки `///` одного файла разбираются как один
; документ Markdown (injection.combined), иначе блоки кода и списки не распознаются; внутренние
; (`//!`) и внешние (`///`) комментарии — раздельные документы, чтобы они не склеивались друг с другом.
((line_comment
  inner: (inner_doc_comment_marker)
  doc: (doc_comment) @injection.content)
  (#set! injection.language "markdown")
  (#set! injection.combined))

((line_comment
  outer: (outer_doc_comment_marker)
  doc: (doc_comment) @injection.content)
  (#set! injection.language "markdown")
  (#set! injection.combined))

; Блочные комментарии документации — каждый свой документ.
(block_comment
  doc: (doc_comment) @injection.content
  (#set! injection.language "markdown"))
