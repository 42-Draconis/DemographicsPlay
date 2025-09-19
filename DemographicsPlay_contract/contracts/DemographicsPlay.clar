
;; title: DemographicsPlay
;; version: 1.0.0
;; summary: Synthetic assets smart contract providing exposure to demographic trends and aging population investments
;; description: This contract enables the creation and trading of synthetic assets that track demographic indicators

;; traits
(define-trait asset-trait
  (
    (transfer (principal principal uint (optional (buff 34))) (response bool uint))
    (get-name () (response (string-ascii 32) uint))
    (get-symbol () (response (string-ascii 32) uint))
    (get-decimals () (response uint uint))
    (get-balance (principal) (response uint uint))
    (get-total-supply () (response uint uint))
  )
)

;; token definitions
(define-fungible-token demographics-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_OWNER_ONLY (err u100))
(define-constant ERR_NOT_TOKEN_OWNER (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_ASSET_NOT_FOUND (err u103))
(define-constant ERR_INVALID_PRICE (err u104))
(define-constant ERR_ASSET_ALREADY_EXISTS (err u105))
(define-constant ERR_UNAUTHORIZED (err u106))

;; data vars
(define-data-var next-asset-id uint u1)
(define-data-var contract-enabled bool true)

;; data maps
(define-map assets
  { asset-id: uint }
  {
    name: (string-ascii 64),
    symbol: (string-ascii 16),
    description: (string-ascii 256),
    current-price: uint,
    total-supply: uint,
    creator: principal,
    created-at: uint
  }
)

(define-map asset-balances
  { asset-id: uint, owner: principal }
  { balance: uint }
)

(define-map price-oracles
  { asset-id: uint }
  { oracle: principal, last-update: uint }
)

(define-map demographic-metrics
  { asset-id: uint }
  {
    population-growth-rate: int,
    median-age: uint,
    dependency-ratio: uint,
    life-expectancy: uint,
    last-updated: uint
  }
)

;; public functions

;; Create a new demographic asset
(define-public (create-asset (name (string-ascii 64)) (symbol (string-ascii 16)) (description (string-ascii 256)) (initial-price uint))
  (let
    (
      (asset-id (var-get next-asset-id))
    )
    (asserts! (var-get contract-enabled) ERR_UNAUTHORIZED)
    (asserts! (> initial-price u0) ERR_INVALID_PRICE)

    (map-set assets
      { asset-id: asset-id }
      {
        name: name,
        symbol: symbol,
        description: description,
        current-price: initial-price,
        total-supply: u0,
        creator: tx-sender,
        created-at: block-height
      }
    )

    (var-set next-asset-id (+ asset-id u1))
    (ok asset-id)
  )
)

;; Mint synthetic asset tokens
(define-public (mint-tokens (asset-id uint) (amount uint) (recipient principal))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND))
      (current-balance (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, owner: recipient }))))
    )
    (asserts! (var-get contract-enabled) ERR_UNAUTHORIZED)
    (asserts! (is-eq tx-sender (get creator asset-data)) ERR_OWNER_ONLY)

    ;; Update asset total supply
    (map-set assets
      { asset-id: asset-id }
      (merge asset-data { total-supply: (+ (get total-supply asset-data) amount) })
    )

    ;; Update recipient balance
    (map-set asset-balances
      { asset-id: asset-id, owner: recipient }
      { balance: (+ current-balance amount) }
    )

    (ok true)
  )
)

;; Transfer asset tokens between users
(define-public (transfer-tokens (asset-id uint) (amount uint) (sender principal) (recipient principal))
  (let
    (
      (sender-balance (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, owner: sender }))))
      (recipient-balance (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, owner: recipient }))))
    )
    (asserts! (var-get contract-enabled) ERR_UNAUTHORIZED)
    (asserts! (or (is-eq tx-sender sender) (is-eq tx-sender CONTRACT_OWNER)) ERR_NOT_TOKEN_OWNER)
    (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)

    ;; Update sender balance
    (map-set asset-balances
      { asset-id: asset-id, owner: sender }
      { balance: (- sender-balance amount) }
    )

    ;; Update recipient balance
    (map-set asset-balances
      { asset-id: asset-id, owner: recipient }
      { balance: (+ recipient-balance amount) }
    )

    (ok true)
  )
)

