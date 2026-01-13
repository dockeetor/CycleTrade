;; CycleTrade - Circular Economy Protocol
;; Tokenizes waste-to-energy conversion, recycling infrastructure, and closed-loop manufacturing
;; through synthetic instruments

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-insufficient-balance (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-asset-inactive (err u106))
(define-constant err-invalid-percentage (err u107))

;; Data Variables
(define-data-var total-assets uint u0)
(define-data-var total-carbon-credits uint u0)
(define-data-var platform-fee-percentage uint u250) ;; 2.5% in basis points (250/10000)

;; Asset Types
(define-constant asset-type-waste-to-energy u1)
(define-constant asset-type-recycling u2)
(define-constant asset-type-closed-loop u3)

;; Data Maps

;; Circular Economy Assets - tracks synthetic instruments for waste conversion
(define-map assets
    { asset-id: uint }
    {
        owner: principal,
        asset-type: uint,
        name: (string-ascii 50),
        description: (string-utf8 256),
        value: uint,
        carbon-offset: uint,
        energy-output: uint, ;; kWh for waste-to-energy
        material-input: uint, ;; kg of waste/materials
        material-output: uint, ;; kg of recycled/converted materials
        is-active: bool,
        created-at: uint,
        last-updated: uint
    }
)

;; Asset Holdings - tracks ownership shares
(define-map asset-holdings
    { asset-id: uint, holder: principal }
    { shares: uint }
)

;; User Profiles - tracks participants in the circular economy
(define-map user-profiles
    { user: principal }
    {
        total-carbon-credits: uint,
        total-investments: uint,
        assets-owned: uint,
        joined-at: uint
    }
)

;; Carbon Credit Ledger
(define-map carbon-credits
    { user: principal }
    { balance: uint }
)

;; Transaction History
(define-map transactions
    { tx-id: uint }
    {
        asset-id: uint,
        from: principal,
        to: principal,
        shares: uint,
        amount: uint,
        timestamp: uint
    }
)

(define-data-var transaction-nonce uint u0)

;; Public Functions

;; Initialize user profile
(define-public (register-user)
    (let ((user tx-sender))
        (asserts! (is-none (map-get? user-profiles { user: user })) err-already-exists)
        (ok (map-set user-profiles
            { user: user }
            {
                total-carbon-credits: u0,
                total-investments: u0,
                assets-owned: u0,
                joined-at: stacks-block-height
            }
        ))
    )
)

;; Create a new circular economy asset
(define-public (create-asset
    (asset-type uint)
    (name (string-ascii 50))
    (description (string-utf8 256))
    (value uint)
    (carbon-offset uint)
    (energy-output uint)
    (material-input uint)
    (material-output uint))
    (let
        (
            (asset-id (+ (var-get total-assets) u1))
            (creator tx-sender)
        )
        (asserts! (> value u0) err-invalid-amount)
        (asserts! (or (is-eq asset-type asset-type-waste-to-energy)
                     (or (is-eq asset-type asset-type-recycling)
                         (is-eq asset-type asset-type-closed-loop))) err-not-found)

        ;; Create the asset
        (map-set assets
            { asset-id: asset-id }
            {
                owner: creator,
                asset-type: asset-type,
                name: name,
                description: description,
                value: value,
                carbon-offset: carbon-offset,
                energy-output: energy-output,
                material-input: material-input,
                material-output: material-output,
                is-active: true,
                created-at: stacks-block-height,
                last-updated: stacks-block-height
            }
        )

        ;; Set initial holdings
        (map-set asset-holdings
            { asset-id: asset-id, holder: creator }
            { shares: u100 } ;; 100% ownership initially
        )

        ;; Update user profile
        (match (map-get? user-profiles { user: creator })
            profile (map-set user-profiles
                { user: creator }
                (merge profile {
                    assets-owned: (+ (get assets-owned profile) u1),
                    total-investments: (+ (get total-investments profile) value)
                })
            )
            (map-set user-profiles
                { user: creator }
                {
                    total-carbon-credits: u0,
                    total-investments: value,
                    assets-owned: u1,
                    joined-at: stacks-block-height
                }
            )
        )

        ;; Award carbon credits
        (award-carbon-credits creator carbon-offset)

        ;; Update totals
        (var-set total-assets asset-id)
        (var-set total-carbon-credits (+ (var-get total-carbon-credits) carbon-offset))

        (ok asset-id)
    )
)

;; Transfer asset shares
(define-public (transfer-shares (asset-id uint) (recipient principal) (shares uint))
    (let
        (
            (sender tx-sender)
            (sender-holdings (default-to { shares: u0 }
                (map-get? asset-holdings { asset-id: asset-id, holder: sender })))
            (recipient-holdings (default-to { shares: u0 }
                (map-get? asset-holdings { asset-id: asset-id, holder: recipient })))
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
        )
        (asserts! (get is-active asset) err-asset-inactive)
        (asserts! (>= (get shares sender-holdings) shares) err-insufficient-balance)
        (asserts! (> shares u0) err-invalid-amount)

        ;; Update sender holdings
        (if (is-eq (get shares sender-holdings) shares)
            (map-delete asset-holdings { asset-id: asset-id, holder: sender })
            (map-set asset-holdings
                { asset-id: asset-id, holder: sender }
                { shares: (- (get shares sender-holdings) shares) }
            )
        )

        ;; Update recipient holdings
        (map-set asset-holdings
            { asset-id: asset-id, holder: recipient }
            { shares: (+ (get shares recipient-holdings) shares) }
        )

        ;; Record transaction
        (let ((tx-id (+ (var-get transaction-nonce) u1)))
            (map-set transactions
                { tx-id: tx-id }
                {
                    asset-id: asset-id,
                    from: sender,
                    to: recipient,
                    shares: shares,
                    amount: (/ (* (get value asset) shares) u100),
                    timestamp: stacks-block-height
                }
            )
            (var-set transaction-nonce tx-id)
        )

        (ok true)
    )
)

