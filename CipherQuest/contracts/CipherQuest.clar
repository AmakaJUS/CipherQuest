;; CipherQuest - A Bitcoin-native gaming platform on Stacks
;; This contract manages player progression, rewards, and in-game assets

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INSUFFICIENT-BALANCE (err u402))
(define-constant ERR-INVALID-QUEST (err u403))
(define-constant ERR-ALREADY-COMPLETED (err u404))
(define-constant ERR-QUEST-NOT-ACTIVE (err u405))

;; Data structures
(define-map players
  { player: principal }
  {
    level: uint,
    experience: uint,
    balance: uint,
    quests-completed: uint,
    last-claimed: uint
  }
)

(define-map quests
  { quest-id: uint }
  {
    name: (string-ascii 50),
    reward: uint,
    difficulty: uint,
    active: bool
  }
)

(define-map player-quest-progress
  { player: principal, quest-id: uint }
  {
    progress: uint,
    completed: bool,
    completion-time: uint
  }
)

(define-data-var quest-counter uint u0)
(define-data-var total-stx-distributed uint u0)

;; Initialize a new player
(define-public (initialize-player)
  (let ((player-exists (map-get? players { player: tx-sender })))
    (if (is-some player-exists)
      (err u406) ;; Player already initialized
      (ok (map-set players
        { player: tx-sender }
        {
          level: u1,
          experience: u0,
          balance: u0,
          quests-completed: u0,
          last-claimed: u0
        }
      ))
    )
  )
)

;; Create a new quest (admin only)
(define-public (create-quest (name (string-ascii 50)) (reward uint) (difficulty uint))
  (if (is-eq tx-sender CONTRACT-OWNER)
    (let ((new-quest-id (var-get quest-counter)))
      (map-set quests
        { quest-id: new-quest-id }
        {
          name: name,
          reward: reward,
          difficulty: difficulty,
          active: true
        }
      )
      (var-set quest-counter (+ new-quest-id u1))
      (ok new-quest-id)
    )
    ERR-UNAUTHORIZED
  )
)

;; Start a quest
(define-public (start-quest (quest-id uint))
  (let ((quest (map-get? quests { quest-id: quest-id })))
    (if (is-none quest)
      ERR-INVALID-QUEST
      (if (not (get active (unwrap! quest ERR-INVALID-QUEST)))
        ERR-QUEST-NOT-ACTIVE
        (ok (map-set player-quest-progress
          { player: tx-sender, quest-id: quest-id }
          {
            progress: u0,
            completed: false,
            completion-time: u0
          }
        ))
      )
    )
  )
)

;; Complete a quest
(define-public (complete-quest (quest-id uint) (proof uint))
  (let (
    (quest (map-get? quests { quest-id: quest-id }))
    (player (map-get? players { player: tx-sender }))
    (progress (map-get? player-quest-progress { player: tx-sender, quest-id: quest-id }))
  )
    (if (is-none quest)
      ERR-INVALID-QUEST
      (if (is-none player)
        (err u407) ;; Player not initialized
        (if (is-none progress)
          (err u408) ;; Quest not started
          (if (get completed (unwrap! progress ERR-QUEST-NOT-ACTIVE))
            ERR-ALREADY-COMPLETED
            (let (
              (reward (get reward (unwrap! quest ERR-INVALID-QUEST)))
              (current-player (unwrap! player (err u407)))
              (new-experience (+ (get experience current-player) u10))
              (new-balance (+ (get balance current-player) reward))
              (new-level (/ new-experience u100))
            )
              (map-set player-quest-progress
                { player: tx-sender, quest-id: quest-id }
                {
                  progress: u100,
                  completed: true,
                  completion-time: u1
                }
              )
              (map-set players
                { player: tx-sender }
                {
                  level: (if (> new-level (get level current-player)) new-level (get level current-player)),
                  experience: new-experience,
                  balance: new-balance,
                  quests-completed: (+ (get quests-completed current-player) u1),
                  last-claimed: u0
                }
              )
              (var-set total-stx-distributed (+ (var-get total-stx-distributed) reward))
              (ok { reward: reward, new-level: new-level })
            )
          )
        )
      )
    )
  )
)

;; Claim rewards in STX (to be implemented with proper token transfer)
(define-public (claim-rewards)
  (let ((player (map-get? players { player: tx-sender })))
    (if (is-none player)
      (err u407)
      (let ((claimable-balance (get balance (unwrap! player (err u407)))))
        (if (> claimable-balance u0)
          (ok {
            claimed: claimable-balance,
            new-balance: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-player-stats (player principal))
  (map-get? players { player: player })
)

(define-read-only (get-quest-details (quest-id uint))
  (map-get? quests { quest-id: quest-id })
)

(define-read-only (get-player-quest-progress (player principal) (quest-id uint))
  (map-get? player-quest-progress { player: player, quest-id: quest-id })
)

(define-read-only (get-total-rewards-distributed)
  (var-get total-stx-distributed)
)