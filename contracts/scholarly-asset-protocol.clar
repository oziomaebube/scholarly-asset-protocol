;; scholarly-asset-management-core
;; Enables secure cataloging and controlled access to scholarly publications on blockchain infrastructure

;; Protocol Configuration Constants
(define-constant PROTOCOL_GUARDIAN tx-sender)
(define-constant FORBIDDEN_OPERATION_ERROR (err u305))
(define-constant INVALID_CREDENTIALS_ERROR (err u300))
(define-constant MANUSCRIPT_NOT_FOUND_ERROR (err u301))
(define-constant DUPLICATE_MANUSCRIPT_ERROR (err u302))
(define-constant MALFORMED_TITLE_ERROR (err u303))
(define-constant INVALID_FILESIZE_ERROR (err u304))

;; Global Sequence Tracker
(define-data-var manuscript-counter uint u0)

;; Core Data Architecture
(define-map quantum-manuscripts
  { manuscript-identifier: uint }
  {
    document-title: (string-ascii 80),
    document-creator: principal,
    file-dimensions: uint,
    registration-height: uint,
    content-summary: (string-ascii 256),
    classification-tags: (list 8 (string-ascii 40))
  }
)

;; Permission Control Matrix
(define-map authorization-ledger
  { manuscript-identifier: uint, academic-user: principal }
  { viewing-permitted: bool }
)

;; Document Existence Verification
(define-private (manuscript-registered (manuscript-identifier uint))
  (is-some (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }))
)

;; Tag Format Validation Logic
(define-private (valid-classification-tag (tag (string-ascii 40)))
  (and 
    (> (len tag) u0)
    (< (len tag) u41)
  )
)

;; Comprehensive Tag List Validation
(define-private (validate-tag-collection (tags (list 8 (string-ascii 40))))
  (and
    (> (len tags) u0)
    (<= (len tags) u8)
    (is-eq (len (filter valid-classification-tag tags)) (len tags))
  )
)

;; Ownership Verification Protocol
(define-private (verify-manuscript-ownership (manuscript-identifier uint) (creator principal))
  (match (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier })
    document-record (is-eq (get document-creator document-record) creator)
    false
  )
)

;; File Size Retrieval Function
(define-private (extract-file-dimensions (manuscript-identifier uint))
  (default-to u0 
    (get file-dimensions 
      (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier })
    )
  )
)

;; Submission Validation Framework
(define-public (validate-manuscript-submission (title (string-ascii 80)) (dimensions uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (begin
    ;; Title format verification
    (asserts! (> (len title) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len title) u81) MALFORMED_TITLE_ERROR)

    ;; File size boundary checks
    (asserts! (> dimensions u0) INVALID_FILESIZE_ERROR)
    (asserts! (< dimensions u2000000000) INVALID_FILESIZE_ERROR)

    ;; Summary length constraints
    (asserts! (> (len summary) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len summary) u257) MALFORMED_TITLE_ERROR)

    ;; Tag structure validation
    (asserts! (validate-tag-collection tags) MALFORMED_TITLE_ERROR)

    ;; Validation successful
    (ok true)
  )
)

;; Primary Registration Interface
(define-public (initialize-manuscript-entry (title (string-ascii 80)) (dimensions uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (let
    (
      (manuscript-identifier (+ (var-get manuscript-counter) u1))
    )
    ;; Parameter validation sequence
    (asserts! (> (len title) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len title) u81) MALFORMED_TITLE_ERROR)
    (asserts! (> dimensions u0) INVALID_FILESIZE_ERROR)
    (asserts! (< dimensions u2000000000) INVALID_FILESIZE_ERROR)
    (asserts! (> (len summary) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len summary) u257) MALFORMED_TITLE_ERROR)
    (asserts! (validate-tag-collection tags) MALFORMED_TITLE_ERROR)

    ;; Document metadata registration
    (map-insert quantum-manuscripts
      { manuscript-identifier: manuscript-identifier }
      {
        document-title: title,
        document-creator: tx-sender,
        file-dimensions: dimensions,
        registration-height: block-height,
        content-summary: summary,
        classification-tags: tags
      }
    )

    ;; Creator access permission establishment
    (map-insert authorization-ledger
      { manuscript-identifier: manuscript-identifier, academic-user: tx-sender }
      { viewing-permitted: true }
    )

    ;; Counter increment operation
    (var-set manuscript-counter manuscript-identifier)
    (ok manuscript-identifier)
  )
)

