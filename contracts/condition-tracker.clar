
;; title: condition-tracker
;; version: 1.0
;; summary: Infrastructure Condition Assessment Platform
;; description: Tracks infrastructure assessments with scoring and remediation tracking

;; constants
(define-constant ERR-NOT-AUTHORIZED u100)
(define-constant ERR-INVALID-SCORE u101)
(define-constant ERR-ASSESSMENT-NOT-FOUND u102)

;; data vars
(define-data-var assessment-counter uint u0)

;; data maps
(define-map infrastructure-assessments
  { assessment-id: uint }
  { location: (string-ascii 100),
    condition-score: uint,
    assessment-date: uint,
    remediation-needed: bool,
    assessor: principal,
    notes: (string-ascii 256)
  }
)

(define-map remediation-plans
  { assessment-id: uint }
  { priority-level: uint,
    estimated-cost: uint,
    timeline-weeks: uint,
    status: (string-ascii 20)
  }
)

;; public functions
(define-public (submit-assessment (location (string-ascii 100)) (score uint) (remediation bool) (notes (string-ascii 256)))
  (let ((assessment-id (var-get assessment-counter)))
    (if (and (>= score u0) (<= score u100))
      (begin
        (map-set infrastructure-assessments
          { assessment-id: assessment-id }
          { location: location,
            condition-score: score,
            assessment-date: u0,
            remediation-needed: remediation,
            assessor: tx-sender,
            notes: notes
          }
        )
        (var-set assessment-counter (+ assessment-id u1))
        (ok assessment-id)
      )
      (err ERR-INVALID-SCORE)
    )
  )
)

(define-public (create-remediation-plan (assessment-id uint) (priority uint) (cost uint) (weeks uint))
  (let ((assessment (map-get? infrastructure-assessments { assessment-id: assessment-id })))
    (if (is-some assessment)
      (begin
        (map-set remediation-plans
          { assessment-id: assessment-id }
          { priority-level: priority,
            estimated-cost: cost,
            timeline-weeks: weeks,
            status: "pending"
          }
        )
        (ok true)
      )
      (err ERR-ASSESSMENT-NOT-FOUND)
    )
  )
)

;; read only functions
(define-read-only (get-assessment (assessment-id uint))
  (map-get? infrastructure-assessments { assessment-id: assessment-id })
)

(define-read-only (get-remediation-plan (assessment-id uint))
  (map-get? remediation-plans { assessment-id: assessment-id })
)

(define-read-only (get-total-assessments)
  (var-get assessment-counter)
)

