;; Hot Potato Token Contract
;; A token that penalizes whoever holds it longest, rewarding fast transfers

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-holder (err u101))
(define-constant err-cannot-transfer-to-self (err u102))
(define-constant err-game-not-started (err u103))
(define-constant err-game-already-started (err u104))

;; Penalty increases by 1 STX per block held
(define-constant penalty-per-block u1000000) ;; 1 STX in micro-STX

;; data vars
(define-data-var current-holder (optional principal) none)
(define-data-var hold-start-block uint u0)
(define-data-var game-active bool false)

;; data maps
(define-map total-penalties principal uint)
(define-map total-rewards principal uint)
(define-map transfer-count principal uint)

;; private functions

(define-private (calculate-penalty (blocks-held uint))
    (* blocks-held penalty-per-block)
)

(define-private (get-blocks-held)
    (if (> (var-get hold-start-block) u0)
        (- block-height (var-get hold-start-block))
        u0
    )
)

;; read only functions

(define-read-only (get-current-holder)
    (var-get current-holder)
)

(define-read-only (get-current-penalty)
    (let (
        (blocks-held (get-blocks-held))
    )
        (calculate-penalty blocks-held)
    )
)

(define-read-only (get-player-stats (player principal))
    {
        penalties: (default-to u0 (map-get? total-penalties player)),
        rewards: (default-to u0 (map-get? total-rewards player)),
        transfers: (default-to u0 (map-get? transfer-count player))
    }
)

(define-read-only (is-game-active)
    (var-get game-active)
)

(define-read-only (get-blocks-held-by-current-holder)
    (get-blocks-held)
)

;; public functions

(define-public (start-game)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (not (var-get game-active)) err-game-already-started)
        (var-set game-active true)
        (var-set current-holder (some contract-owner))
        (var-set hold-start-block block-height)
        (ok true)
    )
)

(define-public (transfer-potato (recipient principal))
    (let (
        (holder (var-get current-holder))
        (blocks-held (get-blocks-held))
        (penalty (calculate-penalty blocks-held))
        (reward (if (< blocks-held u10) u5000000 u0)) ;; 5 STX reward if transferred within 10 blocks
    )
        ;; validations
        (asserts! (var-get game-active) err-game-not-started)
        (asserts! (is-some holder) err-game-not-started)
        (asserts! (is-eq (some tx-sender) holder) err-not-holder)
        (asserts! (not (is-eq tx-sender recipient)) err-cannot-transfer-to-self)

        ;; update penalty for current holder
        (map-set total-penalties
            tx-sender
            (+ (default-to u0 (map-get? total-penalties tx-sender)) penalty)
        )

        ;; update reward for fast transfer (if applicable)
        (if (> reward u0)
            (map-set total-rewards
                tx-sender
                (+ (default-to u0 (map-get? total-rewards tx-sender)) reward)
            )
            true
        )

        ;; update transfer count
        (map-set transfer-count
            tx-sender
            (+ (default-to u0 (map-get? transfer-count tx-sender)) u1)
        )

        ;; transfer the potato
        (var-set current-holder (some recipient))
        (var-set hold-start-block block-height)

        (ok {
            penalty: penalty,
            reward: reward,
            blocks-held: blocks-held,
            new-holder: recipient
        })
    )
)

(define-public (end-game)
    (let (
        (holder (var-get current-holder))
        (final-penalty (get-current-penalty))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (var-get game-active) err-game-not-started)

        ;; apply final penalty to last holder
        (match holder
            final-holder
                (map-set total-penalties
                    final-holder
                    (+ (default-to u0 (map-get? total-penalties final-holder)) final-penalty)
                )
            true
        )

        (var-set game-active false)
        (var-set current-holder none)
        (ok final-penalty)
    )
)