;; Alternative Registration Implementation
(define-public (enroll-academic-document (title (string-ascii 80)) (dimensions uint) (summary (string-ascii 256)) (tags (list 8 (string-ascii 40))))
  (let
    (
      (manuscript-identifier (+ (var-get manuscript-counter) u1))
    )
    ;; Input validation protocol
    (asserts! (> (len title) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len title) u81) MALFORMED_TITLE_ERROR)
    (asserts! (> dimensions u0) INVALID_FILESIZE_ERROR)
    (asserts! (< dimensions u2000000000) INVALID_FILESIZE_ERROR)
    (asserts! (> (len summary) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len summary) u257) MALFORMED_TITLE_ERROR)
    (asserts! (validate-tag-collection tags) MALFORMED_TITLE_ERROR)

    ;; Manuscript catalog insertion
    (map-insert quantum-manuscripts
      { manuscript-identifier: manuscript-identifier }
      {
        document-title: title,
        document-creator: tx-sender,
        file-dimensions: dimensions,
        registration-height: block-height,
        content-summary: summary,
        classification-tags: tags
      }
    )

    ;; Access control initialization
    (map-insert authorization-ledger
      { manuscript-identifier: manuscript-identifier, academic-user: tx-sender }
      { viewing-permitted: true }
    )

    ;; Global counter update
    (var-set manuscript-counter manuscript-identifier)
    (ok manuscript-identifier)
  )
)

;; Document Modification Interface
(define-public (revise-manuscript-details (manuscript-identifier uint) (updated-title (string-ascii 80)) (updated-dimensions uint) (updated-summary (string-ascii 256)) (updated-tags (list 8 (string-ascii 40))))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    ;; Document existence verification
    (asserts! (manuscript-registered manuscript-identifier) MANUSCRIPT_NOT_FOUND_ERROR)
    ;; Creator authorization check
    (asserts! (is-eq (get document-creator document-record) tx-sender) FORBIDDEN_OPERATION_ERROR)

    ;; Updated metadata validation
    (asserts! (> (len updated-title) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len updated-title) u81) MALFORMED_TITLE_ERROR)
    (asserts! (> updated-dimensions u0) INVALID_FILESIZE_ERROR)
    (asserts! (< updated-dimensions u2000000000) INVALID_FILESIZE_ERROR)
    (asserts! (> (len updated-summary) u0) MALFORMED_TITLE_ERROR)
    (asserts! (< (len updated-summary) u257) MALFORMED_TITLE_ERROR)
    (asserts! (validate-tag-collection updated-tags) MALFORMED_TITLE_ERROR)

    ;; Record update execution
    (map-set quantum-manuscripts
      { manuscript-identifier: manuscript-identifier }
      (merge document-record { 
        document-title: updated-title, 
        file-dimensions: updated-dimensions, 
        content-summary: updated-summary, 
        classification-tags: updated-tags 
      })
    )
    (ok true)
  )
)

;; Document Removal Protocol
(define-public (eliminate-manuscript-record (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    ;; Record existence confirmation
    (asserts! (manuscript-registered manuscript-identifier) MANUSCRIPT_NOT_FOUND_ERROR)
    ;; Authorization verification
    (asserts! (is-eq (get document-creator document-record) tx-sender) FORBIDDEN_OPERATION_ERROR)

    ;; Manuscript deletion execution
    (map-delete quantum-manuscripts { manuscript-identifier: manuscript-identifier })
    (ok true)
  )
)

;; Summary Extraction Function
(define-public (extract-manuscript-summary (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    (ok (get content-summary document-record))
  )
)

;; Minimal Data Retrieval
(define-public (fetch-manuscript-essentials (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    ;; Core identification data only
    (ok {
      document-title: (get document-title document-record),
      document-creator: (get document-creator document-record)
    })
  )
)

;; Basic Information Retrieval
(define-public (obtain-manuscript-fundamentals (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    ;; Essential metadata extraction
    (ok {
      document-title: (get document-title document-record),
      document-creator: (get document-creator document-record),
      file-dimensions: (get file-dimensions document-record)
    })
  )
)

;; Interface Display Generation
(define-public (construct-manuscript-interface (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    ;; Interface data structure assembly
    (ok {
      interface-header: "Quantum Manuscript Details",
      document-title: (get document-title document-record),
      document-creator: (get document-creator document-record),
      content-summary: (get content-summary document-record),
      classification-tags: (get classification-tags document-record)
    })
  )
)

;; Presentation View Generator
(define-public (assemble-manuscript-presentation (manuscript-identifier uint))
  (let
    (
      (document-record (unwrap! (map-get? quantum-manuscripts { manuscript-identifier: manuscript-identifier }) MANUSCRIPT_NOT_FOUND_ERROR))
    )
    ;; Complete presentation data compilation
    (ok {
      title: (get document-title document-record),
      author: (get document-creator document-record),
      size: (get file-dimensions document-record),
      abstract: (get content-summary document-record),
      keywords: (get classification-tags document-record)
    })
  )
)

