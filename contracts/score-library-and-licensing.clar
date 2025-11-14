
;; title: score-library-and-licensing
;; version: 1.0.0
;; summary: Manages score library, licensing, and access to public domain and contemporary works
;; description: Provides access to scores, handles licensing, rental agreements, and composer connections

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-already-exists (err u202))
(define-constant err-invalid-license (err u203))
(define-constant err-unauthorized (err u204))
(define-constant err-rental-expired (err u205))
(define-constant err-invalid-price (err u206))

;; License types
(define-constant license-public-domain u1)
(define-constant license-contemporary u2)
(define-constant license-rental u3)
(define-constant license-commissioned u4)

;; Data Variables
(define-data-var score-id-nonce uint u0)
(define-data-var publisher-id-nonce uint u0)
(define-data-var commission-id-nonce uint u0)
(define-data-var rental-id-nonce uint u0)

;; Data Maps

;; Score library database
(define-map score-library
  uint
  {
    title: (string-ascii 100),
    composer: (string-ascii 50),
    license-type: uint,
    edition-quality: (string-ascii 20),
    instrumentation: (string-ascii 100),
    publisher-id: uint,
    year-composed: uint,
    is-public-domain: bool,
    download-url: (string-ascii 200),
    added-by: principal,
    access-count: uint
  }
)

;; Publishers and contacts
(define-map publishers
  uint
  {
    name: (string-ascii 100),
    contact-info: (string-ascii 200),
    website: (string-ascii 100),
    specialty: (string-ascii 50),
    is-verified: bool,
    added-at: uint
  }
)

;; Composer database
(define-map composers
  principal
  {
    name: (string-ascii 50),
    bio: (string-ascii 300),
    website: (string-ascii 100),
    available-for-commission: bool,
    commission-rate: uint,
    works-count: uint
  }
)

;; Rental agreements for expensive scores
(define-map rental-agreements
  uint
  {
    score-id: uint,
    renter: principal,
    rental-start: uint,
    rental-end: uint,
    deposit-amount: uint,
    is-active: bool,
    returned: bool
  }
)

