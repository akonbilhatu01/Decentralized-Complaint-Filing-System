(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-ALREADY-VOTED (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-UNAUTHORIZED (err u104))
(define-constant ERR-ESCALATION-FAILED (err u105))

(define-constant ERR-INVALID-RATING (err u106))
(define-constant ERR-FEEDBACK-EXISTS (err u107))
(define-constant ERR-PROVIDER-EXISTS (err u108))

(define-data-var complaint-counter uint u0)
(define-data-var dao-threshold uint u5)
(define-data-var escalation-period uint u1008)

(define-map complaints
  uint
  {
    service-type: (string-ascii 50),
    description: (string-ascii 500),
    location: (string-ascii 100),
    severity: uint,
    status: (string-ascii 20),
    filed-at: uint,
    escalated-at: (optional uint),
    resolved-at: (optional uint),
    vote-count: uint,
    anonymous-id: (buff 32)
  }
)

(define-map complaint-votes
  { complaint-id: uint, voter: principal }
  bool
)

(define-map dao-members
  principal
  { active: bool, joined-at: uint }
)

(define-map service-categories
  (string-ascii 50)
  { active: bool, complaint-count: uint }
)

(define-public (initialize-categories)
  (begin
    (map-set service-categories "healthcare" { active: true, complaint-count: u0 })
    (map-set service-categories "education" { active: true, complaint-count: u0 })
    (map-set service-categories "transportation" { active: true, complaint-count: u0 })
    (map-set service-categories "utilities" { active: true, complaint-count: u0 })
    (map-set service-categories "sanitation" { active: true, complaint-count: u0 })
    (map-set service-categories "law-enforcement" { active: true, complaint-count: u0 })
    (ok true)
  )
)

(define-public (file-complaint 
  (service-type (string-ascii 50))
  (description (string-ascii 500))
  (location (string-ascii 100))
  (severity uint)
  (anonymous-seed (buff 32))
)
  (let 
    (
      (complaint-id (+ (var-get complaint-counter) u1))
      (current-block stacks-block-height)
      (anonymous-id (hash160 (concat anonymous-seed (unwrap-panic (get-stacks-block-info? id-header-hash current-block)))))
    )
    (map-set complaints complaint-id
      {
        service-type: service-type,
        description: description,
        location: location,
        severity: severity,
        status: "filed",
        filed-at: current-block,
        escalated-at: none,
        resolved-at: none,
        vote-count: u0,
        anonymous-id: anonymous-id
      }
    )
    (var-set complaint-counter complaint-id)
    (update-category-count service-type)
    (print { event: "complaint-filed", complaint-id: complaint-id, service-type: service-type })
    (ok complaint-id)
  )
)

(define-public (vote-for-escalation (complaint-id uint))
  (let 
    (
      (complaint (unwrap! (map-get? complaints complaint-id) ERR-NOT-FOUND))
      (voter-key { complaint-id: complaint-id, voter: tx-sender })
    )
    (asserts! (is-none (map-get? complaint-votes voter-key)) ERR-ALREADY-VOTED)
    (asserts! (is-eq (get status complaint) "filed") ERR-INVALID-STATUS)
    (map-set complaint-votes voter-key true)
    (let ((new-vote-count (+ (get vote-count complaint) u1)))
      (map-set complaints complaint-id (merge complaint { vote-count: new-vote-count }))
      (if (>= new-vote-count (var-get dao-threshold))
        (escalate-complaint complaint-id)
        (ok true)
      )
    )
  )
)

(define-public (join-dao)
  (begin
    (map-set dao-members tx-sender { active: true, joined-at: stacks-block-height })
    (ok true)
  )
)

(define-public (resolve-complaint (complaint-id uint))
  (let 
    (
      (complaint (unwrap! (map-get? complaints complaint-id) ERR-NOT-FOUND))
      (member (map-get? dao-members tx-sender))
    )
    (asserts! (is-some member) ERR-UNAUTHORIZED)
    (asserts! (get active (unwrap-panic member)) ERR-UNAUTHORIZED)
    (map-set complaints complaint-id 
      (merge complaint { 
        status: "resolved", 
        resolved-at: (some stacks-block-height) 
      })
    )
    (print { event: "complaint-resolved", complaint-id: complaint-id })
    (ok true)
  )
)

(define-public (update-dao-threshold (new-threshold uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set dao-threshold new-threshold)
    (ok true)
  )
)

(define-public (update-escalation-period (new-period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set escalation-period new-period)
    (ok true)
  )
)

(define-private (escalate-complaint (complaint-id uint))
  (let 
    (
      (complaint (unwrap! (map-get? complaints complaint-id) ERR-NOT-FOUND))
    )
    (map-set complaints complaint-id 
      (merge complaint { 
        status: "escalated", 
        escalated-at: (some stacks-block-height) 
      })
    )
    (print { event: "complaint-escalated", complaint-id: complaint-id })
    (ok true)
  )
)

(define-private (update-category-count (service-type (string-ascii 50)))
  (let 
    (
      (category (default-to { active: false, complaint-count: u0 } (map-get? service-categories service-type)))
    )
    (map-set service-categories service-type 
      (merge category { complaint-count: (+ (get complaint-count category) u1) })
    )
  )
)

(define-read-only (get-complaint (complaint-id uint))
  (map-get? complaints complaint-id)
)

(define-read-only (get-complaint-count)
  (var-get complaint-counter)
)

(define-read-only (get-dao-threshold)
  (var-get dao-threshold)
)

(define-read-only (get-escalation-period)
  (var-get escalation-period)
)

(define-read-only (get-category-stats (service-type (string-ascii 50)))
  (map-get? service-categories service-type)
)

(define-read-only (is-dao-member (user principal))
  (match (map-get? dao-members user)
    member (get active member)
    false
  )
)

(define-read-only (has-voted (complaint-id uint) (voter principal))
  (is-some (map-get? complaint-votes { complaint-id: complaint-id, voter: voter }))
)

(define-read-only (get-complaints-by-status (status (string-ascii 20)))
  (ok status)
) 
 

(define-map service-providers
  { category: (string-ascii 50), provider-id: (string-ascii 100) }
  { 
    name: (string-ascii 200),
    reputation-score: uint,
    total-feedback: uint,
    registered-at: uint,
    active: bool
  }
)

(define-map complaint-feedback
  { complaint-id: uint, submitter: principal }
  {
    rating: uint,
    response-time: uint,
    quality-notes: (string-ascii 300),
    submitted-at: uint
  }
)

(define-public (register-service-provider 
  (category (string-ascii 50))
  (provider-id (string-ascii 100))
  (name (string-ascii 200))
)
  (let ((provider-key { category: category, provider-id: provider-id }))
    (asserts! (is-none (map-get? service-providers provider-key)) ERR-PROVIDER-EXISTS)
    (map-set service-providers provider-key
      {
        name: name,
        reputation-score: u300,
        total-feedback: u0,
        registered-at: stacks-block-height,
        active: true
      }
    )
    (print { event: "provider-registered", category: category, provider-id: provider-id })
    (ok true)
  )
)

(define-public (submit-feedback
  (complaint-id uint)
  (rating uint)
  (response-time uint)
  (quality-notes (string-ascii 300))
)
  (let 
    (
      (complaint (unwrap! (map-get? complaints complaint-id) ERR-NOT-FOUND))
      (feedback-key { complaint-id: complaint-id, submitter: tx-sender })
    )
    (asserts! (and (>= rating u1) (<= rating u5)) ERR-INVALID-RATING)
    (asserts! (is-eq (get status complaint) "resolved") ERR-INVALID-STATUS)
    (asserts! (is-none (map-get? complaint-feedback feedback-key)) ERR-FEEDBACK-EXISTS)
    (map-set complaint-feedback feedback-key
      {
        rating: rating,
        response-time: response-time,
        quality-notes: quality-notes,
        submitted-at: stacks-block-height
      }
    )
    (print { event: "feedback-submitted", complaint-id: complaint-id, rating: rating })
    (ok true)
  )
)

(define-read-only (get-provider-reputation (category (string-ascii 50)) (provider-id (string-ascii 100)))
  (map-get? service-providers { category: category, provider-id: provider-id })
)

(define-read-only (get-complaint-feedback (complaint-id uint) (submitter principal))
  (map-get? complaint-feedback { complaint-id: complaint-id, submitter: submitter })
)