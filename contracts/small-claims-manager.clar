;; title: small-claims-manager
;; version: 1.0.0
;; summary: Process case filings, schedule hearings, track service of process, record judgments, and coordinate payment collections
;; description: Legal services platform streamlining small claims submissions, hearing scheduling, and judgment collection tracking

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-case-not-found (err u102))
(define-constant err-hearing-not-found (err u103))
(define-constant err-service-not-found (err u104))
(define-constant err-judgment-not-found (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-invalid-amount (err u107))
(define-constant err-already-exists (err u108))
(define-constant err-service-not-complete (err u109))
(define-constant err-hearing-required (err u110))
(define-constant err-payment-exceeds-balance (err u111))

;; Case status constants
(define-constant status-filed u1)
(define-constant status-service-pending u2)
(define-constant status-service-complete u3)
(define-constant status-hearing-scheduled u4)
(define-constant status-hearing-complete u5)
(define-constant status-judgment-entered u6)
(define-constant status-payment-pending u7)
(define-constant status-partially-paid u8)
(define-constant status-satisfied u9)
(define-constant status-closed u10)

;; Service status constants
(define-constant service-attempted u1)
(define-constant service-completed u2)
(define-constant service-failed u3)

;; Hearing outcome constants
(define-constant outcome-pending u1)
(define-constant outcome-plaintiff-favor u2)
(define-constant outcome-defendant-favor u3)
(define-constant outcome-dismissed u4)
(define-constant outcome-settled u5)

;; Data Variables
(define-data-var case-counter uint u0)
(define-data-var hearing-counter uint u0)
(define-data-var service-counter uint u0)
(define-data-var judgment-counter uint u0)
(define-data-var payment-counter uint u0)

;; Data Maps

;; Cases map
(define-map cases
  { case-id: uint }
  {
    claimant: principal,
    defendant: principal,
    claim-amount: uint,
    description: (string-ascii 500),
    filing-date: uint,
    status: uint,
    case-number: (string-ascii 50)
  }
)

;; Hearings map
(define-map hearings
  { hearing-id: uint }
  {
    case-id: uint,
    hearing-date: uint,
    location: (string-ascii 200),
    outcome: uint,
    notes: (string-ascii 500)
  }
)

;; Service of process map
(define-map service-records
  { service-id: uint }
  {
    case-id: uint,
    service-date: uint,
    method: (string-ascii 100),
    recipient: principal,
    status: uint,
    notes: (string-ascii 300)
  }
)

;; Judgments map
(define-map judgments
  { judgment-id: uint }
  {
    case-id: uint,
    judgment-amount: uint,
    payment-terms: (string-ascii 300),
    judgment-date: uint,
    balance-remaining: uint
  }
)

;; Payments map
(define-map payments
  { payment-id: uint }
  {
    judgment-id: uint,
    case-id: uint,
    payment-amount: uint,
    payment-date: uint,
    payment-method: (string-ascii 100)
  }
)

;; Case to hearing mapping
(define-map case-hearings
  { case-id: uint }
  { hearing-id: uint }
)

;; Case to judgment mapping
(define-map case-judgments
  { case-id: uint }
  { judgment-id: uint }
)

;; Authorization map
(define-map authorized-clerks
  { clerk: principal }
  { authorized: bool, role: (string-ascii 50) }
)

;; Public Functions

;; File a new case
(define-public (file-case (defendant principal) (claim-amount uint) (description (string-ascii 500)) (case-number (string-ascii 50)))
  (let
    (
      (case-id (+ (var-get case-counter) u1))
    )
    (asserts! (> claim-amount u0) err-invalid-amount)
    (map-set cases
      { case-id: case-id }
      {
        claimant: tx-sender,
        defendant: defendant,
        claim-amount: claim-amount,
        description: description,
        filing-date: stacks-block-height,
        status: status-filed,
        case-number: case-number
      }
    )
    (var-set case-counter case-id)
    (ok case-id)
  )
)

;; Record service of process
(define-public (record-service (case-id uint) (method (string-ascii 100)) (recipient principal) (service-status uint) (notes (string-ascii 300)))
  (let
    (
      (service-id (+ (var-get service-counter) u1))
      (case-data (unwrap! (map-get? cases { case-id: case-id }) err-case-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
    (asserts! (or (is-eq service-status service-attempted)
                  (is-eq service-status service-completed)
                  (is-eq service-status service-failed)) err-invalid-status)
    
    (map-set service-records
      { service-id: service-id }
      {
        case-id: case-id,
        service-date: stacks-block-height,
        method: method,
        recipient: recipient,
        status: service-status,
        notes: notes
      }
    )
    
    ;; Update case status if service is completed
    (if (is-eq service-status service-completed)
      (map-set cases
        { case-id: case-id }
        (merge case-data { status: status-service-complete })
      )
      true
    )
    
    (var-set service-counter service-id)
    (ok service-id)
  )
)

;; Schedule a hearing
(define-public (schedule-hearing (case-id uint) (hearing-date uint) (location (string-ascii 200)))
  (let
    (
      (hearing-id (+ (var-get hearing-counter) u1))
      (case-data (unwrap! (map-get? cases { case-id: case-id }) err-case-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
    (asserts! (>= (get status case-data) status-service-complete) err-service-not-complete)
    
    (map-set hearings
      { hearing-id: hearing-id }
      {
        case-id: case-id,
        hearing-date: hearing-date,
        location: location,
        outcome: outcome-pending,
        notes: ""
      }
    )
    
    (map-set case-hearings
      { case-id: case-id }
      { hearing-id: hearing-id }
    )
    
    (map-set cases
      { case-id: case-id }
      (merge case-data { status: status-hearing-scheduled })
    )
    
    (var-set hearing-counter hearing-id)
    (ok hearing-id)
  )
)

;; Update hearing outcome
(define-public (update-hearing-outcome (hearing-id uint) (outcome uint) (notes (string-ascii 500)))
  (let
    (
      (hearing-data (unwrap! (map-get? hearings { hearing-id: hearing-id }) err-hearing-not-found))
      (case-id (get case-id hearing-data))
      (case-data (unwrap! (map-get? cases { case-id: case-id }) err-case-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
    (asserts! (or (is-eq outcome outcome-pending)
                  (is-eq outcome outcome-plaintiff-favor)
                  (is-eq outcome outcome-defendant-favor)
                  (is-eq outcome outcome-dismissed)
                  (is-eq outcome outcome-settled)) err-invalid-status)
    
    (map-set hearings
      { hearing-id: hearing-id }
      (merge hearing-data { outcome: outcome, notes: notes })
    )
    
    (map-set cases
      { case-id: case-id }
      (merge case-data { status: status-hearing-complete })
    )
    
    (ok true)
  )
)

;; Enter judgment
(define-public (enter-judgment (case-id uint) (judgment-amount uint) (payment-terms (string-ascii 300)))
  (let
    (
      (judgment-id (+ (var-get judgment-counter) u1))
      (case-data (unwrap! (map-get? cases { case-id: case-id }) err-case-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
    (asserts! (>= (get status case-data) status-hearing-complete) err-hearing-required)
    (asserts! (> judgment-amount u0) err-invalid-amount)
    
    (map-set judgments
      { judgment-id: judgment-id }
      {
        case-id: case-id,
        judgment-amount: judgment-amount,
        payment-terms: payment-terms,
        judgment-date: stacks-block-height,
        balance-remaining: judgment-amount
      }
    )
    
    (map-set case-judgments
      { case-id: case-id }
      { judgment-id: judgment-id }
    )
    
    (map-set cases
      { case-id: case-id }
      (merge case-data { status: status-judgment-entered })
    )
    
    (var-set judgment-counter judgment-id)
    (ok judgment-id)
  )
)

;; Record payment
(define-public (record-payment (judgment-id uint) (payment-amount uint) (payment-method (string-ascii 100)))
  (let
    (
      (payment-id (+ (var-get payment-counter) u1))
      (judgment-data (unwrap! (map-get? judgments { judgment-id: judgment-id }) err-judgment-not-found))
      (case-id (get case-id judgment-data))
      (case-data (unwrap! (map-get? cases { case-id: case-id }) err-case-not-found))
      (current-balance (get balance-remaining judgment-data))
      (new-balance (if (>= current-balance payment-amount) (- current-balance payment-amount) u0))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
    (asserts! (> payment-amount u0) err-invalid-amount)
    (asserts! (<= payment-amount current-balance) err-payment-exceeds-balance)
    
    (map-set payments
      { payment-id: payment-id }
      {
        judgment-id: judgment-id,
        case-id: case-id,
        payment-amount: payment-amount,
        payment-date: stacks-block-height,
        payment-method: payment-method
      }
    )
    
    (map-set judgments
      { judgment-id: judgment-id }
      (merge judgment-data { balance-remaining: new-balance })
    )
    
    ;; Update case status based on balance
    (if (is-eq new-balance u0)
      (map-set cases
        { case-id: case-id }
        (merge case-data { status: status-satisfied })
      )
      (map-set cases
        { case-id: case-id }
        (merge case-data { status: status-partially-paid })
      )
    )
    
    (var-set payment-counter payment-id)
    (ok payment-id)
  )
)

;; Update case status
(define-public (update-case-status (case-id uint) (new-status uint))
  (let
    (
      (case-data (unwrap! (map-get? cases { case-id: case-id }) err-case-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-authorized tx-sender)) err-not-authorized)
    (asserts! (or (is-eq new-status status-filed)
                  (is-eq new-status status-service-pending)
                  (is-eq new-status status-service-complete)
                  (is-eq new-status status-hearing-scheduled)
                  (is-eq new-status status-hearing-complete)
                  (is-eq new-status status-judgment-entered)
                  (is-eq new-status status-payment-pending)
                  (is-eq new-status status-partially-paid)
                  (is-eq new-status status-satisfied)
                  (is-eq new-status status-closed)) err-invalid-status)
    
    (map-set cases
      { case-id: case-id }
      (merge case-data { status: new-status })
    )
    (ok true)
  )
)

;; Authorize clerk
(define-public (authorize-clerk (clerk principal) (role (string-ascii 50)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-clerks
      { clerk: clerk }
      { authorized: true, role: role }
    )
    (ok true)
  )
)

;; Revoke clerk authorization
(define-public (revoke-authorization (clerk principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete authorized-clerks { clerk: clerk })
    (ok true)
  )
)

;; Read-only Functions

;; Get case information
(define-read-only (get-case-info (case-id uint))
  (map-get? cases { case-id: case-id })
)

;; Get hearing information
(define-read-only (get-hearing-info (hearing-id uint))
  (map-get? hearings { hearing-id: hearing-id })
)

;; Get service information
(define-read-only (get-service-info (service-id uint))
  (map-get? service-records { service-id: service-id })
)

;; Get judgment information
(define-read-only (get-judgment-info (judgment-id uint))
  (map-get? judgments { judgment-id: judgment-id })
)

;; Get payment information
(define-read-only (get-payment-info (payment-id uint))
  (map-get? payments { payment-id: payment-id })
)

;; Get judgment balance
(define-read-only (get-judgment-balance (judgment-id uint))
  (match (map-get? judgments { judgment-id: judgment-id })
    judgment (ok (get balance-remaining judgment))
    err-judgment-not-found
  )
)

;; Get case hearing
(define-read-only (get-case-hearing (case-id uint))
  (map-get? case-hearings { case-id: case-id })
)

;; Get case judgment
(define-read-only (get-case-judgment (case-id uint))
  (map-get? case-judgments { case-id: case-id })
)

;; Check if clerk is authorized
(define-read-only (is-clerk-authorized (clerk principal))
  (match (map-get? authorized-clerks { clerk: clerk })
    clerk-info (get authorized clerk-info)
    false
  )
)

;; Get case status
(define-read-only (get-case-status (case-id uint))
  (match (map-get? cases { case-id: case-id })
    case-data (ok (get status case-data))
    err-case-not-found
  )
)

;; Get counters (for debugging/admin)
(define-read-only (get-counters)
  (ok {
    cases: (var-get case-counter),
    hearings: (var-get hearing-counter),
    services: (var-get service-counter),
    judgments: (var-get judgment-counter),
    payments: (var-get payment-counter)
  })
)

;; Private Functions

;; Check if user is authorized clerk
(define-private (is-authorized (user principal))
  (match (map-get? authorized-clerks { clerk: user })
    clerk-info (get authorized clerk-info)
    false
  )
)

