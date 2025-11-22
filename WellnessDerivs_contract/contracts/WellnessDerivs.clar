;; title: WellnessDerivs
;; version: 1.0.0
;; summary: Derivatives contract for wellness tokens tracking screen time reduction and digital detox adoption
;; description: Mints wellness derivative tokens based on verified on-chain behavior oracles tracking
;;              digital wellness metrics including screen time reduction and detox adoption

;; traits
;;

;; token definitions
(define-fungible-token wellness-token)
(define-non-fungible-token wellness-derivative uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-invalid-oracle (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-derivative-exists (err u104))
(define-constant err-derivative-not-found (err u105))
(define-constant err-insufficient-balance (err u106))
(define-constant err-oracle-not-registered (err u107))
(define-constant err-invalid-metrics (err u108))
(define-constant err-threshold-not-met (err u109))

;; Minimum screen time reduction percentage to mint derivatives (e.g., 20%)
(define-constant min-screen-time-reduction u20)
;; Minimum detox days to qualify
(define-constant min-detox-days u7)
;; Base token amount per derivative
(define-constant base-token-amount u1000000) ;; 1 token with 6 decimals

;; data vars
(define-data-var derivative-nonce uint u0)
(define-data-var total-wellness-tokens-minted uint u0)
(define-data-var oracle-registration-enabled bool true)

;; data maps

;; Authorized oracles that can submit behavior data
(define-map authorized-oracles principal bool)

;; User wellness metrics tracked by oracles
(define-map user-wellness-metrics
  principal
  {
    screen-time-reduction: uint,  ;; Percentage reduction (0-100)
    detox-days: uint,              ;; Number of consecutive detox days
    last-updated: uint,            ;; Block height of last update
    oracle: principal              ;; Oracle that submitted the data
  }
)

;; Derivative token metadata
(define-map derivative-data
  uint
  {
    owner: principal,
    wellness-tokens: uint,         ;; Amount of wellness tokens this derivative represents
    screen-time-reduction: uint,   ;; Reduction percentage at minting
    detox-days: uint,              ;; Detox days at minting
    minted-at: uint,               ;; Block height when minted
    active: bool                   ;; Whether derivative is still active
  }
)

;; Track user's derivative NFT IDs
(define-map user-derivatives principal (list 100 uint))

;; Oracle reputation and stats
(define-map oracle-stats
  principal
  {
    submissions: uint,
    active: bool
  }
)

;; public functions

;; Register a new oracle (owner only)
(define-public (register-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (var-get oracle-registration-enabled) err-not-authorized)
    (ok (map-set authorized-oracles oracle true))
  )
)

;; Deactivate an oracle (owner only)
(define-public (deactivate-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-oracles oracle false))
  )
)

;; Submit wellness metrics (oracle only)
(define-public (submit-wellness-metrics
  (user principal)
  (screen-time-reduction uint)
  (detox-days uint))
  (let
    (
      (caller tx-sender)
    )
    ;; Verify caller is authorized oracle
    (asserts! (default-to false (map-get? authorized-oracles caller)) err-not-authorized)
    ;; Validate metrics
    (asserts! (<= screen-time-reduction u100) err-invalid-metrics)

    ;; Update user metrics
    (map-set user-wellness-metrics user {
      screen-time-reduction: screen-time-reduction,
      detox-days: detox-days,
      last-updated: stacks-block-height,
      oracle: caller
    })

    ;; Update oracle stats
    (map-set oracle-stats caller {
      submissions: (+ (get submissions (default-to {submissions: u0, active: true}
                                       (map-get? oracle-stats caller))) u1),
      active: true
    })

    (ok true)
  )
)

