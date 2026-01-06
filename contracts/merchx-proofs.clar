;; MerchX - NFT-based Event Merch Authentication System
;; A smart contract for authenticating limited edition event merchandise through blockchain proofs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-proof (err u104))
(define-constant err-drop-limit-reached (err u105))
(define-constant err-not-proof-owner (err u106))
(define-constant err-invalid-drop (err u107))
(define-constant err-proof-reported (err u108))
(define-constant err-organizer-not-found (err u109))
(define-constant err-invalid-recipient (err u110))

;; Data Variables
(define-data-var last-proof-id uint u0)
(define-data-var last-drop-id uint u0)
(define-data-var last-organizer-id uint u0)

;; Data Maps

;; Organizer Management
(define-map organizers
  { organizer-id: uint }
  {
    address: principal,
    name: (string-ascii 100),
    registered-at: uint,
    active: bool,
    total-drops: uint
  }
)

(define-map organizer-lookup principal uint)

;; Drop Management
(define-map drops
  { drop-id: uint }
  {
    organizer-id: uint,
    event-name: (string-utf8 200),
    merch-description: (string-utf8 500),
    created-at: uint,
    max-supply: uint,
    minted-count: uint,
    active: bool
  }
)

;; NFT Proof Management
(define-map proofs
  { proof-id: uint }
  {
    drop-id: uint,
    owner: principal,
    minted-at: uint,
    merch-identifier: (string-ascii 100),
    reported: bool,
    report-reason: (optional (string-utf8 200)),
    transfer-count: uint
  }
)

;; Proof ownership index
(define-map proof-owner-index
  { owner: principal, proof-id: uint }
  bool
)

;; Transfer history
(define-map transfer-history
  { proof-id: uint, transfer-index: uint }
  {
    from: principal,
    to: principal,
    transferred-at: uint
  }
)

;; NFT Standard (SIP-009) Implementation
(define-non-fungible-token merch-proof uint)

;; Read-only Functions

(define-read-only (get-last-proof-id)
  (ok (var-get last-proof-id))
)

(define-read-only (get-last-drop-id)
  (ok (var-get last-drop-id))
)

(define-read-only (get-last-organizer-id)
  (ok (var-get last-organizer-id))
)

(define-read-only (get-organizer (organizer-id uint))
  (ok (map-get? organizers { organizer-id: organizer-id }))
)

(define-read-only (get-organizer-by-address (address principal))
  (match (map-get? organizer-lookup address)
    organizer-id (ok (map-get? organizers { organizer-id: organizer-id }))
    (err err-not-found)
  )
)

(define-read-only (get-drop (drop-id uint))
  (ok (map-get? drops { drop-id: drop-id }))
)

(define-read-only (get-proof (proof-id uint))
  (ok (map-get? proofs { proof-id: proof-id }))
)

(define-read-only (get-proof-owner (proof-id uint))
  (ok (nft-get-owner? merch-proof proof-id))
)

(define-read-only (verify-proof-authenticity (proof-id uint))
  (match (map-get? proofs { proof-id: proof-id })
    proof (ok {
      exists: true,
      owner: (get owner proof),
      drop-id: (get drop-id proof),
      reported: (get reported proof),
      authentic: (not (get reported proof))
    })
    (ok { exists: false, owner: contract-owner, drop-id: u0, reported: false, authentic: false })
  )
)

(define-read-only (get-drop-stats (drop-id uint))
  (match (map-get? drops { drop-id: drop-id })
    drop (ok {
      minted: (get minted-count drop),
      max-supply: (get max-supply drop),
      remaining: (- (get max-supply drop) (get minted-count drop)),
      percentage-minted: (/ (* (get minted-count drop) u100) (get max-supply drop))
    })
    (err err-not-found)
  )
)

(define-read-only (get-transfer-record (proof-id uint) (transfer-index uint))
  (ok (map-get? transfer-history { proof-id: proof-id, transfer-index: transfer-index }))
)

(define-read-only (is-organizer-authorized (address principal))
  (match (map-get? organizer-lookup address)
    organizer-id
      (match (map-get? organizers { organizer-id: organizer-id })
        organizer (ok (get active organizer))
        (ok false)
      )
    (ok false)
  )
)

;; Public Functions

;; Contract Owner Functions
(define-public (register-organizer (organizer-address principal) (organizer-name (string-ascii 100)))
  (let
    (
      (new-organizer-id (+ (var-get last-organizer-id) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? organizer-lookup organizer-address)) err-already-exists)
    
    (map-set organizers
      { organizer-id: new-organizer-id }
      {
        address: organizer-address,
        name: organizer-name,
        registered-at: burn-block-height,
        active: true,
        total-drops: u0
      }
    )
    
    (map-set organizer-lookup organizer-address new-organizer-id)
    (var-set last-organizer-id new-organizer-id)
    (ok new-organizer-id)
  )
)

