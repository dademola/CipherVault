;; Cipher Vault
;; A cryptographic sanctuary where codebreakers solve encrypted puzzles and unlock digital treasures

;; ===========================================
;; CRYPTOGRAPHIC CONSTANTS
;; ===========================================

(define-constant cryptarch tx-sender)
(define-constant err-cryptarch-only (err u100))
(define-constant err-cipher-not-found (err u101))
(define-constant err-already-decrypted (err u102))
(define-constant err-cipher-locked (err u103))
(define-constant err-insufficient-credits (err u104))
(define-constant err-cipher-not-locked (err u105))
(define-constant err-invalid-cipher (err u106))
(define-constant err-no-bounty-available (err u107))
(define-constant err-invalid-puzzle (err u400))
(define-constant err-invalid-passphrase (err u401))
(define-constant err-invalid-timelock (err u402))
(define-constant err-empty-passphrase (err u403))
(define-constant err-already-archived (err u404))
(define-constant err-solution-already-verified (err u405))
(define-constant err-invalid-stake (err u406))
(define-constant err-insufficient-vault-balance (err u407))

;; ===========================================
;; CRYPTOGRAPHIC VARIABLES
;; ===========================================

(define-data-var next-cipher-id uint u1)
(define-data-var vault-stake uint u1000000)
(define-data-var vault-balance uint u0)

;; ===========================================
;; CRYPTOGRAPHIC MAPS
;; ===========================================

(define-map cipher-puzzles 
  { cipher-id: uint }
  {
    encrypted-puzzle: (string-ascii 200),
    master-passphrase: (string-ascii 100),
    puzzle-creator: principal,
    activation-block: uint,
    expiration-block: uint,
    bounty-reserve: uint,
    codebreakers-active: uint,
    successful-decrypts: uint,
    is-locked: bool,
    is-archived: bool
  }
)

(define-map codebreaker-solutions
  { cipher-id: uint, codebreaker: principal }
  { 
    decryption-attempt: (string-ascii 100),
    submitted-at: uint,
    is-correct: (optional bool),
    bounty-claimed: bool
  }
)

(define-map cipher-winners
  { cipher-id: uint }
  { 
    successful-breakers: (list 100 principal),
    bounty-per-breaker: uint
  }
)

(define-map codebreaker-profiles
  { codebreaker: principal }
  {
    puzzles-attempted: uint,
    puzzles-solved: uint,
    total-bounties: uint,
    solve-sequence: uint,
    legendary-sequence: uint
  }
)

;; ===========================================
;; CRYPTOGRAPHIC READ-ONLY FUNCTIONS
;; ===========================================

(define-read-only (get-cipher-puzzle (cipher-id uint))
  (map-get? cipher-puzzles { cipher-id: cipher-id })
)

(define-read-only (get-cipher-metadata (cipher-id uint))
  (match (get-cipher-puzzle cipher-id)
    cipher-data (some {
      encrypted-puzzle: (get encrypted-puzzle cipher-data),
      puzzle-creator: (get puzzle-creator cipher-data),
      expiration-block: (get expiration-block cipher-data),
      bounty-reserve: (get bounty-reserve cipher-data),
      codebreakers-active: (get codebreakers-active cipher-data),
      is-locked: (get is-locked cipher-data)
    })
    none
  )
)

(define-read-only (get-codebreaker-solution (cipher-id uint) (codebreaker principal))
  (map-get? codebreaker-solutions { cipher-id: cipher-id, codebreaker: codebreaker })
)

(define-read-only (get-cipher-winners (cipher-id uint))
  (map-get? cipher-winners { cipher-id: cipher-id })
)

(define-read-only (get-codebreaker-profile (codebreaker principal))
  (default-to 
    { puzzles-attempted: u0, puzzles-solved: u0, total-bounties: u0, solve-sequence: u0, legendary-sequence: u0 }
    (map-get? codebreaker-profiles { codebreaker: codebreaker })
  )
)

(define-read-only (get-current-cipher-id)
  (- (var-get next-cipher-id) u1)
)

(define-read-only (get-next-cipher-id)
  (var-get next-cipher-id)
)

(define-read-only (get-vault-stake)
  (var-get vault-stake)
)

(define-read-only (get-vault-balance)
  (stx-get-balance (as-contract tx-sender))
)

