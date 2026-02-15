;; title: NatureGrants
;; version: 1.0.0
;; summary: Ecological subsidy allocation protocol for nature-focused initiatives
;; description: A decentralized platform for managing nature conservation grants with
;;              multi-stage proposal review, impact measurement oracles, and transparent
;;              fund disbursement mechanics.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STAGE (err u102))
(define-constant ERR-INSUFFICIENT-FUNDS (err u103))
(define-constant ERR-ALREADY-VOTED (err u104))
(define-constant ERR-VOTING-CLOSED (err u105))
(define-constant ERR-INVALID-AMOUNT (err u106))
(define-constant ERR-NOT-ORACLE (err u107))
(define-constant ERR-DISBURSEMENT-FAILED (err u108))
(define-constant ERR-MILESTONE-NOT-FOUND (err u109))
(define-constant ERR-INVALID-IMPACT-SCORE (err u110))

;; Proposal stages
(define-constant STAGE-SUBMITTED u1)
(define-constant STAGE-UNDER-REVIEW u2)
(define-constant STAGE-APPROVED u3)
(define-constant STAGE-REJECTED u4)
(define-constant STAGE-ACTIVE u5)
(define-constant STAGE-COMPLETED u6)

;; Voting thresholds
(define-constant APPROVAL-THRESHOLD u60) ;; 60% approval needed
(define-constant MIN-REVIEWERS u3)

;; data vars
;;
(define-data-var proposal-counter uint u0)
(define-data-var milestone-counter uint u0)
(define-data-var total-funds uint u0)
(define-data-var total-disbursed uint u0)

;; data maps
;;

;; Proposal data structure
(define-map proposals
  { proposal-id: uint }
  {
    proposer: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    requested-amount: uint,
    disbursed-amount: uint,
    stage: uint,
    votes-for: uint,
    votes-against: uint,
    created-at: uint,
    review-deadline: uint,
    category: (string-ascii 50),
    impact-score: uint
  }
)

;; Reviewer registry
(define-map reviewers
  { reviewer: principal }
  {
    is-active: bool,
    reviews-completed: uint,
    reputation-score: uint
  }
)

;; Voting records
(define-map votes
  { proposal-id: uint, voter: principal }
  {
    vote: bool, ;; true = for, false = against
    voted-at: uint
  }
)

;; Oracle registry for impact measurement
(define-map oracles
  { oracle: principal }
  {
    is-active: bool,
    measurements-submitted: uint,
    accuracy-score: uint
  }
)

;; Milestones for phased disbursement
(define-map milestones
  { milestone-id: uint }
  {
    proposal-id: uint,
    description: (string-utf8 300),
    amount: uint,
    is-completed: bool,
    completed-at: uint,
    verified-by: (optional principal)
  }
)

;; Impact measurements from oracles
(define-map impact-measurements
  { proposal-id: uint, oracle: principal }
  {
    measurement-score: uint, ;; 0-100 scale
    measurement-data: (string-utf8 500),
    submitted-at: uint
  }
)

;; Fund contributions tracking
(define-map fund-contributions
  { contributor: principal }
  { total-contributed: uint }
)

;; public functions
;;

;; Contribute funds to the grant pool
(define-public (contribute-funds (amount uint))
  (begin
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set total-funds (+ (var-get total-funds) amount))
    (map-set fund-contributions
      { contributor: tx-sender }
      { total-contributed: (+ (default-to u0 (get total-contributed (map-get? fund-contributions { contributor: tx-sender }))) amount) }
    )
    (ok amount)
  )
)

;; Submit a new grant proposal
(define-public (submit-proposal
  (title (string-ascii 100))
  (description (string-utf8 500))
  (requested-amount uint)
  (category (string-ascii 50))
  (review-period uint))
  (let
    (
      (proposal-id (+ (var-get proposal-counter) u1))
    )
    (asserts! (> requested-amount u0) ERR-INVALID-AMOUNT)
    (asserts! (<= requested-amount (var-get total-funds)) ERR-INSUFFICIENT-FUNDS)

    (map-set proposals
      { proposal-id: proposal-id }
      {
        proposer: tx-sender,
        title: title,
        description: description,
        requested-amount: requested-amount,
        disbursed-amount: u0,
        stage: STAGE-SUBMITTED,
        votes-for: u0,
        votes-against: u0,
        created-at: stacks-block-height,
        review-deadline: (+ stacks-block-height review-period),
        category: category,
        impact-score: u0
      }
    )
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

;; Register as a reviewer
(define-public (register-reviewer)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set reviewers
      { reviewer: tx-sender }
      {
        is-active: true,
        reviews-completed: u0,
        reputation-score: u100
      }
    )
    (ok true)
  )
)

