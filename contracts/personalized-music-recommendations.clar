
;; title: personalized-music-recommendations
;; version: 1.0.0
;; summary: Intelligent recommendation system for clarinet music based on skill level and preferences
;; description: Analyzes playing history, categorizes repertoire, suggests progressions, and creates themed programs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-skill-level (err u103))
(define-constant err-invalid-rating (err u104))
(define-constant err-unauthorized (err u105))

;; Skill level constants (1-10 scale)
(define-constant min-skill-level u1)
(define-constant max-skill-level u10)

;; Data Variables
(define-data-var piece-id-nonce uint u0)
(define-data-var user-profile-count uint u0)
(define-data-var recommendation-count uint u0)

;; Data Maps

;; User profiles storing preferences and skill level
(define-map user-profiles
  principal
  {
    skill-level: uint,
    preferred-period: (string-ascii 20),
    preferred-style: (string-ascii 20),
    created-at: uint,
    pieces-completed: uint
  }
)

;; Music pieces database
(define-map music-pieces
  uint
  {
    title: (string-ascii 100),
    composer: (string-ascii 50),
    difficulty-level: uint,
    period: (string-ascii 20),
    style: (string-ascii 20),
    duration-minutes: uint,
    technical-demands: (string-ascii 100),
    character: (string-ascii 50),
    is-contemporary: bool,
    is-underperformed: bool,
    added-by: principal
  }
)

;; User performance history
(define-map performance-history
  { user: principal, piece-id: uint }
  {
    completed-at: uint,
    rating: uint,
    notes: (string-ascii 200)
  }
)

;; Skill progression tracking
(define-map skill-progressions
  { user: principal, skill-area: (string-ascii 50) }
  {
    current-level: uint,
    pieces-practiced: uint,
    last-updated: uint
  }
)

;; Recital programs
(define-map recital-programs
  { user: principal, program-id: uint }
  {
    theme: (string-ascii 100),
    total-duration: uint,
    piece-count: uint,
    created-at: uint
  }
)

;; Public Functions

;; Create or update user profile
(define-public (create-user-profile (skill-level uint) (preferred-period (string-ascii 20)) (preferred-style (string-ascii 20)))
  (begin
    (asserts! (and (>= skill-level min-skill-level) (<= skill-level max-skill-level)) err-invalid-skill-level)
    (ok (map-set user-profiles tx-sender {
      skill-level: skill-level,
      preferred-period: preferred-period,
      preferred-style: preferred-style,
      created-at: stacks-block-height,
      pieces-completed: u0
    }))
  )
)

;; Add a new music piece to the database
(define-public (add-music-piece
  (title (string-ascii 100))
  (composer (string-ascii 50))
  (difficulty-level uint)
  (period (string-ascii 20))
  (style (string-ascii 20))
  (duration-minutes uint)
  (technical-demands (string-ascii 100))
  (character (string-ascii 50))
  (is-contemporary bool)
  (is-underperformed bool)
)
  (let
    (
      (new-id (+ (var-get piece-id-nonce) u1))
    )
    (asserts! (and (>= difficulty-level min-skill-level) (<= difficulty-level max-skill-level)) err-invalid-skill-level)
    (map-set music-pieces new-id {
      title: title,
      composer: composer,
      difficulty-level: difficulty-level,
      period: period,
      style: style,
      duration-minutes: duration-minutes,
      technical-demands: technical-demands,
      character: character,
      is-contemporary: is-contemporary,
      is-underperformed: is-underperformed,
      added-by: tx-sender
    })
    (var-set piece-id-nonce new-id)
    (ok new-id)
  )
)

;; Record a completed performance
(define-public (record-performance (piece-id uint) (rating uint) (notes (string-ascii 200)))
  (let
    (
      (user-profile (unwrap! (map-get? user-profiles tx-sender) err-not-found))
      (piece (unwrap! (map-get? music-pieces piece-id) err-not-found))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    (map-set performance-history { user: tx-sender, piece-id: piece-id } {
      completed-at: stacks-block-height,
      rating: rating,
      notes: notes
    })
    (map-set user-profiles tx-sender (merge user-profile {
      pieces-completed: (+ (get pieces-completed user-profile) u1)
    }))
    (ok true)
  )
)

;; Update skill progression for a specific area
(define-public (update-skill-progression (skill-area (string-ascii 50)) (current-level uint))
  (let
    (
      (existing (default-to 
        { current-level: u0, pieces-practiced: u0, last-updated: u0 }
        (map-get? skill-progressions { user: tx-sender, skill-area: skill-area })
      ))
    )
    (asserts! (and (>= current-level min-skill-level) (<= current-level max-skill-level)) err-invalid-skill-level)
    (ok (map-set skill-progressions { user: tx-sender, skill-area: skill-area } {
      current-level: current-level,
      pieces-practiced: (+ (get pieces-practiced existing) u1),
      last-updated: stacks-block-height
    }))
  )
)

;; Create a recital program
(define-public (create-recital-program (program-id uint) (theme (string-ascii 100)) (total-duration uint) (piece-count uint))
  (begin
    (asserts! (is-some (map-get? user-profiles tx-sender)) err-not-found)
    (ok (map-set recital-programs { user: tx-sender, program-id: program-id } {
      theme: theme,
      total-duration: total-duration,
      piece-count: piece-count,
      created-at: stacks-block-height
    }))
  )
)

;; Read-only Functions

;; Get user profile
(define-read-only (get-user-profile (user principal))
  (ok (map-get? user-profiles user))
)

;; Get music piece details
(define-read-only (get-music-piece (piece-id uint))
  (ok (map-get? music-pieces piece-id))
)

;; Get performance history for a user and piece
(define-read-only (get-performance-history (user principal) (piece-id uint))
  (ok (map-get? performance-history { user: user, piece-id: piece-id }))
)

;; Get skill progression for a user in a specific area
(define-read-only (get-skill-progression (user principal) (skill-area (string-ascii 50)))
  (ok (map-get? skill-progressions { user: user, skill-area: skill-area }))
)

;; Get recital program
(define-read-only (get-recital-program (user principal) (program-id uint))
  (ok (map-get? recital-programs { user: user, program-id: program-id }))
)

;; Check if a piece matches user skill level (within 2 levels)
(define-read-only (is-appropriate-difficulty (user principal) (piece-id uint))
  (let
    (
      (user-profile (unwrap! (map-get? user-profiles user) err-not-found))
      (piece (unwrap! (map-get? music-pieces piece-id) err-not-found))
      (skill-level (get skill-level user-profile))
      (piece-difficulty (get difficulty-level piece))
    )
    (ok (and 
      (>= piece-difficulty (if (>= skill-level u2) (- skill-level u2) u1))
      (<= piece-difficulty (+ skill-level u2))
    ))
  )
)

;; Get total pieces completed by user
(define-read-only (get-user-completion-count (user principal))
  (match (map-get? user-profiles user)
    profile (ok (get pieces-completed profile))
    err-not-found
  )
)

;; Get current piece ID nonce
(define-read-only (get-piece-count)
  (ok (var-get piece-id-nonce))
)
