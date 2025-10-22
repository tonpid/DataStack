;; title: DataStack
;; version: 1.0.0
;; summary: Next-gen storage token covering DNA data storage, holographic memory, and quantum storage research
;; description: A fungible token system for managing and incentivizing next-generation storage technologies

;; traits
;; SIP-010 Fungible Token Trait

;; token definitions
(define-fungible-token datastack-token u1000000000000000) ;; 1 quadrillion tokens max supply

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-transfer-failed (err u104))
(define-constant err-storage-type-invalid (err u105))
(define-constant err-already-registered (err u106))
(define-constant err-not-registered (err u107))

;; Storage technology types
(define-constant STORAGE-DNA u1)
(define-constant STORAGE-HOLOGRAPHIC u2)
(define-constant STORAGE-QUANTUM u3)

;; data vars
(define-data-var token-name (string-ascii 32) "DataStack Token")
(define-data-var token-symbol (string-ascii 10) "DSTACK")
(define-data-var token-decimals uint u6)
(define-data-var token-uri (optional (string-utf8 256)) none)
(define-data-var total-research-projects uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Track storage provider registrations
(define-map storage-providers
    principal
    {
        storage-type: uint,
        capacity-bytes: uint,
        registered-at: uint,
        is-active: bool
    }
)

;; Track research projects
(define-map research-projects
    uint
    {
        project-id: uint,
        researcher: principal,
        storage-type: uint,
        funding-required: uint,
        funding-received: uint,
        is-active: bool,
        created-at: uint
    }
)

;; Track user contributions to research
(define-map research-contributions
    { project-id: uint, contributor: principal }
    { amount: uint, contributed-at: uint }
)

;; SIP-010 Standard Functions

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (not (var-get contract-paused)) err-transfer-failed)
        (try! (ft-transfer? datastack-token amount sender recipient))
        (match memo to-print (print to-print) 0x)
        (ok true)
    )
)

;; Get token name
(define-read-only (get-name)
    (ok (var-get token-name))
)

;; Get token symbol
(define-read-only (get-symbol)
    (ok (var-get token-symbol))
)

;; Get token decimals
(define-read-only (get-decimals)
    (ok (var-get token-decimals))
)

;; Get token balance of an address
(define-read-only (get-balance (account principal))
    (ok (ft-get-balance datastack-token account))
)

;; Get total supply
(define-read-only (get-total-supply)
    (ok (ft-get-supply datastack-token))
)

;; Get token URI
(define-read-only (get-token-uri)
    (ok (var-get token-uri))
)

;; Storage Provider Functions

;; Register as a storage provider
(define-public (register-storage-provider (storage-type uint) (capacity-bytes uint))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (or (is-eq storage-type STORAGE-DNA)
                     (or (is-eq storage-type STORAGE-HOLOGRAPHIC)
                         (is-eq storage-type STORAGE-QUANTUM))) err-storage-type-invalid)
        (asserts! (> capacity-bytes u0) err-invalid-amount)
        (asserts! (is-none (map-get? storage-providers caller)) err-already-registered)

        (map-set storage-providers caller {
            storage-type: storage-type,
            capacity-bytes: capacity-bytes,
            registered-at: stacks-block-height,
            is-active: true
        })
        (ok true)
    )
)

;; Update storage provider capacity
(define-public (update-provider-capacity (new-capacity uint))
    (let
        (
            (caller tx-sender)
            (provider-data (unwrap! (map-get? storage-providers caller) err-not-registered))
        )
        (asserts! (> new-capacity u0) err-invalid-amount)

        (map-set storage-providers caller
            (merge provider-data { capacity-bytes: new-capacity })
        )
        (ok true)
    )
)

;; Deactivate storage provider
(define-public (deactivate-provider)
    (let
        (
            (caller tx-sender)
            (provider-data (unwrap! (map-get? storage-providers caller) err-not-registered))
        )
        (map-set storage-providers caller
            (merge provider-data { is-active: false })
        )
        (ok true)
    )
)

