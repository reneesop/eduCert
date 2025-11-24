;; title: eduCert
;; version: 1.0.0
;; summary: Issues verifiable academic credentials as authenticity NFTs
;; description: A smart contract that allows trusted institutions to issue
;; academic credentials as NFTs, providing decentralized, on-chain proof of qualification

;; traits
;; SIP-009 NFT-compatible functions are implemented below

;; token definitions
(define-non-fungible-token academic-credential uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-credential-exists (err u102))
(define-constant err-credential-not-found (err u103))
(define-constant err-invalid-recipient (err u104))
(define-constant err-institution-not-approved (err u105))
(define-constant err-credential-revoked (err u106))

;; data vars
(define-data-var last-credential-id uint u0)

;; data maps
;; Track approved institutions (signers)
(define-map approved-institutions principal bool)

;; Store credential metadata
(define-map credential-data
    uint
    {
        recipient: principal,
        institution: principal,
        credential-type: (string-ascii 50),
        credential-name: (string-ascii 100),
        issue-date: uint,
        revoked: bool
    }
)

;; Map to track credentials by recipient
(define-map recipient-credentials
    principal
    (list 50 uint)
)

;; public functions

;; Initialize contract - add contract owner as first approved institution
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set approved-institutions contract-owner true))
    )
)

;; Add an approved institution (only contract owner can do this)
(define-public (add-institution (institution principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set approved-institutions institution true))
    )
)

;; Remove an institution's approval
(define-public (remove-institution (institution principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set approved-institutions institution false))
    )
)

;; Issue a new academic credential NFT
(define-public (issue-credential
    (recipient principal)
    (credential-type (string-ascii 50))
    (credential-name (string-ascii 100)))
    (let
        (
            (credential-id (+ (var-get last-credential-id) u1))
            (current-credentials (default-to (list) (map-get? recipient-credentials recipient)))
        )
        ;; Verify the issuer is an approved institution
        (asserts! (default-to false (map-get? approved-institutions tx-sender)) err-institution-not-approved)
        ;; Verify recipient is valid
        (asserts! (not (is-eq recipient contract-owner)) err-invalid-recipient)

        ;; Mint the NFT
        (try! (nft-mint? academic-credential credential-id recipient))

        ;; Store credential metadata
        (map-set credential-data credential-id {
            recipient: recipient,
            institution: tx-sender,
            credential-type: credential-type,
            credential-name: credential-name,
            issue-date: stacks-block-height,
            revoked: false
        })

        ;; Update recipient's credential list
        (map-set recipient-credentials recipient (unwrap-panic (as-max-len? (append current-credentials credential-id) u50)))

        ;; Update last credential ID
        (var-set last-credential-id credential-id)

        (ok credential-id)
    )
)

;; Revoke a credential (only the issuing institution can revoke)
(define-public (revoke-credential (credential-id uint))
    (let
        (
            (credential (unwrap! (map-get? credential-data credential-id) err-credential-not-found))
        )
        ;; Only the institution that issued it can revoke
        (asserts! (is-eq tx-sender (get institution credential)) err-not-authorized)
        ;; Check if already revoked
        (asserts! (not (get revoked credential)) err-credential-revoked)

        ;; Mark as revoked
        (ok (map-set credential-data credential-id (merge credential { revoked: true })))
    )
)

;; Transfer credential (standard NFT transfer)
(define-public (transfer (credential-id uint) (sender principal) (recipient principal))
    (let
        (
            (credential (unwrap! (map-get? credential-data credential-id) err-credential-not-found))
        )
        ;; Check if credential is revoked
        (asserts! (not (get revoked credential)) err-credential-revoked)
        ;; Verify sender owns the credential
        (asserts! (is-eq sender tx-sender) err-not-authorized)

        ;; Transfer the NFT
        (try! (nft-transfer? academic-credential credential-id sender recipient))

        (ok true)
    )
)

;; read only functions

;; Get the last token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-credential-id))
)

;; Get the token URI (returns none as we store data on-chain)
(define-read-only (get-token-uri (credential-id uint))
    (ok none)
)

;; Get the owner of a credential
(define-read-only (get-owner (credential-id uint))
    (ok (nft-get-owner? academic-credential credential-id))
)

;; Check if an institution is approved
(define-read-only (is-institution-approved (institution principal))
    (ok (default-to false (map-get? approved-institutions institution)))
)

;; Get credential details
(define-read-only (get-credential-data (credential-id uint))
    (ok (map-get? credential-data credential-id))
)

;; Get all credentials for a recipient
(define-read-only (get-recipient-credentials (recipient principal))
    (ok (map-get? recipient-credentials recipient))
)

;; Verify if a credential is valid (exists, not revoked, and owned by the claimed owner)
(define-read-only (verify-credential (credential-id uint) (claimed-owner principal))
    (match (map-get? credential-data credential-id)
        credential
        (ok {
            valid: (and
                (not (get revoked credential))
                (is-eq (some claimed-owner) (nft-get-owner? academic-credential credential-id))
            ),
            credential-data: (some credential)
        })
        (ok { valid: false, credential-data: none })
    )
)

;; Get the contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)