;; Add a reviewer (only contract owner)
(define-public (add-reviewer (reviewer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set reviewers
      { reviewer: reviewer }
      {
        is-active: true,
        reviews-completed: u0,
        reputation-score: u100
      }
    )
    (ok true)
  )
)

;; Vote on a proposal (reviewers only)
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (reviewer-info (unwrap! (map-get? reviewers { reviewer: tx-sender }) ERR-NOT-AUTHORIZED))
      (existing-vote (map-get? votes { proposal-id: proposal-id, voter: tx-sender }))
    )
    (asserts! (get is-active reviewer-info) ERR-NOT-AUTHORIZED)
    (asserts! (is-none existing-vote) ERR-ALREADY-VOTED)
    (asserts! (< stacks-block-height (get review-deadline proposal)) ERR-VOTING-CLOSED)
    (asserts! (is-eq (get stage proposal) STAGE-SUBMITTED) ERR-INVALID-STAGE)

    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      {
        vote: vote-for,
        voted-at: stacks-block-height
      }
    )

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal {
        votes-for: (if vote-for (+ (get votes-for proposal) u1) (get votes-for proposal)),
        votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) u1)),
        stage: STAGE-UNDER-REVIEW
      })
    )

    (map-set reviewers
      { reviewer: tx-sender }
      (merge reviewer-info {
        reviews-completed: (+ (get reviews-completed reviewer-info) u1)
      })
    )
    (ok true)
  )
)

;; Finalize proposal review
(define-public (finalize-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
      (approval-rate (if (> total-votes u0)
                        (/ (* (get votes-for proposal) u100) total-votes)
                        u0))
    )
    (asserts! (>= stacks-block-height (get review-deadline proposal)) ERR-VOTING-CLOSED)
    (asserts! (is-eq (get stage proposal) STAGE-UNDER-REVIEW) ERR-INVALID-STAGE)
    (asserts! (>= total-votes MIN-REVIEWERS) ERR-NOT-AUTHORIZED)

    (if (>= approval-rate APPROVAL-THRESHOLD)
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { stage: STAGE-APPROVED })
        )
        (ok true)
      )
      (begin
        (map-set proposals
          { proposal-id: proposal-id }
          (merge proposal { stage: STAGE-REJECTED })
        )
        (ok false)
      )
    )
  )
)

;; Create milestones for approved proposal
(define-public (create-milestone
  (proposal-id uint)
  (description (string-utf8 300))
  (amount uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (milestone-id (+ (var-get milestone-counter) u1))
    )
    (asserts! (is-eq tx-sender (get proposer proposal)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get stage proposal) STAGE-APPROVED) ERR-INVALID-STAGE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)

    (map-set milestones
      { milestone-id: milestone-id }
      {
        proposal-id: proposal-id,
        description: description,
        amount: amount,
        is-completed: false,
        completed-at: u0,
        verified-by: none
      }
    )
    (var-set milestone-counter milestone-id)
    (ok milestone-id)
  )
)

;; Register oracle
(define-public (register-oracle (oracle principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set oracles
      { oracle: oracle }
      {
        is-active: true,
        measurements-submitted: u0,
        accuracy-score: u100
      }
    )
    (ok true)
  )
)

;; Submit impact measurement (oracles only)
(define-public (submit-impact-measurement
  (proposal-id uint)
  (measurement-score uint)
  (measurement-data (string-utf8 500)))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (oracle-info (unwrap! (map-get? oracles { oracle: tx-sender }) ERR-NOT-ORACLE))
    )
    (asserts! (get is-active oracle-info) ERR-NOT-ORACLE)
    (asserts! (<= measurement-score u100) ERR-INVALID-IMPACT-SCORE)
    (asserts! (or (is-eq (get stage proposal) STAGE-ACTIVE)
                  (is-eq (get stage proposal) STAGE-COMPLETED)) ERR-INVALID-STAGE)

    (map-set impact-measurements
      { proposal-id: proposal-id, oracle: tx-sender }
      {
        measurement-score: measurement-score,
        measurement-data: measurement-data,
        submitted-at: stacks-block-height
      }
    )

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { impact-score: measurement-score })
    )

    (map-set oracles
      { oracle: tx-sender }
      (merge oracle-info {
        measurements-submitted: (+ (get measurements-submitted oracle-info) u1)
      })
    )
    (ok true)
  )
)

