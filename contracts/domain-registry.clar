;; title: domain-registry
;; version: 1.0.0
;; summary: A blockchain-based decentralized domain name system
;; description: Registers domains with ownership records, manages DNS-like resolution to addresses,
;; handles domain renewals and expiration, and supports subdomain creation and management.

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-DOMAIN-NOT-FOUND (err u101))
(define-constant ERR-DOMAIN-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-DOMAIN-NAME (err u103))
(define-constant ERR-DOMAIN-EXPIRED (err u104))
(define-constant ERR-DOMAIN-NOT-EXPIRED (err u105))
(define-constant ERR-INVALID-RENEWAL (err u106))
(define-constant ERR-SUBDOMAIN-EXISTS (err u107))
(define-constant ERR-NOT-PARENT-OWNER (err u108))

(define-constant REGISTRATION-PERIOD u52560) ;; ~1 year in blocks (assuming 10 min blocks)
(define-constant GRACE-PERIOD u2628) ;; ~50 days grace period
(define-constant MIN-DOMAIN-LENGTH u3)
(define-constant MAX-DOMAIN-LENGTH u64)

;; data vars
(define-data-var total-domains-registered uint u0)

;; data maps
(define-map domains
  (string-ascii 64)
  {
    owner: principal,
    registered-at: uint,
    expires-at: uint,
    resolved-address: (optional principal),
    metadata: (string-ascii 256)
  }
)

(define-map subdomains
  {parent: (string-ascii 64), subdomain: (string-ascii 64)}
  {
    owner: principal,
    created-at: uint,
    resolved-address: (optional principal)
  }
)

(define-map user-domain-count
  principal
  uint
)

(define-map domain-renewal-count
  (string-ascii 64)
  uint
)

;; private functions
(define-private (is-valid-domain-name (name (string-ascii 64)))
  (let
    (
      (length (len name))
    )
    (and
      (>= length MIN-DOMAIN-LENGTH)
      (<= length MAX-DOMAIN-LENGTH)
    )
  )
)

(define-private (is-domain-expired (expires-at uint))
  (> stacks-block-height expires-at)
)

(define-private (is-in-grace-period (expires-at uint))
  (and
    (> stacks-block-height expires-at)
    (<= stacks-block-height (+ expires-at GRACE-PERIOD))
  )
)

(define-private (increment-user-domains (user principal))
  (let
    (
      (current-count (default-to u0 (map-get? user-domain-count user)))
    )
    (map-set user-domain-count user (+ current-count u1))
  )
)

(define-private (decrement-user-domains (user principal))
  (let
    (
      (current-count (default-to u0 (map-get? user-domain-count user)))
    )
    (if (> current-count u0)
      (map-set user-domain-count user (- current-count u1))
      false
    )
  )
)

;; public functions
(define-public (register-domain (name (string-ascii 64)) (metadata (string-ascii 256)))
  (let
    (
      (existing-domain (map-get? domains name))
    )
    (asserts! (is-valid-domain-name name) ERR-INVALID-DOMAIN-NAME)
    
    ;; Check if domain exists and is not expired
    (match existing-domain
      domain
        (begin
          (asserts! (is-domain-expired (get expires-at domain)) ERR-DOMAIN-ALREADY-EXISTS)
          ;; Domain expired, can be re-registered
          (decrement-user-domains (get owner domain))
        )
      true
    )
    
    (map-set domains name {
      owner: tx-sender,
      registered-at: stacks-block-height,
      expires-at: (+ stacks-block-height REGISTRATION-PERIOD),
      resolved-address: (some tx-sender),
      metadata: metadata
    })
    
    (increment-user-domains tx-sender)
    (var-set total-domains-registered (+ (var-get total-domains-registered) u1))
    
    (ok true)
  )
)

(define-public (renew-domain (name (string-ascii 64)))
  (let
    (
      (domain (unwrap! (map-get? domains name) ERR-DOMAIN-NOT-FOUND))
      (current-renewals (default-to u0 (map-get? domain-renewal-count name)))
    )
    (asserts! (is-eq tx-sender (get owner domain)) ERR-NOT-AUTHORIZED)
    
    ;; Can renew if not expired or in grace period
    (asserts! 
      (or 
        (not (is-domain-expired (get expires-at domain)))
        (is-in-grace-period (get expires-at domain))
      )
      ERR-DOMAIN-EXPIRED
    )
    
    (map-set domains name (merge domain {
      expires-at: (+ (get expires-at domain) REGISTRATION-PERIOD)
    }))
    
    (map-set domain-renewal-count name (+ current-renewals u1))
    
    (ok true)
  )
)

