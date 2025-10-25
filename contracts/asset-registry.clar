;; Asset Registry Contract
;; Manages registration, metadata, and lifecycle of in-game digital assets

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-params (err u104))
(define-constant err-rental-active (err u105))
(define-constant err-not-available (err u106))

;; Data Variables
(define-data-var asset-nonce uint u0)

;; Data Maps
(define-map assets
  { asset-id: uint }
  {
    owner: principal,
    creator: principal,
    game-id: (string-ascii 50),
    item-name: (string-utf8 100),
    rarity: (string-ascii 20),
    metadata-uri: (string-utf8 256),
    stats: (string-utf8 500),
    is-tradeable: bool,
    is-cross-game: bool,
    created-at: uint
  }
)

(define-map asset-history
  { asset-id: uint, record-id: uint }
  {
    from: principal,
    to: principal,
    price: uint,
    timestamp: uint,
    transaction-type: (string-ascii 20)
  }
)

(define-map asset-history-count
  { asset-id: uint }
  { count: uint }
)

(define-map rentals
  { asset-id: uint }
  {
    renter: principal,
    rental-start: uint,
    rental-end: uint,
    rental-price: uint,
    is-active: bool
  }
)

(define-map game-studios
  { studio-address: principal }
  {
    studio-name: (string-utf8 100),
    is-verified: bool,
    registered-at: uint
  }
)

(define-map bundles
  { bundle-id: uint }
  {
    creator: principal,
    asset-ids: (list 10 uint),
    bundle-name: (string-utf8 100),
    created-at: uint
  }
)

(define-data-var bundle-nonce uint u0)

(define-map user-assets
  { owner: principal, index: uint }
  { asset-id: uint }
)

(define-map user-asset-count
  { owner: principal }
  { count: uint }
)

;; Private Functions
(define-private (increment-asset-nonce)
  (let ((current-nonce (var-get asset-nonce)))
    (var-set asset-nonce (+ current-nonce u1))
    current-nonce
  )
)

(define-private (increment-bundle-nonce)
  (let ((current-nonce (var-get bundle-nonce)))
    (var-set bundle-nonce (+ current-nonce u1))
    current-nonce
  )
)

;; Read-only Functions
(define-read-only (get-asset (asset-id uint))
  (map-get? assets { asset-id: asset-id })
)

(define-read-only (get-asset-owner (asset-id uint))
  (match (map-get? assets { asset-id: asset-id })
    asset (ok (get owner asset))
    err-not-found
  )
)

(define-read-only (get-asset-history (asset-id uint) (record-id uint))
  (map-get? asset-history { asset-id: asset-id, record-id: record-id })
)

(define-read-only (get-asset-history-count (asset-id uint))
  (default-to { count: u0 } (map-get? asset-history-count { asset-id: asset-id }))
)

(define-read-only (get-rental (asset-id uint))
  (map-get? rentals { asset-id: asset-id })
)

(define-read-only (is-rental-active (asset-id uint))
  (match (map-get? rentals { asset-id: asset-id })
    rental (ok (get is-active rental))
    (ok false)
  )
)

(define-read-only (get-game-studio (studio-address principal))
  (map-get? game-studios { studio-address: studio-address })
)

(define-read-only (get-bundle (bundle-id uint))
  (map-get? bundles { bundle-id: bundle-id })
)

(define-read-only (get-user-asset-count (owner principal))
  (default-to { count: u0 } (map-get? user-asset-count { owner: owner }))
)

(define-read-only (get-user-asset-by-index (owner principal) (index uint))
  (map-get? user-assets { owner: owner, index: index })
)

;; Public Functions
(define-public (register-game-studio (studio-name (string-utf8 100)))
  (let ((studio-address tx-sender))
    (ok (map-set game-studios
      { studio-address: studio-address }
      {
        studio-name: studio-name,
        is-verified: false,
        registered-at: stacks-block-height
      }
    ))
  )
)

(define-public (verify-studio (studio-address principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? game-studios { studio-address: studio-address })
      studio (ok (map-set game-studios
        { studio-address: studio-address }
        (merge studio { is-verified: true })
      ))
      err-not-found
    )
  )
)