;; Research Project Functions

;; Create a new research project
(define-public (create-research-project (storage-type uint) (funding-required uint))
    (let
        (
            (project-id (+ (var-get total-research-projects) u1))
            (caller tx-sender)
        )
        (asserts! (or (is-eq storage-type STORAGE-DNA)
                     (or (is-eq storage-type STORAGE-HOLOGRAPHIC)
                         (is-eq storage-type STORAGE-QUANTUM))) err-storage-type-invalid)
        (asserts! (> funding-required u0) err-invalid-amount)

        (map-set research-projects project-id {
            project-id: project-id,
            researcher: caller,
            storage-type: storage-type,
            funding-required: funding-required,
            funding-received: u0,
            is-active: true,
            created-at: stacks-block-height
        })

        (var-set total-research-projects project-id)
        (ok project-id)
    )
)

;; Contribute to a research project
(define-public (contribute-to-research (project-id uint) (amount uint))
    (let
        (
            (caller tx-sender)
            (project (unwrap! (map-get? research-projects project-id) err-not-registered))
            (current-contribution (default-to { amount: u0, contributed-at: u0 }
                (map-get? research-contributions { project-id: project-id, contributor: caller })))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (get is-active project) err-not-registered)
        (asserts! (>= (ft-get-balance datastack-token caller) amount) err-insufficient-balance)

        ;; Transfer tokens to the researcher
        (try! (ft-transfer? datastack-token amount caller (get researcher project)))

        ;; Update project funding
        (map-set research-projects project-id
            (merge project {
                funding-received: (+ (get funding-received project) amount)
            })
        )

        ;; Record contribution
        (map-set research-contributions
            { project-id: project-id, contributor: caller }
            {
                amount: (+ (get amount current-contribution) amount),
                contributed-at: stacks-block-height
            }
        )

        (ok true)
    )
)

;; Close research project (only by researcher)
(define-public (close-research-project (project-id uint))
    (let
        (
            (caller tx-sender)
            (project (unwrap! (map-get? research-projects project-id) err-not-registered))
        )
        (asserts! (is-eq caller (get researcher project)) err-not-token-owner)

        (map-set research-projects project-id
            (merge project { is-active: false })
        )
        (ok true)
    )
)

;; Admin Functions

;; Mint new tokens (only contract owner)
(define-public (mint (amount uint) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> amount u0) err-invalid-amount)
        (ft-mint? datastack-token amount recipient)
    )
)

;; Burn tokens
(define-public (burn (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (asserts! (>= (ft-get-balance datastack-token tx-sender) amount) err-insufficient-balance)
        (ft-burn? datastack-token amount tx-sender)
    )
)

;; Set token URI (only contract owner)
(define-public (set-token-uri (new-uri (string-utf8 256)))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set token-uri (some new-uri))
        (ok true)
    )
)

;; Pause/unpause contract (only contract owner)
(define-public (set-contract-paused (paused bool))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set contract-paused paused)
        (ok true)
    )
)

;; Read-Only Functions

;; Get storage provider info
(define-read-only (get-storage-provider (provider principal))
    (map-get? storage-providers provider)
)

;; Get research project info
(define-read-only (get-research-project (project-id uint))
    (map-get? research-projects project-id)
)

;; Get contribution info
(define-read-only (get-contribution (project-id uint) (contributor principal))
    (map-get? research-contributions { project-id: project-id, contributor: contributor })
)

;; Get total research projects
(define-read-only (get-total-research-projects)
    (ok (var-get total-research-projects))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
    (ok (var-get contract-paused))
)

;; Get storage type name
(define-read-only (get-storage-type-name (storage-type uint))
    (ok
        (if (is-eq storage-type STORAGE-DNA)
            "DNA Storage"
            (if (is-eq storage-type STORAGE-HOLOGRAPHIC)
                "Holographic Memory"
                (if (is-eq storage-type STORAGE-QUANTUM)
                    "Quantum Storage"
                    "Unknown"
                )
            )
        )
    )
)