(define-public (transfer-domain (name (string-ascii 64)) (new-owner principal))
  (let
    (
      (domain (unwrap! (map-get? domains name) ERR-DOMAIN-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner domain)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-domain-expired (get expires-at domain))) ERR-DOMAIN-EXPIRED)
    
    (map-set domains name (merge domain {
      owner: new-owner
    }))
    
    (decrement-user-domains tx-sender)
    (increment-user-domains new-owner)
    
    (ok true)
  )
)

(define-public (set-resolved-address (name (string-ascii 64)) (address principal))
  (let
    (
      (domain (unwrap! (map-get? domains name) ERR-DOMAIN-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner domain)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-domain-expired (get expires-at domain))) ERR-DOMAIN-EXPIRED)
    
    (map-set domains name (merge domain {
      resolved-address: (some address)
    }))
    
    (ok true)
  )
)

(define-public (create-subdomain 
    (parent (string-ascii 64))
    (subdomain (string-ascii 64))
    (resolved-address principal)
  )
  (let
    (
      (parent-domain (unwrap! (map-get? domains parent) ERR-DOMAIN-NOT-FOUND))
      (subdomain-key {parent: parent, subdomain: subdomain})
    )
    (asserts! (is-eq tx-sender (get owner parent-domain)) ERR-NOT-PARENT-OWNER)
    (asserts! (not (is-domain-expired (get expires-at parent-domain))) ERR-DOMAIN-EXPIRED)
    (asserts! (is-none (map-get? subdomains subdomain-key)) ERR-SUBDOMAIN-EXISTS)
    
    (map-set subdomains subdomain-key {
      owner: tx-sender,
      created-at: stacks-block-height,
      resolved-address: (some resolved-address)
    })
    
    (ok true)
  )
)

(define-public (update-subdomain-address
    (parent (string-ascii 64))
    (subdomain (string-ascii 64))
    (new-address principal)
  )
  (let
    (
      (subdomain-key {parent: parent, subdomain: subdomain})
      (subdomain-data (unwrap! (map-get? subdomains subdomain-key) ERR-DOMAIN-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get owner subdomain-data)) ERR-NOT-AUTHORIZED)
    
    (map-set subdomains subdomain-key (merge subdomain-data {
      resolved-address: (some new-address)
    }))
    
    (ok true)
  )
)

;; read only functions
(define-read-only (get-domain-info (name (string-ascii 64)))
  (map-get? domains name)
)

(define-read-only (get-domain-owner (name (string-ascii 64)))
  (match (map-get? domains name)
    domain (ok (get owner domain))
    ERR-DOMAIN-NOT-FOUND
  )
)

(define-read-only (resolve-domain (name (string-ascii 64)))
  (match (map-get? domains name)
    domain
      (if (is-domain-expired (get expires-at domain))
        ERR-DOMAIN-EXPIRED
        (ok (get resolved-address domain))
      )
    ERR-DOMAIN-NOT-FOUND
  )
)

(define-read-only (get-subdomain-info (parent (string-ascii 64)) (subdomain (string-ascii 64)))
  (map-get? subdomains {parent: parent, subdomain: subdomain})
)

(define-read-only (resolve-subdomain (parent (string-ascii 64)) (subdomain (string-ascii 64)))
  (match (map-get? subdomains {parent: parent, subdomain: subdomain})
    subdomain-data (ok (get resolved-address subdomain-data))
    ERR-DOMAIN-NOT-FOUND
  )
)

(define-read-only (is-domain-available (name (string-ascii 64)))
  (match (map-get? domains name)
    domain (ok (is-domain-expired (get expires-at domain)))
    (ok true)
  )
)

(define-read-only (get-user-domain-count (user principal))
  (ok (default-to u0 (map-get? user-domain-count user)))
)

(define-read-only (get-total-domains)
  (ok (var-get total-domains-registered))
)

(define-read-only (get-domain-expiry (name (string-ascii 64)))
  (match (map-get? domains name)
    domain (ok (get expires-at domain))
    ERR-DOMAIN-NOT-FOUND
  )
)

(define-read-only (get-renewal-count (name (string-ascii 64)))
  (ok (default-to u0 (map-get? domain-renewal-count name)))
)

(define-read-only (is-owner (name (string-ascii 64)) (user principal))
  (match (map-get? domains name)
    domain (ok (is-eq user (get owner domain)))
    ERR-DOMAIN-NOT-FOUND
  )
)
