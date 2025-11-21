;; NexusCore - A Bitcoin-native engagement and loyalty platform on Stacks
;; This contract manages member profiles, activity tracking, and reward point distribution

(define-constant NETWORK-COORDINATOR tx-sender)
(define-constant ERR-PERMISSION-DENIED (err u401))
(define-constant ERR-INSUFFICIENT-ENGAGEMENT (err u402))
(define-constant ERR-INVALID-ACTIVITY (err u403))
(define-constant ERR-REWARD-CLAIMED (err u404))
(define-constant ERR-ACTIVITY-INACTIVE (err u405))

;; Data structures
(define-map members
  { member: principal }
  {
    influence-score: uint,
    engagement-points: uint,
    rewards-accumulated: uint,
    activities-completed: uint,
    last-participation: uint
  }
)

(define-map activities
  { activity-id: uint }
  {
    name: (string-ascii 50),
    reward-points: uint,
    engagement-level: uint,
    is-enabled: bool
  }
)

(define-map member-activity-history
  { member: principal, activity-id: uint }
  {
    participation-rate: uint,
    reward-distributed: bool,
    block-verified: uint
  }
)

(define-data-var activity-registry uint u0)
(define-data-var total-rewards-distributed uint u0)

;; Initialize a new member
(define-public (register-member)
  (let ((member-exists (map-get? members { member: tx-sender })))
    (if (is-some member-exists)
      (err u406) ;; Member already registered
      (ok (map-set members
        { member: tx-sender }
        {
          influence-score: u1,
          engagement-points: u0,
          rewards-accumulated: u0,
          activities-completed: u0,
          last-participation: u0
        }
      ))
    )
  )
)

;; Create a new activity (coordinator only)
(define-public (launch-activity (name (string-ascii 50)) (reward-points uint) (engagement-level uint))
  (if (is-eq tx-sender NETWORK-COORDINATOR)
    (let ((new-activity-id (var-get activity-registry)))
      (map-set activities
        { activity-id: new-activity-id }
        {
          name: name,
          reward-points: reward-points,
          engagement-level: engagement-level,
          is-enabled: true
        }
      )
      (var-set activity-registry (+ new-activity-id u1))
      (ok new-activity-id)
    )
    ERR-PERMISSION-DENIED
  )
)

;; Start working toward activity
(define-public (join-activity (activity-id uint))
  (let ((activity-data (map-get? activities { activity-id: activity-id })))
    (if (is-none activity-data)
      ERR-INVALID-ACTIVITY
      (if (not (get is-enabled (unwrap! activity-data ERR-INVALID-ACTIVITY)))
        ERR-ACTIVITY-INACTIVE
        (ok (map-set member-activity-history
          { member: tx-sender, activity-id: activity-id }
          {
            participation-rate: u0,
            reward-distributed: false,
            block-verified: u0
          }
        ))
      )
    )
  )
)

;; Complete activity and earn rewards
(define-public (complete-activity (activity-id uint) (contribution-level uint))
  (let (
    (activity-data (map-get? activities { activity-id: activity-id }))
    (member-profile (map-get? members { member: tx-sender }))
    (activity-history (map-get? member-activity-history { member: tx-sender, activity-id: activity-id }))
  )
    (if (is-none activity-data)
      ERR-INVALID-ACTIVITY
      (if (is-none member-profile)
        (err u407) ;; Member not registered
        (if (is-none activity-history)
          (err u408) ;; Activity not joined
          (if (get reward-distributed (unwrap! activity-history ERR-ACTIVITY-INACTIVE))
            ERR-REWARD-CLAIMED
            (let (
              (points (get reward-points (unwrap! activity-data ERR-INVALID-ACTIVITY)))
              (current-member (unwrap! member-profile (err u407)))
              (new-engagement (+ (get engagement-points current-member) u35))
              (new-rewards (+ (get rewards-accumulated current-member) points))
              (new-influence (/ new-engagement u100))
            )
              (map-set member-activity-history
                { member: tx-sender, activity-id: activity-id }
                {
                  participation-rate: u100,
                  reward-distributed: true,
                  block-verified: u1
                }
              )
              (map-set members
                { member: tx-sender }
                {
                  influence-score: (if (> new-influence (get influence-score current-member)) new-influence (get influence-score current-member)),
                  engagement-points: new-engagement,
                  rewards-accumulated: new-rewards,
                  activities-completed: (+ (get activities-completed current-member) u1),
                  last-participation: u0
                }
              )
              (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) points))
              (ok { points: points, new-influence: new-influence })
            )
          )
        )
      )
    )
  )
)

;; Claim accumulated rewards
(define-public (redeem-rewards)
  (let ((member-profile (map-get? members { member: tx-sender })))
    (if (is-none member-profile)
      (err u407)
      (let ((redeemable-rewards (get rewards-accumulated (unwrap! member-profile (err u407)))))
        (if (> redeemable-rewards u0)
          (ok {
            redeemed-amount: redeemable-rewards,
            remaining-rewards: u0
          })
          (err u402)
        )
      )
    )
  )
)

;; Read-only functions
(define-read-only (get-member-profile (member principal))
  (map-get? members { member: member })
)

(define-read-only (get-activity-details (activity-id uint))
  (map-get? activities { activity-id: activity-id })
)

(define-read-only (get-member-activity-history (member principal) (activity-id uint))
  (map-get? member-activity-history { member: member, activity-id: activity-id })
)

(define-read-only (get-total-rewards-distributed)
  (var-get total-rewards-distributed)
)