;; Verify milestone completion (oracle verification)
(define-public (verify-milestone (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
      (oracle-info (unwrap! (map-get? oracles { oracle: tx-sender }) ERR-NOT-ORACLE))
    )
    (asserts! (get is-active oracle-info) ERR-NOT-ORACLE)
    (asserts! (not (get is-completed milestone)) ERR-INVALID-STAGE)

    (map-set milestones
      { milestone-id: milestone-id }
      (merge milestone {
        is-completed: true,
        completed-at: stacks-block-height,
        verified-by: (some tx-sender)
      })
    )
    (ok true)
  )
)

;; Disburse funds for completed milestone
(define-public (disburse-milestone-funds (milestone-id uint))
  (let
    (
      (milestone (unwrap! (map-get? milestones { milestone-id: milestone-id }) ERR-MILESTONE-NOT-FOUND))
      (proposal (unwrap! (map-get? proposals { proposal-id: (get proposal-id milestone) }) ERR-PROPOSAL-NOT-FOUND))
      (amount (get amount milestone))
    )
    (asserts! (get is-completed milestone) ERR-INVALID-STAGE)
    (asserts! (<= amount (- (var-get total-funds) (var-get total-disbursed))) ERR-INSUFFICIENT-FUNDS)

    (try! (as-contract (stx-transfer? amount tx-sender (get proposer proposal))))

    (var-set total-disbursed (+ (var-get total-disbursed) amount))

    (map-set proposals
      { proposal-id: (get proposal-id milestone) }
      (merge proposal {
        disbursed-amount: (+ (get disbursed-amount proposal) amount),
        stage: STAGE-ACTIVE
      })
    )
    (ok amount)
  )
)

;; Mark proposal as completed
(define-public (complete-proposal (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get proposer proposal)) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get stage proposal) STAGE-ACTIVE) ERR-INVALID-STAGE)

    (map-set proposals
      { proposal-id: proposal-id }
      (merge proposal { stage: STAGE-COMPLETED })
    )
    (ok true)
  )
)

;; read only functions
;;

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

;; Get reviewer info
(define-read-only (get-reviewer (reviewer principal))
  (map-get? reviewers { reviewer: reviewer })
)

;; Get vote record
(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get oracle info
(define-read-only (get-oracle (oracle principal))
  (map-get? oracles { oracle: oracle })
)

;; Get milestone
(define-read-only (get-milestone (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

;; Get impact measurement
(define-read-only (get-impact-measurement (proposal-id uint) (oracle principal))
  (map-get? impact-measurements { proposal-id: proposal-id, oracle: oracle })
)

;; Get fund contribution
(define-read-only (get-contribution (contributor principal))
  (map-get? fund-contributions { contributor: contributor })
)

;; Get total funds available
(define-read-only (get-total-funds)
  (ok (var-get total-funds))
)

;; Get total disbursed
(define-read-only (get-total-disbursed)
  (ok (var-get total-disbursed))
)

;; Get available funds
(define-read-only (get-available-funds)
  (ok (- (var-get total-funds) (var-get total-disbursed)))
)

;; Get proposal counter
(define-read-only (get-proposal-count)
  (ok (var-get proposal-counter))
)

;; Get milestone counter
(define-read-only (get-milestone-count)
  (ok (var-get milestone-counter))
)

;; Calculate proposal approval rate
(define-read-only (get-approval-rate (proposal-id uint))
  (let
    (
      (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
      (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
    )
    (if (> total-votes u0)
      (ok (/ (* (get votes-for proposal) u100) total-votes))
      (ok u0)
    )
  )
)

;; Check if user is authorized reviewer
(define-read-only (is-authorized-reviewer (reviewer principal))
  (match (map-get? reviewers { reviewer: reviewer })
    reviewer-data (ok (get is-active reviewer-data))
    (ok false)
  )
)

;; Check if user is authorized oracle
(define-read-only (is-authorized-oracle (oracle principal))
  (match (map-get? oracles { oracle: oracle })
    oracle-data (ok (get is-active oracle-data))
    (ok false)
  )
)

;; private functions
;;