(define-read-only (is-cipher-unlocked (cipher-id uint))
  (match (get-cipher-puzzle cipher-id)
    cipher-data (and 
      (>= block-height (get activation-block cipher-data))
      (< block-height (get expiration-block cipher-data))
      (not (get is-locked cipher-data))
    )
    false
  )
)

(define-read-only (can-claim-bounty (cipher-id uint) (codebreaker principal))
  (match (get-codebreaker-solution cipher-id codebreaker)
    solution-data (and
      (is-some (get is-correct solution-data))
      (is-eq (unwrap-panic (get is-correct solution-data)) true)
      (not (get bounty-claimed solution-data))
    )
    false
  )
)

;; ===========================================
;; CRYPTOGRAPHIC PRIVATE FUNCTIONS
;; ===========================================

(define-private (update-codebreaker-profile (codebreaker principal) (solved bool) (bounties uint))
  (let ((current-profile (get-codebreaker-profile codebreaker)))
    (let ((new-sequence (if solved (+ (get solve-sequence current-profile) u1) u0)))
      (map-set codebreaker-profiles
        { codebreaker: codebreaker }
        {
          puzzles-attempted: (+ (get puzzles-attempted current-profile) u1),
          puzzles-solved: (if solved (+ (get puzzles-solved current-profile) u1) (get puzzles-solved current-profile)),
          total-bounties: (+ (get total-bounties current-profile) bounties),
          solve-sequence: new-sequence,
          legendary-sequence: (if (> new-sequence (get legendary-sequence current-profile)) 
                           new-sequence 
                           (get legendary-sequence current-profile))
        }
      )
    )
  )
)

(define-private (archive-winners (cipher-id uint))
  (match (get-cipher-puzzle cipher-id)
    cipher-data (begin
      (map-set cipher-puzzles
        { cipher-id: cipher-id }
        (merge cipher-data { is-archived: true })
      )
      true
    )
    false
  )
)

(define-private (passphrase-matches (pass1 (string-ascii 100)) (pass2 (string-ascii 100)))
  (is-eq pass1 pass2)
)

;; ===========================================
;; CRYPTOGRAPHIC PUBLIC FUNCTIONS
;; ===========================================

(define-public (create-cipher (encrypted-puzzle (string-ascii 200)) (master-passphrase (string-ascii 100)) (timelock-blocks uint))
  (let ((cipher-id (var-get next-cipher-id)))
    (asserts! (> timelock-blocks u0) err-invalid-timelock)
    (asserts! (> (len encrypted-puzzle) u0) err-invalid-puzzle)
    (asserts! (> (len master-passphrase) u0) err-invalid-passphrase)
    
    (try! (stx-transfer? (var-get vault-stake) tx-sender (as-contract tx-sender)))
    
    (map-set cipher-puzzles
      { cipher-id: cipher-id }
      {
        encrypted-puzzle: encrypted-puzzle,
        master-passphrase: master-passphrase,
        puzzle-creator: tx-sender,
        activation-block: block-height,
        expiration-block: (+ block-height timelock-blocks),
        bounty-reserve: (var-get vault-stake),
        codebreakers-active: u0,
        successful-decrypts: u0,
        is-locked: false,
        is-archived: false
      }
    )
    
    (var-set next-cipher-id (+ cipher-id u1))
    
    (ok cipher-id)
  )
)

(define-public (attempt-decryption (cipher-id uint) (decryption-attempt (string-ascii 100)))
  (let ((cipher-data (unwrap! (get-cipher-puzzle cipher-id) err-cipher-not-found)))
    (asserts! (is-cipher-unlocked cipher-id) err-cipher-locked)
    (asserts! (is-none (get-codebreaker-solution cipher-id tx-sender)) err-already-decrypted)
    (asserts! (> (len decryption-attempt) u0) err-empty-passphrase)
    
    (try! (stx-transfer? (var-get vault-stake) tx-sender (as-contract tx-sender)))
    
    (map-set cipher-puzzles
      { cipher-id: cipher-id }
      (merge cipher-data { 
        bounty-reserve: (+ (get bounty-reserve cipher-data) (var-get vault-stake)),
        codebreakers-active: (+ (get codebreakers-active cipher-data) u1)
      })
    )
    
    (map-set codebreaker-solutions
      { cipher-id: cipher-id, codebreaker: tx-sender }
      { 
        decryption-attempt: decryption-attempt, 
        submitted-at: block-height,
        is-correct: none,
        bounty-claimed: false
      }
    )
    
    (ok true)
  )
)

