;; ChainTrace - Supply Chain Tracking Smart Contract
;; A decentralized supply chain tracker secured by Bitcoin through Stacks

;; Constants
(define-constant contract-admin tx-sender)
(define-constant err-admin-only (err u100))
(define-constant err-item-not-found (err u101))
(define-constant err-not-authorized (err u102))
(define-constant err-item-exists (err u103))
(define-constant err-invalid-state (err u104))

;; Data Variables
(define-data-var item-counter uint u0)

;; Item State Options
(define-constant STATE-REGISTERED u0)
(define-constant STATE-SHIPPING u1)
(define-constant STATE-RECEIVED u2)
(define-constant STATE-AUTHENTICATED u3)

;; Data Maps
(define-map supply-items
    { item-id: uint }
    {
        item-name: (string-ascii 100),
        producer: principal,
        current-custodian: principal,
        state: uint,
        registered-at: uint,
        modified-at: uint,
        source-location: (string-ascii 100),
        target-location: (string-ascii 100)
    }
)

(define-map item-journey
    { item-id: uint, milestone: uint }
    {
        custodian: principal,
        state: uint,
        place: (string-ascii 100),
        recorded-at: uint,
        remarks: (string-ascii 256)
    }
)

(define-map item-milestone-tracker
    { item-id: uint }
    { total: uint }
)

(define-map trusted-handlers
    { handler: principal, producer: principal }
    { is-trusted: bool }
)

;; Read-only functions
(define-read-only (get-item (item-id uint))
    (map-get? supply-items { item-id: item-id })
)

(define-read-only (get-milestone (item-id uint) (milestone uint))
    (map-get? item-journey { item-id: item-id, milestone: milestone })
)

(define-read-only (get-milestone-total (item-id uint))
    (default-to { total: u0 } (map-get? item-milestone-tracker { item-id: item-id }))
)

(define-read-only (check-handler-trust (handler principal) (producer principal))
    (default-to false (get is-trusted (map-get? trusted-handlers { handler: handler, producer: producer })))
)

;; Private functions
(define-private (add-milestone-count (item-id uint))
    (let
        (
            (existing-total (get total (get-milestone-total item-id)))
            (updated-total (+ existing-total u1))
        )
        (map-set item-milestone-tracker
            { item-id: item-id }
            { total: updated-total }
        )
        updated-total
    )
)

;; Public functions
(define-public (register-item (item-name (string-ascii 100)) (source-location (string-ascii 100)) (target-location (string-ascii 100)))
    (let
        (
            (item-id (var-get item-counter))
            (current-time stacks-block-height)
        )
        ;; Register item
        (map-set supply-items
            { item-id: item-id }
            {
                item-name: item-name,
                producer: tx-sender,
                current-custodian: tx-sender,
                state: STATE-REGISTERED,
                registered-at: current-time,
                modified-at: current-time,
                source-location: source-location,
                target-location: target-location
            }
        )
        ;; Initialize milestone tracker
        (map-set item-milestone-tracker
            { item-id: item-id }
            { total: u0 }
        )
        ;; Record initial milestone
        (map-set item-journey
            { item-id: item-id, milestone: u0 }
            {
                custodian: tx-sender,
                state: STATE-REGISTERED,
                place: source-location,
                recorded-at: current-time,
                remarks: "Item registered in system"
            }
        )
        ;; Update milestone count
        (add-milestone-count item-id)
        ;; Update item counter
        (var-set item-counter (+ item-id u1))
        (ok item-id)
    )
)

(define-public (update-item-state (item-id uint) (updated-state uint) (place (string-ascii 100)) (remarks (string-ascii 256)))
    (let
        (
            (item-data (unwrap! (get-item item-id) err-item-not-found))
            (next-milestone (get total (get-milestone-total item-id)))
            (current-time stacks-block-height)
        )
        ;; Verify caller is current custodian or trusted handler
        (asserts! (or 
            (is-eq tx-sender (get current-custodian item-data))
            (check-handler-trust tx-sender (get producer item-data))
        ) err-not-authorized)
        
        ;; Validate state value
        (asserts! (<= updated-state STATE-AUTHENTICATED) err-invalid-state)
        
        ;; Update item data
        (map-set supply-items
            { item-id: item-id }
            (merge item-data {
                state: updated-state,
                modified-at: current-time
            })
        )
        
        ;; Record milestone
        (map-set item-journey
            { item-id: item-id, milestone: next-milestone }
            {
                custodian: tx-sender,
                state: updated-state,
                place: place,
                recorded-at: current-time,
                remarks: remarks
            }
        )
        
        ;; Update milestone count
        (add-milestone-count item-id)
        (ok true)
    )
)

(define-public (handover-item (item-id uint) (next-custodian principal) (place (string-ascii 100)) (remarks (string-ascii 256)))
    (let
        (
            (item-data (unwrap! (get-item item-id) err-item-not-found))
            (next-milestone (get total (get-milestone-total item-id)))
            (current-time stacks-block-height)
        )
        ;; Verify caller is current custodian or trusted handler
        (asserts! (or 
            (is-eq tx-sender (get current-custodian item-data))
            (check-handler-trust tx-sender (get producer item-data))
        ) err-not-authorized)
        
        ;; Update item custodian
        (map-set supply-items
            { item-id: item-id }
            (merge item-data {
                current-custodian: next-custodian,
                modified-at: current-time,
                state: STATE-SHIPPING
            })
        )
        
        ;; Record milestone
        (map-set item-journey
            { item-id: item-id, milestone: next-milestone }
            {
                custodian: next-custodian,
                state: STATE-SHIPPING,
                place: place,
                recorded-at: current-time,
                remarks: remarks
            }
        )
        
        ;; Update milestone count
        (add-milestone-count item-id)
        (ok true)
    )
)

(define-public (grant-handler-trust (handler principal))
    (begin
        (map-set trusted-handlers
            { handler: handler, producer: tx-sender }
            { is-trusted: true }
        )
        (ok true)
    )
)

(define-public (revoke-handler-trust (handler principal))
    (begin
        (map-set trusted-handlers
            { handler: handler, producer: tx-sender }
            { is-trusted: false }
        )
        (ok true)
    )
)