;; Mint derivative token based on wellness metrics
(define-public (mint-derivative)
  (let
    (
      (user tx-sender)
      (metrics (unwrap! (map-get? user-wellness-metrics user) err-oracle-not-registered))
      (screen-reduction (get screen-time-reduction metrics))
      (detox-days (get detox-days metrics))
      (new-derivative-id (+ (var-get derivative-nonce) u1))
      (wellness-token-amount (calculate-wellness-tokens screen-reduction detox-days))
    )
    ;; Check if metrics meet minimum thresholds
    (asserts! (>= screen-reduction min-screen-time-reduction) err-threshold-not-met)
    (asserts! (>= detox-days min-detox-days) err-threshold-not-met)

    ;; Mint NFT derivative
    (try! (nft-mint? wellness-derivative new-derivative-id user))

    ;; Mint wellness tokens
    (try! (ft-mint? wellness-token wellness-token-amount user))

    ;; Store derivative data
    (map-set derivative-data new-derivative-id {
      owner: user,
      wellness-tokens: wellness-token-amount,
      screen-time-reduction: screen-reduction,
      detox-days: detox-days,
      minted-at: stacks-block-height,
      active: true
    })

    ;; Update user's derivative list
    (map-set user-derivatives user
      (unwrap! (as-max-len?
        (append (default-to (list) (map-get? user-derivatives user)) new-derivative-id)
        u100)
        err-derivative-exists))

    ;; Update counters
    (var-set derivative-nonce new-derivative-id)
    (var-set total-wellness-tokens-minted (+ (var-get total-wellness-tokens-minted) wellness-token-amount))

    (ok new-derivative-id)
  )
)

;; Transfer wellness tokens
(define-public (transfer-wellness-tokens (amount uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-authorized)
    (asserts! (> amount u0) err-invalid-amount)
    (try! (ft-transfer? wellness-token amount sender recipient))
    (ok true)
  )
)

;; Burn derivative and associated wellness tokens
(define-public (burn-derivative (derivative-id uint))
  (let
    (
      (derivative (unwrap! (map-get? derivative-data derivative-id) err-derivative-not-found))
      (owner (get owner derivative))
      (wellness-amount (get wellness-tokens derivative))
    )
    (asserts! (is-eq tx-sender owner) err-not-authorized)
    (asserts! (get active derivative) err-derivative-not-found)

    ;; Burn the NFT
    (try! (nft-burn? wellness-derivative derivative-id owner))

    ;; Burn the wellness tokens
    (try! (ft-burn? wellness-token wellness-amount owner))

    ;; Mark derivative as inactive
    (map-set derivative-data derivative-id (merge derivative {active: false}))

    (ok true)
  )
)

;; Toggle oracle registration (owner only)
(define-public (toggle-oracle-registration)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set oracle-registration-enabled (not (var-get oracle-registration-enabled))))
  )
)

;; read only functions

;; Get wellness metrics for a user
(define-read-only (get-user-metrics (user principal))
  (map-get? user-wellness-metrics user)
)

;; Get derivative data
(define-read-only (get-derivative-data (derivative-id uint))
  (map-get? derivative-data derivative-id)
)

;; Get user's derivative list
(define-read-only (get-user-derivatives (user principal))
  (default-to (list) (map-get? user-derivatives user))
)

;; Check if oracle is authorized
(define-read-only (is-authorized-oracle (oracle principal))
  (default-to false (map-get? authorized-oracles oracle))
)

;; Get oracle stats
(define-read-only (get-oracle-stats (oracle principal))
  (map-get? oracle-stats oracle)
)

;; Get wellness token balance
(define-read-only (get-wellness-balance (account principal))
  (ok (ft-get-balance wellness-token account))
)

;; Get total wellness tokens minted
(define-read-only (get-total-wellness-minted)
  (ok (var-get total-wellness-tokens-minted))
)

;; Get derivative owner
(define-read-only (get-derivative-owner (derivative-id uint))
  (ok (nft-get-owner? wellness-derivative derivative-id))
)

;; Check if user qualifies for derivative minting
(define-read-only (qualifies-for-derivative (user principal))
  (match (map-get? user-wellness-metrics user)
    metrics (ok (and
      (>= (get screen-time-reduction metrics) min-screen-time-reduction)
      (>= (get detox-days metrics) min-detox-days)))
    (ok false)
  )
)

;; private functions

;; Calculate wellness tokens based on metrics
;; Formula: base-amount * (1 + screen-reduction/100) * (1 + detox-days/30)
(define-private (calculate-wellness-tokens (screen-reduction uint) (detox-days uint))
  (let
    (
      (screen-multiplier (+ u100 screen-reduction))  ;; 120 for 20% reduction
      (detox-multiplier (+ u100 (* detox-days u3)))  ;; Roughly 3% per day
      (tokens (* base-token-amount screen-multiplier))
      (final-tokens (/ (* tokens detox-multiplier) u10000))
    )
    final-tokens
  )
)