(define-public (lock-cipher (cipher-id uint))
  (let ((cipher-data (unwrap! (get-cipher-puzzle cipher-id) err-cipher-not-found)))
    (asserts! (>= block-height (get expiration-block cipher-data)) err-cipher-not-locked)
    (asserts! (not (get is-locked cipher-data)) err-cipher-locked)
    
    (map-set cipher-puzzles
      { cipher-id: cipher-id }
      (merge cipher-data { is-locked: true })
    )
    
    (archive-winners cipher-id)
    
    (ok true)
  )
)

(define-public (archive-cipher (cipher-id uint))
  (let ((cipher-data (unwrap! (get-cipher-puzzle cipher-id) err-cipher-not-found)))
    (asserts! (get is-locked cipher-data) err-cipher-not-locked)
    (asserts! (not (get is-archived cipher-data)) err-already-archived)
    
    (map-set cipher-puzzles
      { cipher-id: cipher-id }
      (merge cipher-data { is-archived: true })
    )
    
    (ok true)
  )
)

(define-public (verify-solution (cipher-id uint) (codebreaker principal))
  (let (
    (cipher-data (unwrap! (get-cipher-puzzle cipher-id) err-cipher-not-found))
    (solution-data (unwrap! (get-codebreaker-solution cipher-id codebreaker) err-cipher-not-found))
  )
    (asserts! (get is-locked cipher-data) err-cipher-not-locked)
    (asserts! (is-none (get is-correct solution-data)) err-solution-already-verified)
    
    (let ((is-correct (passphrase-matches (get decryption-attempt solution-data) (get master-passphrase cipher-data))))
      (map-set codebreaker-solutions
        { cipher-id: cipher-id, codebreaker: codebreaker }
        (merge solution-data { is-correct: (some is-correct) })
      )
      
      (update-codebreaker-profile codebreaker is-correct u0)
      
      (ok is-correct)
    )
  )
)

(define-public (claim-bounty (cipher-id uint))
  (let (
    (cipher-data (unwrap! (get-cipher-puzzle cipher-id) err-cipher-not-found))
    (solution-data (unwrap! (get-codebreaker-solution cipher-id tx-sender) err-cipher-not-found))
  )
    (asserts! (get is-archived cipher-data) err-cipher-not-locked)
    (asserts! (can-claim-bounty cipher-id tx-sender) err-no-bounty-available)
    
    (let (
      (total-reserve (get bounty-reserve cipher-data))
      (breakers (get codebreakers-active cipher-data))
      (bounty-amount (if (> breakers u0) (/ total-reserve u2) u0))
    )
      
      (try! (as-contract (stx-transfer? bounty-amount tx-sender tx-sender)))
      
      (map-set codebreaker-solutions
        { cipher-id: cipher-id, codebreaker: tx-sender }
        (merge solution-data { bounty-claimed: true })
      )
      
      (let ((current-profile (get-codebreaker-profile tx-sender)))
        (map-set codebreaker-profiles
          { codebreaker: tx-sender }
          (merge current-profile { 
            total-bounties: (+ (get total-bounties current-profile) bounty-amount) 
          })
        )
      )
      
      (ok bounty-amount)
    )
  )
)

;; ===========================================
;; CRYPTARCH FUNCTIONS
;; ===========================================

(define-public (set-vault-stake (new-stake uint))
  (begin
    (asserts! (is-eq tx-sender cryptarch) err-cryptarch-only)
    (asserts! (> new-stake u0) err-invalid-stake)
    (var-set vault-stake new-stake)
    (ok true)
  )
)

(define-public (emergency-lock-cipher (cipher-id uint))
  (begin
    (asserts! (is-eq tx-sender cryptarch) err-cryptarch-only)
    (let ((cipher-data (unwrap! (get-cipher-puzzle cipher-id) err-cipher-not-found)))
      (map-set cipher-puzzles
        { cipher-id: cipher-id }
        (merge cipher-data { is-locked: true, is-archived: true })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-vault-balance (amount uint))
  (begin
    (asserts! (is-eq tx-sender cryptarch) err-cryptarch-only)
    (let ((current-balance (stx-get-balance (as-contract tx-sender))))
      (asserts! (<= amount current-balance) err-insufficient-vault-balance)
      (try! (as-contract (stx-transfer? amount tx-sender cryptarch)))
      (ok amount)
    )
  )
)