;; Commission opportunities
(define-map commission-opportunities
  uint
  {
    composer: principal,
    performer: principal,
    work-description: (string-ascii 300),
    proposed-fee: uint,
    deadline: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

;; Premiere opportunities tracking
(define-map premiere-opportunities
  uint
  {
    score-id: uint,
    composer: principal,
    work-title: (string-ascii 100),
    premiere-date: uint,
    venue: (string-ascii 100),
    performer: principal,
    is-completed: bool
  }
)

;; User access permissions
(define-map access-permissions
  { user: principal, score-id: uint }
  {
    granted-at: uint,
    access-level: uint,
    expires-at: uint
  }
)

;; Public Functions

;; Add a score to the library
(define-public (add-score
  (title (string-ascii 100))
  (composer (string-ascii 50))
  (license-type uint)
  (edition-quality (string-ascii 20))
  (instrumentation (string-ascii 100))
  (publisher-id uint)
  (year-composed uint)
  (is-public-domain bool)
  (download-url (string-ascii 200))
)
  (let
    (
      (new-id (+ (var-get score-id-nonce) u1))
    )
    (asserts! (or (is-eq license-type license-public-domain) 
                  (is-eq license-type license-contemporary)
                  (is-eq license-type license-rental)
                  (is-eq license-type license-commissioned)) err-invalid-license)
    (map-set score-library new-id {
      title: title,
      composer: composer,
      license-type: license-type,
      edition-quality: edition-quality,
      instrumentation: instrumentation,
      publisher-id: publisher-id,
      year-composed: year-composed,
      is-public-domain: is-public-domain,
      download-url: download-url,
      added-by: tx-sender,
      access-count: u0
    })
    (var-set score-id-nonce new-id)
    (ok new-id)
  )
)

;; Add a publisher
(define-public (add-publisher
  (name (string-ascii 100))
  (contact-info (string-ascii 200))
  (website (string-ascii 100))
  (specialty (string-ascii 50))
)
  (let
    (
      (new-id (+ (var-get publisher-id-nonce) u1))
    )
    (map-set publishers new-id {
      name: name,
      contact-info: contact-info,
      website: website,
      specialty: specialty,
      is-verified: false,
      added-at: stacks-block-height
    })
    (var-set publisher-id-nonce new-id)
    (ok new-id)
  )
)

;; Register as a composer
(define-public (register-composer
  (name (string-ascii 50))
  (bio (string-ascii 300))
  (website (string-ascii 100))
  (available-for-commission bool)
  (commission-rate uint)
)
  (begin
    (asserts! (> commission-rate u0) err-invalid-price)
    (ok (map-set composers tx-sender {
      name: name,
      bio: bio,
      website: website,
      available-for-commission: available-for-commission,
      commission-rate: commission-rate,
      works-count: u0
    }))
  )
)

;; Create a rental agreement
(define-public (create-rental-agreement
  (score-id uint)
  (rental-duration uint)
  (deposit-amount uint)
)
  (let
    (
      (new-id (+ (var-get rental-id-nonce) u1))
      (score (unwrap! (map-get? score-library score-id) err-not-found))
    )
    (asserts! (is-eq (get license-type score) license-rental) err-invalid-license)
    (map-set rental-agreements new-id {
      score-id: score-id,
      renter: tx-sender,
      rental-start: stacks-block-height,
      rental-end: (+ stacks-block-height rental-duration),
      deposit-amount: deposit-amount,
      is-active: true,
      returned: false
    })
    (var-set rental-id-nonce new-id)
    (ok new-id)
  )
)

;; Return a rental
(define-public (return-rental (rental-id uint))
  (let
    (
      (rental (unwrap! (map-get? rental-agreements rental-id) err-not-found))
    )
    (asserts! (is-eq (get renter rental) tx-sender) err-unauthorized)
    (asserts! (get is-active rental) err-not-found)
    (ok (map-set rental-agreements rental-id (merge rental {
      is-active: false,
      returned: true
    })))
  )
)

;; Create a commission opportunity
(define-public (create-commission
  (composer principal)
  (work-description (string-ascii 300))
  (proposed-fee uint)
  (deadline uint)
)
  (let
    (
      (new-id (+ (var-get commission-id-nonce) u1))
      (composer-profile (unwrap! (map-get? composers composer) err-not-found))
    )
    (asserts! (get available-for-commission composer-profile) err-unauthorized)
    (asserts! (> proposed-fee u0) err-invalid-price)
    (map-set commission-opportunities new-id {
      composer: composer,
      performer: tx-sender,
      work-description: work-description,
      proposed-fee: proposed-fee,
      deadline: deadline,
      status: "pending",
      created-at: stacks-block-height
    })
    (var-set commission-id-nonce new-id)
    (ok new-id)
  )
)

;; Register a premiere opportunity
(define-public (register-premiere
  (score-id uint)
  (work-title (string-ascii 100))
  (premiere-date uint)
  (venue (string-ascii 100))
)
  (let
    (
      (composer-profile (unwrap! (map-get? composers tx-sender) err-not-found))
    )
    (ok (map-set premiere-opportunities score-id {
      score-id: score-id,
      composer: tx-sender,
      work-title: work-title,
      premiere-date: premiere-date,
      venue: venue,
      performer: tx-sender,
      is-completed: false
    }))
  )
)

;; Grant access to a score
(define-public (grant-score-access (user principal) (score-id uint) (access-level uint) (duration uint))
  (let
    (
      (score (unwrap! (map-get? score-library score-id) err-not-found))
    )
    (ok (map-set access-permissions { user: user, score-id: score-id } {
      granted-at: stacks-block-height,
      access-level: access-level,
      expires-at: (+ stacks-block-height duration)
    }))
  )
)

;; Increment score access count
(define-public (record-score-access (score-id uint))
  (let
    (
      (score (unwrap! (map-get? score-library score-id) err-not-found))
    )
    (ok (map-set score-library score-id (merge score {
      access-count: (+ (get access-count score) u1)
    })))
  )
)

;; Read-only Functions

;; Get score details
(define-read-only (get-score (score-id uint))
  (ok (map-get? score-library score-id))
)

;; Get publisher details
(define-read-only (get-publisher (publisher-id uint))
  (ok (map-get? publishers publisher-id))
)

;; Get composer profile
(define-read-only (get-composer (composer principal))
  (ok (map-get? composers composer))
)

;; Get rental agreement
(define-read-only (get-rental-agreement (rental-id uint))
  (ok (map-get? rental-agreements rental-id))
)

;; Get commission details
(define-read-only (get-commission (commission-id uint))
  (ok (map-get? commission-opportunities commission-id))
)

;; Get premiere opportunity
(define-read-only (get-premiere (score-id uint))
  (ok (map-get? premiere-opportunities score-id))
)

;; Check if user has access to a score
(define-read-only (has-score-access (user principal) (score-id uint))
  (match (map-get? access-permissions { user: user, score-id: score-id })
    permission (ok (> (get expires-at permission) stacks-block-height))
    (ok false)
  )
)

;; Check if rental is active
(define-read-only (is-rental-active (rental-id uint))
  (match (map-get? rental-agreements rental-id)
    rental (ok (and (get is-active rental) (not (get returned rental))))
    err-not-found
  )
)

;; Get total scores in library
(define-read-only (get-total-scores)
  (ok (var-get score-id-nonce))
)

;; Get total publishers
(define-read-only (get-total-publishers)
  (ok (var-get publisher-id-nonce))
)

;; Get score access count
(define-read-only (get-score-access-count (score-id uint))
  (match (map-get? score-library score-id)
    score (ok (get access-count score))
    err-not-found
  )
)
