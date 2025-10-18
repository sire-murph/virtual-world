
;; title: virtual-world
;; version: 1.0.0
;; summary: IP registry for metaverse environments and virtual world design ownership
;; description: A smart contract that enables registration, transfer, and management of
;; intellectual property rights for virtual world designs in metaverse environments.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-transfer (err u104))
(define-constant err-invalid-metadata (err u105))

;; data vars
;;
(define-data-var ip-registry-nonce uint u0)

;; data maps
;;
;; Maps IP registry ID to its details
(define-map ip-registries
    uint
    {
        owner: principal,
        name: (string-ascii 100),
        description: (string-utf8 500),
        metadata-uri: (string-ascii 256),
        registered-at: uint,
        last-updated: uint
    }
)

;; Maps owner to list of their IP registry IDs (for lookup)
(define-map owner-registry-count principal uint)

;; Maps a unique hash to registry ID to prevent duplicate registrations
(define-map registry-hash-to-id (buff 32) uint)

;; Maps registry ID to licensing terms
(define-map ip-licenses
    uint
    {
        license-type: (string-ascii 50),
        terms: (string-utf8 1000),
        is-transferable: bool,
        is-commercial: bool
    }
)

;; public functions
;;

;; Register a new IP for a virtual world design
(define-public (register-ip
    (name (string-ascii 100))
    (description (string-utf8 500))
    (metadata-uri (string-ascii 256))
    (content-hash (buff 32))
)
    (let
        (
            (registry-id (+ (var-get ip-registry-nonce) u1))
            (caller tx-sender)
        )
        ;; Validate inputs
        (asserts! (> (len name) u0) err-invalid-metadata)
        (asserts! (> (len metadata-uri) u0) err-invalid-metadata)

        ;; Check if content hash already registered
        (asserts! (is-none (map-get? registry-hash-to-id content-hash)) err-already-exists)

        ;; Create registry entry
        (map-set ip-registries registry-id
            {
                owner: caller,
                name: name,
                description: description,
                metadata-uri: metadata-uri,
                registered-at: block-height,
                last-updated: block-height
            }
        )

        ;; Map content hash to registry ID
        (map-set registry-hash-to-id content-hash registry-id)

        ;; Update owner's registry count
        (map-set owner-registry-count caller
            (+ (default-to u0 (map-get? owner-registry-count caller)) u1)
        )

        ;; Increment nonce
        (var-set ip-registry-nonce registry-id)

        (ok registry-id)
    )
)

;; Transfer IP ownership to another principal
(define-public (transfer-ip (registry-id uint) (new-owner principal))
    (let
        (
            (registry (unwrap! (map-get? ip-registries registry-id) err-not-found))
            (current-owner (get owner registry))
            (caller tx-sender)
        )
        ;; Verify caller is current owner
        (asserts! (is-eq caller current-owner) err-unauthorized)

        ;; Verify new owner is different
        (asserts! (not (is-eq current-owner new-owner)) err-invalid-transfer)

        ;; Update registry with new owner
        (map-set ip-registries registry-id
            (merge registry {
                owner: new-owner,
                last-updated: block-height
            })
        )

        ;; Update registry counts
        (map-set owner-registry-count current-owner
            (- (default-to u0 (map-get? owner-registry-count current-owner)) u1)
        )
        (map-set owner-registry-count new-owner
            (+ (default-to u0 (map-get? owner-registry-count new-owner)) u1)
        )

        (ok true)
    )
)

;; Update IP metadata (only by owner)
(define-public (update-metadata
    (registry-id uint)
    (description (string-utf8 500))
    (metadata-uri (string-ascii 256))
)
    (let
        (
            (registry (unwrap! (map-get? ip-registries registry-id) err-not-found))
            (caller tx-sender)
        )
        ;; Verify caller is owner
        (asserts! (is-eq caller (get owner registry)) err-unauthorized)

        ;; Validate inputs
        (asserts! (> (len metadata-uri) u0) err-invalid-metadata)

        ;; Update registry
        (map-set ip-registries registry-id
            (merge registry {
                description: description,
                metadata-uri: metadata-uri,
                last-updated: block-height
            })
        )

        (ok true)
    )
)

;; Set or update licensing terms for an IP
(define-public (set-license
    (registry-id uint)
    (license-type (string-ascii 50))
    (terms (string-utf8 1000))
    (is-transferable bool)
    (is-commercial bool)
)
    (let
        (
            (registry (unwrap! (map-get? ip-registries registry-id) err-not-found))
            (caller tx-sender)
        )
        ;; Verify caller is owner
        (asserts! (is-eq caller (get owner registry)) err-unauthorized)

        ;; Validate inputs
        (asserts! (> (len license-type) u0) err-invalid-metadata)

        ;; Set license
        (map-set ip-licenses registry-id
            {
                license-type: license-type,
                terms: terms,
                is-transferable: is-transferable,
                is-commercial: is-commercial
            }
        )

        (ok true)
    )
)

;; read only functions
;;

;; Get IP registry details
(define-read-only (get-ip-registry (registry-id uint))
    (ok (map-get? ip-registries registry-id))
)

;; Get license details for an IP
(define-read-only (get-ip-license (registry-id uint))
    (ok (map-get? ip-licenses registry-id))
)

;; Get registry ID by content hash
(define-read-only (get-registry-by-hash (content-hash (buff 32)))
    (ok (map-get? registry-hash-to-id content-hash))
)

;; Get number of registries owned by a principal
(define-read-only (get-owner-registry-count (owner principal))
    (ok (default-to u0 (map-get? owner-registry-count owner)))
)

;; Get current registry nonce (total registrations)
(define-read-only (get-total-registrations)
    (ok (var-get ip-registry-nonce))
)

;; Check if a principal owns a specific IP
(define-read-only (is-ip-owner (registry-id uint) (account principal))
    (match (map-get? ip-registries registry-id)
        registry (ok (is-eq (get owner registry) account))
        (ok false)
    )
)

;; private functions
;;