;; Update asset price (oracle function)
(define-public (update-price (asset-id uint) (new-price uint))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND))
      (oracle-data (map-get? price-oracles { asset-id: asset-id }))
    )
    (asserts! (var-get contract-enabled) ERR_UNAUTHORIZED)
    (asserts! (> new-price u0) ERR_INVALID_PRICE)

    ;; Check if caller is authorized oracle or asset creator
    (asserts!
      (or
        (is-eq tx-sender (get creator asset-data))
        (match oracle-data oracle-info (is-eq tx-sender (get oracle oracle-info)) false)
        (is-eq tx-sender CONTRACT_OWNER)
      )
      ERR_UNAUTHORIZED
    )

    (map-set assets
      { asset-id: asset-id }
      (merge asset-data { current-price: new-price })
    )

    (ok true)
  )
)

;; Set price oracle for an asset
(define-public (set-oracle (asset-id uint) (oracle principal))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND))
    )
    (asserts! (var-get contract-enabled) ERR_UNAUTHORIZED)
    (asserts! (or (is-eq tx-sender (get creator asset-data)) (is-eq tx-sender CONTRACT_OWNER)) ERR_OWNER_ONLY)

    (map-set price-oracles
      { asset-id: asset-id }
      { oracle: oracle, last-update: block-height }
    )

    (ok true)
  )
)

;; Update demographic metrics for an asset
(define-public (update-demographics (asset-id uint) (pop-growth int) (median-age uint) (dependency-ratio uint) (life-expectancy uint))
  (let
    (
      (asset-data (unwrap! (map-get? assets { asset-id: asset-id }) ERR_ASSET_NOT_FOUND))
      (oracle-data (map-get? price-oracles { asset-id: asset-id }))
    )
    (asserts! (var-get contract-enabled) ERR_UNAUTHORIZED)

    ;; Check if caller is authorized
    (asserts!
      (or
        (is-eq tx-sender (get creator asset-data))
        (match oracle-data oracle-info (is-eq tx-sender (get oracle oracle-info)) false)
        (is-eq tx-sender CONTRACT_OWNER)
      )
      ERR_UNAUTHORIZED
    )

    (map-set demographic-metrics
      { asset-id: asset-id }
      {
        population-growth-rate: pop-growth,
        median-age: median-age,
        dependency-ratio: dependency-ratio,
        life-expectancy: life-expectancy,
        last-updated: block-height
      }
    )

    (ok true)
  )
)

;; Enable/disable contract (owner only)
(define-public (set-contract-enabled (enabled bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_OWNER_ONLY)
    (var-set contract-enabled enabled)
    (ok true)
  )
)

;; read only functions

;; Get asset information
(define-read-only (get-asset-info (asset-id uint))
  (map-get? assets { asset-id: asset-id })
)

;; Get asset balance for a user
(define-read-only (get-balance (asset-id uint) (owner principal))
  (default-to u0 (get balance (map-get? asset-balances { asset-id: asset-id, owner: owner })))
)

;; Get current asset price
(define-read-only (get-price (asset-id uint))
  (match (map-get? assets { asset-id: asset-id })
    asset-data (ok (get current-price asset-data))
    ERR_ASSET_NOT_FOUND
  )
)

;; Get demographic metrics for an asset
(define-read-only (get-demographics (asset-id uint))
  (map-get? demographic-metrics { asset-id: asset-id })
)

;; Get oracle information
(define-read-only (get-oracle (asset-id uint))
  (map-get? price-oracles { asset-id: asset-id })
)

;; Get contract status
(define-read-only (get-contract-status)
  {
    enabled: (var-get contract-enabled),
    owner: CONTRACT_OWNER,
    next-asset-id: (var-get next-asset-id)
  }
)

;; Get total number of assets
(define-read-only (get-total-assets)
  (- (var-get next-asset-id) u1)
)

;; private functions

;; Helper function to validate asset existence
(define-private (asset-exists (asset-id uint))
  (is-some (map-get? assets { asset-id: asset-id }))
)
