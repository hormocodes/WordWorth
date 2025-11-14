;; WordWorth - Tipping Service for Content Creators
;; A simple and secure way to tip bloggers, writers, and newsletter authors

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-invalid-amount (err u101))
(define-constant err-transfer-failed (err u102))
(define-constant err-creator-not-found (err u103))

;; Platform fee (2% = 200 basis points out of 10000)
(define-constant platform-fee u200)
(define-constant basis-points u10000)

;; Data Variables
(define-data-var total-tips-sent uint u0)
(define-data-var total-creators uint u0)

;; Data Maps
;; Track creator profiles
(define-map creators
  principal
  {
    total-received: uint,
    tip-count: uint,
    active: bool
  }
)

;; Track individual tips for transparency
(define-map tips
  uint
  {
    from: principal,
    to: principal,
    amount: uint,
    message: (string-utf8 280),
    timestamp: uint
  }
)

;; Track tips sent by each user
(define-map user-tips-sent
  principal
  uint
)

;; Read-only functions

;; Get creator info
(define-read-only (get-creator-info (creator principal))
  (ok (default-to 
    {total-received: u0, tip-count: u0, active: false}
    (map-get? creators creator)
  ))
)

;; Get tip details
(define-read-only (get-tip-details (tip-id uint))
  (ok (map-get? tips tip-id))
)

;; Get total tips sent by platform
(define-read-only (get-total-tips-sent)
  (ok (var-get total-tips-sent))
)

;; Get total number of creators
(define-read-only (get-total-creators)
  (ok (var-get total-creators))
)

;; Get total tips sent by a user
(define-read-only (get-user-tips-sent (user principal))
  (ok (default-to u0 (map-get? user-tips-sent user)))
)

;; Public functions

;; Register as a creator
(define-public (register-creator)
  (let
    (
      (existing-creator (map-get? creators tx-sender))
    )
    (if (is-none existing-creator)
      (begin
        (map-set creators tx-sender {
          total-received: u0,
          tip-count: u0,
          active: true
        })
        (var-set total-creators (+ (var-get total-creators) u1))
        (ok true)
      )
      (ok false) ;; Already registered
    )
  )
)

;; Send a tip to a creator
(define-public (send-tip (creator principal) (amount uint) (message (string-utf8 280)))
  (let
    (
      (creator-info (unwrap! (map-get? creators creator) err-creator-not-found))
      (fee-amount (/ (* amount platform-fee) basis-points))
      (creator-amount (- amount fee-amount))
      (tip-id (var-get total-tips-sent))
    )
    ;; Validate amount
    (asserts! (> amount u0) err-invalid-amount)
    
    ;; Transfer fee to contract owner
    (if (> fee-amount u0)
      (unwrap! (stx-transfer? fee-amount tx-sender contract-owner) err-transfer-failed)
      true
    )
    
    ;; Transfer tip to creator
    (unwrap! (stx-transfer? creator-amount tx-sender creator) err-transfer-failed)
    
    ;; Update creator stats
    (map-set creators creator {
      total-received: (+ (get total-received creator-info) creator-amount),
      tip-count: (+ (get tip-count creator-info) u1),
      active: true
    })
    
    ;; Record tip details
    (map-set tips tip-id {
      from: tx-sender,
      to: creator,
      amount: creator-amount,
      message: message,
      timestamp: stacks-block-height
    })
    
    ;; Update user's total tips sent
    (map-set user-tips-sent tx-sender 
      (+ (default-to u0 (map-get? user-tips-sent tx-sender)) amount)
    )
    
    ;; Update global counter
    (var-set total-tips-sent (+ tip-id u1))
    
    (ok tip-id)
  )
)

;; Toggle creator active status
(define-public (toggle-creator-status)
  (let
    (
      (creator-info (unwrap! (map-get? creators tx-sender) err-creator-not-found))
    )
    (map-set creators tx-sender 
      (merge creator-info {active: (not (get active creator-info))})
    )
    (ok true)
  )
)

;; Admin function to update platform fee (only contract owner)
(define-public (update-platform-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    ;; This is a simplified version - in production you'd want a data-var for the fee
    (ok true)
  )
)