;; Blockflix Subscription Contract
;; Enhanced with payment integration and subscription validation

;; Define subscription pricing (STX per month in microSTX)
(define-constant PRICE-PER-MONTH u1000000) ;; 1 STX per month

;; Error codes
(define-constant ERR-INSUFFICIENT-PAYMENT u400)
(define-constant ERR-FORBIDDEN u403)
(define-constant ERR-INVALID-MONTHS u422)

;; Data storage
(define-map subscriptions principal {expires-at: uint})

;; Enhanced subscribe function with payment integration
(define-public (subscribe (months uint))
  (let (
    (total-cost (* months PRICE-PER-MONTH))
    (expiry (+ stacks-block-height (* months u5000)))
  )
    ;; Validate input
    (asserts! (> months u0) (err ERR-INVALID-MONTHS))
    
    ;; Transfer STX from user to contract
    (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
    
    ;; Set subscription
    (map-set subscriptions tx-sender {expires-at: expiry})
    (ok expiry)
  )
)

;; Check if a user has an active subscription
(define-read-only (is-subscribed (user principal))
  (match (map-get? subscriptions user)
    some-subscription (> (get expires-at some-subscription) stacks-block-height)
    false
  )
)

;; Get subscription expiry for a user
(define-read-only (get-subscription-expiry (user principal))
  (map-get? subscriptions user)
)

;; Get subscription price per month
(define-read-only (get-price-per-month)
  PRICE-PER-MONTH
)

;; Calculate total cost for given months
(define-read-only (calculate-cost (months uint))
  (* months PRICE-PER-MONTH)
)

;; Fixed require-subscription function with consistent return type
(define-private (require-subscription)
  (if (is-subscribed tx-sender)
    (ok true)
    (err ERR-FORBIDDEN)
  )
)

;; Example protected function that requires active subscription
(define-public (access-premium-content)
  (begin
    (try! (require-subscription))
    (ok "Access granted to premium content")
  )
)

;; Get remaining subscription time in blocks
(define-read-only (get-remaining-blocks (user principal))
  (match (map-get? subscriptions user)
    some-subscription 
      (let ((expires (get expires-at some-subscription)))
        (if (> expires stacks-block-height)
          (some (- expires stacks-block-height))
          (some u0)
        )
      )
    none
  )
)