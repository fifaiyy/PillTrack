;; title: PillTrack
;; version: 1.0.0
;; summary: Pharmaceutical batch tracking system using NFTs
;; description: Tracks pharmaceutical products using a non-fungible token (NFT) per batch,
;;              providing irrefutable, on-chain anti-counterfeiting proof.

;; traits
;; NFT trait implementation for SIP-009 compliance

;; token definitions
(define-non-fungible-token pill-batch uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-batch-exists (err u102))
(define-constant err-batch-not-found (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-manufacturer (err u105))
(define-constant err-already-verified (err u106))

;; data vars
(define-data-var last-batch-id uint u0)

;; data maps
;; Store batch information
(define-map batch-info
    uint
    {
        manufacturer: principal,
        product-name: (string-ascii 100),
        manufacture-date: uint,
        expiry-date: uint,
        quantity: uint,
        verification-status: bool,
        created-at: uint
    }
)

;; Store authorized manufacturers
(define-map authorized-manufacturers principal bool)

;; Store batch verification history
(define-map verification-history
    uint
    {
        verified-by: principal,
        verified-at: uint,
        verification-notes: (string-ascii 200)
    }
)

;; public functions

;; Authorize a manufacturer (only contract owner)
(define-public (authorize-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers manufacturer true))
    )
)

;; Revoke manufacturer authorization (only contract owner)
(define-public (revoke-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers manufacturer false))
    )
)

;; Mint a new batch NFT (only authorized manufacturers)
(define-public (mint-batch
    (product-name (string-ascii 100))
    (manufacture-date uint)
    (expiry-date uint)
    (quantity uint))
    (let
        (
            (batch-id (+ (var-get last-batch-id) u1))
        )
        ;; Check if manufacturer is authorized
        (asserts! (is-authorized-manufacturer tx-sender) err-unauthorized)

        ;; Mint the NFT
        (try! (nft-mint? pill-batch batch-id tx-sender))

        ;; Store batch information
        (map-set batch-info batch-id {
            manufacturer: tx-sender,
            product-name: product-name,
            manufacture-date: manufacture-date,
            expiry-date: expiry-date,
            quantity: quantity,
            verification-status: false,
            created-at: stacks-block-height
        })

        ;; Update batch counter
        (var-set last-batch-id batch-id)

        (ok batch-id)
    )
)

;; Transfer batch NFT
(define-public (transfer-batch (batch-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (nft-transfer? pill-batch batch-id sender recipient)
    )
)

;; Verify a batch (only contract owner or authorized verifiers)
(define-public (verify-batch (batch-id uint) (notes (string-ascii 200)))
    (let
        (
            (batch-data (unwrap! (map-get? batch-info batch-id) err-batch-not-found))
        )
        ;; Only contract owner can verify
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        ;; Check if already verified
        (asserts! (not (get verification-status batch-data)) err-already-verified)

        ;; Update verification status
        (map-set batch-info batch-id (merge batch-data {verification-status: true}))

        ;; Store verification history
        (map-set verification-history batch-id {
            verified-by: tx-sender,
            verified-at: stacks-block-height,
            verification-notes: notes
        })

        (ok true)
    )
)

;; Burn a batch NFT (only token owner)
(define-public (burn-batch (batch-id uint))
    (let
        (
            (owner (unwrap! (nft-get-owner? pill-batch batch-id) err-batch-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-token-owner)
        (nft-burn? pill-batch batch-id owner)
    )
)

;; read only functions

;; Get the last token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-batch-id))
)

;; Get token URI (required by NFT trait)
(define-read-only (get-token-uri (batch-id uint))
    (ok none)
)

;; Get batch owner
(define-read-only (get-owner (batch-id uint))
    (ok (nft-get-owner? pill-batch batch-id))
)

;; Get batch information
(define-read-only (get-batch-info (batch-id uint))
    (ok (map-get? batch-info batch-id))
)

;; Get verification history
(define-read-only (get-verification-history (batch-id uint))
    (ok (map-get? verification-history batch-id))
)

;; Check if a principal is an authorized manufacturer
(define-read-only (is-authorized-manufacturer (manufacturer principal))
    (default-to false (map-get? authorized-manufacturers manufacturer))
)

;; Check if batch is verified
(define-read-only (is-batch-verified (batch-id uint))
    (match (map-get? batch-info batch-id)
        batch-data (ok (get verification-status batch-data))
        (ok false)
    )
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions

;; Initialize contract owner as authorized manufacturer
(map-set authorized-manufacturers contract-owner true)