(define-public (register-asset
  (game-id (string-ascii 50))
  (item-name (string-utf8 100))
  (rarity (string-ascii 20))
  (metadata-uri (string-utf8 256))
  (stats (string-utf8 500))
  (is-cross-game bool)
)
  (let
    (
      (new-asset-id (increment-asset-nonce))
      (owner-count (get count (get-user-asset-count tx-sender)))
    )
    (map-set assets
      { asset-id: new-asset-id }
      {
        owner: tx-sender,
        creator: tx-sender,
        game-id: game-id,
        item-name: item-name,
        rarity: rarity,
        metadata-uri: metadata-uri,
        stats: stats,
        is-tradeable: true,
        is-cross-game: is-cross-game,
        created-at: stacks-block-height
      }
    )
    (map-set user-assets
      { owner: tx-sender, index: owner-count }
      { asset-id: new-asset-id }
    )
    (map-set user-asset-count
      { owner: tx-sender }
      { count: (+ owner-count u1) }
    )
    (map-set asset-history-count
      { asset-id: new-asset-id }
      { count: u0 }
    )
    (ok new-asset-id)
  )
)

(define-public (transfer-asset (asset-id uint) (recipient principal) (price uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
      (history-count (get count (get-asset-history-count asset-id)))
      (new-owner-count (get count (get-user-asset-count recipient)))
    )
    (asserts! (is-eq (get owner asset) tx-sender) err-unauthorized)
    (asserts! (get is-tradeable asset) err-not-available)
    (match (map-get? rentals { asset-id: asset-id })
      rental (asserts! (not (get is-active rental)) err-rental-active)
      true
    )
    (map-set assets
      { asset-id: asset-id }
      (merge asset { owner: recipient })
    )
    (map-set asset-history
      { asset-id: asset-id, record-id: history-count }
      {
        from: tx-sender,
        to: recipient,
        price: price,
        timestamp: stacks-block-height,
        transaction-type: "transfer"
      }
    )
    (map-set asset-history-count
      { asset-id: asset-id }
      { count: (+ history-count u1) }
    )
    (map-set user-assets
      { owner: recipient, index: new-owner-count }
      { asset-id: asset-id }
    )
    (map-set user-asset-count
      { owner: recipient }
      { count: (+ new-owner-count u1) }
    )
    (ok true)
  )
)

(define-public (create-rental (asset-id uint) (renter principal) (duration uint) (rental-price uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
      (rental-end (+ stacks-block-height duration))
    )
    (asserts! (is-eq (get owner asset) tx-sender) err-unauthorized)
    (match (map-get? rentals { asset-id: asset-id })
      existing-rental (asserts! (not (get is-active existing-rental)) err-rental-active)
      true
    )
    (ok (map-set rentals
      { asset-id: asset-id }
      {
        renter: renter,
        rental-start: stacks-block-height,
        rental-end: rental-end,
        rental-price: rental-price,
        is-active: true
      }
    ))
  )
)

(define-public (end-rental (asset-id uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
      (rental (unwrap! (map-get? rentals { asset-id: asset-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner asset)) (>= stacks-block-height (get rental-end rental))) err-unauthorized)
    (ok (map-set rentals
      { asset-id: asset-id }
      (merge rental { is-active: false })
    ))
  )
)

(define-public (create-bundle (asset-ids (list 10 uint)) (bundle-name (string-utf8 100)))
  (let
    (
      (new-bundle-id (increment-bundle-nonce))
    )
    (ok (map-set bundles
      { bundle-id: new-bundle-id }
      {
        creator: tx-sender,
        asset-ids: asset-ids,
        bundle-name: bundle-name,
        created-at: stacks-block-height
      }
    ))
  )
)

(define-public (update-asset-metadata (asset-id uint) (metadata-uri (string-utf8 256)) (stats (string-utf8 500)))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (is-eq (get owner asset) tx-sender) err-unauthorized)
    (ok (map-set assets
      { asset-id: asset-id }
      (merge asset { metadata-uri: metadata-uri, stats: stats })
    ))
  )
)

(define-public (toggle-tradeable (asset-id uint))
  (let
    (
      (asset (unwrap! (map-get? assets { asset-id: asset-id }) err-not-found))
    )
    (asserts! (is-eq (get owner asset) tx-sender) err-unauthorized)
    (ok (map-set assets
      { asset-id: asset-id }
      (merge asset { is-tradeable: (not (get is-tradeable asset)) })
    ))
  )
)

;; title: asset-registry
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