(define-public (deactivate-organizer (organizer-id uint))
  (let
    (
      (organizer (unwrap! (map-get? organizers { organizer-id: organizer-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (map-set organizers
      { organizer-id: organizer-id }
      (merge organizer { active: false })
    )
    (ok true)
  )
)

;; Organizer Functions
(define-public (create-drop
  (event-name (string-utf8 200))
  (merch-description (string-utf8 500))
  (max-supply uint)
)
  (let
    (
      (organizer-id (unwrap! (map-get? organizer-lookup tx-sender) err-not-authorized))
      (organizer (unwrap! (map-get? organizers { organizer-id: organizer-id }) err-organizer-not-found))
      (new-drop-id (+ (var-get last-drop-id) u1))
    )
    (asserts! (get active organizer) err-not-authorized)
    (asserts! (> max-supply u0) err-invalid-drop)
    
    (map-set drops
      { drop-id: new-drop-id }
      {
        organizer-id: organizer-id,
        event-name: event-name,
        merch-description: merch-description,
        created-at: burn-block-height,
        max-supply: max-supply,
        minted-count: u0,
        active: true
      }
    )
    
    (map-set organizers
      { organizer-id: organizer-id }
      (merge organizer { total-drops: (+ (get total-drops organizer) u1) })
    )
    
    (var-set last-drop-id new-drop-id)
    (ok new-drop-id)
  )
)

(define-public (mint-proof
  (drop-id uint)
  (recipient principal)
  (merch-identifier (string-ascii 100))
)
  (let
    (
      (organizer-id (unwrap! (map-get? organizer-lookup tx-sender) err-not-authorized))
      (organizer (unwrap! (map-get? organizers { organizer-id: organizer-id }) err-organizer-not-found))
      (drop (unwrap! (map-get? drops { drop-id: drop-id }) err-invalid-drop))
      (new-proof-id (+ (var-get last-proof-id) u1))
    )
    (asserts! (get active organizer) err-not-authorized)
    (asserts! (get active drop) err-invalid-drop)
    (asserts! (is-eq (get organizer-id drop) organizer-id) err-not-authorized)
    (asserts! (< (get minted-count drop) (get max-supply drop)) err-drop-limit-reached)
    
    (try! (nft-mint? merch-proof new-proof-id recipient))
    
    (map-set proofs
      { proof-id: new-proof-id }
      {
        drop-id: drop-id,
        owner: recipient,
        minted-at: burn-block-height,
        merch-identifier: merch-identifier,
        reported: false,
        report-reason: none,
        transfer-count: u0
      }
    )
    
    (map-set proof-owner-index
      { owner: recipient, proof-id: new-proof-id }
      true
    )
    
    (map-set drops
      { drop-id: drop-id }
      (merge drop { minted-count: (+ (get minted-count drop) u1) })
    )
    
    (var-set last-proof-id new-proof-id)
    (ok new-proof-id)
  )
)

;; Proof Owner Functions
(define-public (transfer-proof (proof-id uint) (recipient principal))
  (let
    (
      (proof (unwrap! (map-get? proofs { proof-id: proof-id }) err-invalid-proof))
      (current-owner (unwrap! (nft-get-owner? merch-proof proof-id) err-invalid-proof))
      (transfer-index (get transfer-count proof))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-proof-owner)
    (asserts! (not (get reported proof)) err-proof-reported)
    (asserts! (not (is-eq recipient tx-sender)) err-invalid-recipient)
    
    (try! (nft-transfer? merch-proof proof-id tx-sender recipient))
    
    (map-delete proof-owner-index { owner: tx-sender, proof-id: proof-id })
    (map-set proof-owner-index { owner: recipient, proof-id: proof-id } true)
    
    (map-set transfer-history
      { proof-id: proof-id, transfer-index: transfer-index }
      {
        from: tx-sender,
        to: recipient,
        transferred-at: burn-block-height
      }
    )
    
    (map-set proofs
      { proof-id: proof-id }
      (merge proof {
        owner: recipient,
        transfer-count: (+ transfer-index u1)
      })
    )
    
    (ok true)
  )
)

(define-public (report-proof (proof-id uint) (reason (string-utf8 200)))
  (let
    (
      (proof (unwrap! (map-get? proofs { proof-id: proof-id }) err-invalid-proof))
      (current-owner (unwrap! (nft-get-owner? merch-proof proof-id) err-invalid-proof))
    )
    (asserts! (is-eq tx-sender current-owner) err-not-proof-owner)
    (asserts! (not (get reported proof)) err-already-exists)
    
    (map-set proofs
      { proof-id: proof-id }
      (merge proof {
        reported: true,
        report-reason: (some reason)
      })
    )
    
    (ok true)
  )
)

(define-public (close-drop (drop-id uint))
  (let
    (
      (organizer-id (unwrap! (map-get? organizer-lookup tx-sender) err-not-authorized))
      (drop (unwrap! (map-get? drops { drop-id: drop-id }) err-invalid-drop))
    )
    (asserts! (is-eq (get organizer-id drop) organizer-id) err-not-authorized)
    (asserts! (get active drop) err-invalid-drop)
    
    (map-set drops
      { drop-id: drop-id }
      (merge drop { active: false })
    )
    
    (ok true)
  )
)

;; title: merchx-proofs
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