;; Update asset metrics (for ongoing operations)
(define-public (update-asset-metrics
    (asset-id uint)
    (energy-output uint)
    (material-input uint)
    (material-output uint)
    (additional-carbon-offset uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq (get owner asset) caller) err-unauthorized)
        (asserts! (get is-active asset) err-asset-inactive)

        ;; Update asset metrics
        (map-set assets
            { asset-id: asset-id }
            (merge asset {
                energy-output: (+ (get energy-output asset) energy-output),
                material-input: (+ (get material-input asset) material-input),
                material-output: (+ (get material-output asset) material-output),
                carbon-offset: (+ (get carbon-offset asset) additional-carbon-offset),
                last-updated: stacks-block-height
            })
        )

        ;; Award additional carbon credits
        (if (> additional-carbon-offset u0)
            (award-carbon-credits caller additional-carbon-offset)
            true
        )

        (ok true)
    )
)

;; Deactivate an asset
(define-public (deactivate-asset (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-unauthorized)
        (ok (map-set assets
            { asset-id: asset-id }
            (merge asset { is-active: false, last-updated: stacks-block-height })
        ))
    )
)

;; Reactivate an asset
(define-public (reactivate-asset (asset-id uint))
    (let
        (
            (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
        )
        (asserts! (is-eq (get owner asset) tx-sender) err-unauthorized)
        (ok (map-set assets
            { asset-id: asset-id }
            (merge asset { is-active: true, last-updated: stacks-block-height })
        ))
    )
)

;; Transfer carbon credits between users
(define-public (transfer-carbon-credits (recipient principal) (amount uint))
    (let
        (
            (sender tx-sender)
            (sender-balance (default-to { balance: u0 }
                (map-get? carbon-credits { user: sender })))
            (recipient-balance (default-to { balance: u0 }
                (map-get? carbon-credits { user: recipient })))
        )
        (asserts! (>= (get balance sender-balance) amount) err-insufficient-balance)
        (asserts! (> amount u0) err-invalid-amount)

        ;; Update sender balance
        (map-set carbon-credits
            { user: sender }
            { balance: (- (get balance sender-balance) amount) }
        )

        ;; Update recipient balance
        (map-set carbon-credits
            { user: recipient }
            { balance: (+ (get balance recipient-balance) amount) }
        )

        (ok true)
    )
)

;; Admin: Update platform fee
(define-public (set-platform-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-fee u1000) err-invalid-percentage) ;; Max 10%
        (ok (var-set platform-fee-percentage new-fee))
    )
)

;; Private Functions

;; Award carbon credits to a user
(define-private (award-carbon-credits (user principal) (amount uint))
    (let
        (
            (current-balance (default-to { balance: u0 }
                (map-get? carbon-credits { user: user })))
        )
        ;; Update carbon credits balance
        (map-set carbon-credits
            { user: user }
            { balance: (+ (get balance current-balance) amount) }
        )

        ;; Update user profile if exists
        (match (map-get? user-profiles { user: user })
            profile (begin
                (map-set user-profiles
                    { user: user }
                    (merge profile {
                        total-carbon-credits: (+ (get total-carbon-credits profile) amount)
                    })
                )
                true
            )
            true
        )

        true
    )
)

;; Read-Only Functions

;; Get asset details
(define-read-only (get-asset (asset-id uint))
    (ok (map-get? assets { asset-id: asset-id }))
)

;; Get asset holdings for a user
(define-read-only (get-asset-holdings (asset-id uint) (holder principal))
    (ok (map-get? asset-holdings { asset-id: asset-id, holder: holder }))
)

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (ok (map-get? user-profiles { user: user }))
)

;; Get carbon credit balance
(define-read-only (get-carbon-credits (user principal))
    (ok (default-to { balance: u0 } (map-get? carbon-credits { user: user })))
)

;; Get transaction details
(define-read-only (get-transaction (tx-id uint))
    (ok (map-get? transactions { tx-id: tx-id }))
)

;; Get total number of assets
(define-read-only (get-total-assets)
    (ok (var-get total-assets))
)

;; Get total carbon credits issued
(define-read-only (get-total-carbon-credits)
    (ok (var-get total-carbon-credits))
)

;; Get platform fee percentage
(define-read-only (get-platform-fee)
    (ok (var-get platform-fee-percentage))
)

;; Calculate asset efficiency (output/input ratio)
(define-read-only (calculate-efficiency (asset-id uint))
    (match (map-get? assets { asset-id: asset-id })
        asset (if (> (get material-input asset) u0)
            (ok (/ (* (get material-output asset) u10000) (get material-input asset)))
            (ok u0)
        )
        err-not-found
    )
)

;; Get total value of holdings for a user
(define-read-only (get-user-total-value (user principal))
    (ok u0) ;; Simplified - would need iteration in production
)
