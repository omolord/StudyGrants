;; title: StudyGrants
;; version: 1.0.0
;; summary: Ecological research funding platform for environmental study initiatives
;; description: Features proposal submission, community voting, and milestone-based fund release with impact tracking

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-voted (err u103))
(define-constant err-voting-ended (err u104))
(define-constant err-voting-active (err u105))
(define-constant err-insufficient-votes (err u106))
(define-constant err-already-funded (err u107))
(define-constant err-not-approved (err u108))
(define-constant err-invalid-milestone (err u109))
(define-constant err-milestone-not-completed (err u110))
(define-constant err-insufficient-funds (err u111))
(define-constant err-invalid-amount (err u112))
(define-constant err-proposal-not-active (err u113))

;; Voting and approval thresholds
(define-constant min-votes-required u10)
(define-constant approval-threshold u60) ;; 60% approval needed

;; data vars
(define-data-var proposal-nonce uint u0)
(define-data-var milestone-nonce uint u0)

;; data maps

;; Proposal tracking
(define-map proposals
    { proposal-id: uint }
    {
        researcher: principal,
        title: (string-ascii 100),
        description: (string-ascii 500),
        funding-amount: uint,
        voting-end-block: uint,
        votes-for: uint,
        votes-against: uint,
        status: (string-ascii 20), ;; "voting", "approved", "rejected", "funded", "completed"
        created-at: uint,
        total-milestones: uint,
        completed-milestones: uint,
        funds-released: uint
    }
)

;; Voting records
(define-map votes
    { proposal-id: uint, voter: principal }
    { vote: bool } ;; true = for, false = against
)

;; Milestones for each proposal
(define-map milestones
    { milestone-id: uint }
    {
        proposal-id: uint,
        description: (string-ascii 300),
        funding-percentage: uint, ;; percentage of total funding for this milestone
        completed: bool,
        completion-date: uint,
        impact-report: (string-ascii 500)
    }
)

;; Proposal milestone mapping
(define-map proposal-milestones
    { proposal-id: uint, milestone-index: uint }
    { milestone-id: uint }
)

;; Impact metrics
(define-map impact-metrics
    { proposal-id: uint }
    {
        total-impact-score: uint,
        data-collected: uint,
        publications: uint,
        community-benefit-score: uint
    }
)

;; read only functions

;; Get proposal details
(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals { proposal-id: proposal-id })
)

;; Get milestone details
(define-read-only (get-milestone (milestone-id uint))
    (map-get? milestones { milestone-id: milestone-id })
)

;; Get proposal milestone
(define-read-only (get-proposal-milestone (proposal-id uint) (milestone-index uint))
    (match (map-get? proposal-milestones { proposal-id: proposal-id, milestone-index: milestone-index })
        milestone-ref (map-get? milestones { milestone-id: (get milestone-id milestone-ref) })
        none
    )
)

;; Check if user has voted
(define-read-only (has-voted (proposal-id uint) (voter principal))
    (is-some (map-get? votes { proposal-id: proposal-id, voter: voter }))
)

;; Get vote details
(define-read-only (get-vote (proposal-id uint) (voter principal))
    (map-get? votes { proposal-id: proposal-id, voter: voter })
)

;; Get impact metrics
(define-read-only (get-impact-metrics (proposal-id uint))
    (map-get? impact-metrics { proposal-id: proposal-id })
)

;; Calculate approval percentage
(define-read-only (get-approval-percentage (proposal-id uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal
            (let
                (
                    (total-votes (+ (get votes-for proposal) (get votes-against proposal)))
                )
                (if (> total-votes u0)
                    (ok (/ (* (get votes-for proposal) u100) total-votes))
                    (ok u0)
                )
            )
        (err err-not-found)
    )
)

;; Check if proposal is approved
(define-read-only (is-proposal-approved (proposal-id uint))
    (match (get-approval-percentage proposal-id)
        ok-value (and (>= ok-value approval-threshold) (>= (get-total-votes proposal-id) min-votes-required))
        err-value false
    )
)

;; Get total votes for a proposal
(define-read-only (get-total-votes (proposal-id uint))
    (match (map-get? proposals { proposal-id: proposal-id })
        proposal (+ (get votes-for proposal) (get votes-against proposal))
        u0
    )
)

;; public functions

;; Submit a research proposal
(define-public (submit-proposal
    (title (string-ascii 100))
    (description (string-ascii 500))
    (funding-amount uint)
    (voting-duration uint)
    (total-milestones uint)
)
    (let
        (
            (proposal-id (+ (var-get proposal-nonce) u1))
        )
        (asserts! (> funding-amount u0) err-invalid-amount)
        (asserts! (> total-milestones u0) err-invalid-amount)

        (map-set proposals
            { proposal-id: proposal-id }
            {
                researcher: tx-sender,
                title: title,
                description: description,
                funding-amount: funding-amount,
                voting-end-block: (+ stacks-block-height voting-duration),
                votes-for: u0,
                votes-against: u0,
                status: "voting",
                created-at: stacks-block-height,
                total-milestones: total-milestones,
                completed-milestones: u0,
                funds-released: u0
            }
        )

        ;; Initialize impact metrics
        (map-set impact-metrics
            { proposal-id: proposal-id }
            {
                total-impact-score: u0,
                data-collected: u0,
                publications: u0,
                community-benefit-score: u0
            }
        )

        (var-set proposal-nonce proposal-id)
        (ok proposal-id)
    )
)

;; Add milestone to a proposal
(define-public (add-milestone
    (proposal-id uint)
    (milestone-index uint)
    (description (string-ascii 300))
    (funding-percentage uint)
)
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (milestone-id (+ (var-get milestone-nonce) u1))
        )
        ;; Only researcher can add milestones
        (asserts! (is-eq tx-sender (get researcher proposal)) err-unauthorized)

        ;; Ensure voting hasn't ended
        (asserts! (is-eq (get status proposal) "voting") err-voting-ended)

        ;; Ensure milestone index is valid
        (asserts! (< milestone-index (get total-milestones proposal)) err-invalid-milestone)

        ;; Create milestone
        (map-set milestones
            { milestone-id: milestone-id }
            {
                proposal-id: proposal-id,
                description: description,
                funding-percentage: funding-percentage,
                completed: false,
                completion-date: u0,
                impact-report: ""
            }
        )

        ;; Map milestone to proposal
        (map-set proposal-milestones
            { proposal-id: proposal-id, milestone-index: milestone-index }
            { milestone-id: milestone-id }
        )

        (var-set milestone-nonce milestone-id)
        (ok milestone-id)
    )
)

;; Vote on a proposal
(define-public (vote-on-proposal (proposal-id uint) (vote-for bool))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        ;; Check voting is still active
        (asserts! (< stacks-block-height (get voting-end-block proposal)) err-voting-ended)
        (asserts! (is-eq (get status proposal) "voting") err-voting-active)

        ;; Check user hasn't voted already
        (asserts! (not (has-voted proposal-id tx-sender)) err-already-voted)

        ;; Record vote
        (map-set votes
            { proposal-id: proposal-id, voter: tx-sender }
            { vote: vote-for }
        )

        ;; Update vote count
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                votes-for: (if vote-for (+ (get votes-for proposal) u1) (get votes-for proposal)),
                votes-against: (if vote-for (get votes-against proposal) (+ (get votes-against proposal) u1))
            })
        )

        (ok true)
    )
)

;; Finalize voting and determine proposal status
(define-public (finalize-voting (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        ;; Check voting has ended
        (asserts! (>= stacks-block-height (get voting-end-block proposal)) err-voting-active)
        (asserts! (is-eq (get status proposal) "voting") err-voting-ended)

        ;; Determine if proposal is approved
        (let
            (
                (approved (is-proposal-approved proposal-id))
            )
            (map-set proposals
                { proposal-id: proposal-id }
                (merge proposal {
                    status: (if approved "approved" "rejected")
                })
            )
            (ok approved)
        )
    )
)

;; Fund an approved proposal (called by contract owner or funding source)
(define-public (fund-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
        )
        ;; Check proposal is approved
        (asserts! (is-eq (get status proposal) "approved") err-not-approved)

        ;; Transfer funds to contract
        (try! (stx-transfer? (get funding-amount proposal) tx-sender (as-contract tx-sender)))

        ;; Update status to funded
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                status: "funded"
            })
        )

        (ok true)
    )
)

;; Complete a milestone
(define-public (complete-milestone
    (proposal-id uint)
    (milestone-index uint)
    (impact-report (string-ascii 500))
)
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (milestone-ref (unwrap! (map-get? proposal-milestones { proposal-id: proposal-id, milestone-index: milestone-index }) err-invalid-milestone))
            (milestone (unwrap! (map-get? milestones { milestone-id: (get milestone-id milestone-ref) }) err-not-found))
        )
        ;; Only researcher can complete milestones
        (asserts! (is-eq tx-sender (get researcher proposal)) err-unauthorized)

        ;; Check proposal is funded
        (asserts! (is-eq (get status proposal) "funded") err-proposal-not-active)

        ;; Check milestone not already completed
        (asserts! (not (get completed milestone)) err-milestone-not-completed)

        ;; Mark milestone as completed
        (map-set milestones
            { milestone-id: (get milestone-id milestone-ref) }
            (merge milestone {
                completed: true,
                completion-date: stacks-block-height,
                impact-report: impact-report
            })
        )

        ;; Update proposal completed milestones count
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                completed-milestones: (+ (get completed-milestones proposal) u1),
                status: (if (is-eq (+ (get completed-milestones proposal) u1) (get total-milestones proposal))
                            "completed"
                            "funded")
            })
        )

        (ok true)
    )
)

;; Release funds for a completed milestone
(define-public (release-milestone-funds
    (proposal-id uint)
    (milestone-index uint)
)
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (milestone-ref (unwrap! (map-get? proposal-milestones { proposal-id: proposal-id, milestone-index: milestone-index }) err-invalid-milestone))
            (milestone (unwrap! (map-get? milestones { milestone-id: (get milestone-id milestone-ref) }) err-not-found))
            (release-amount (/ (* (get funding-amount proposal) (get funding-percentage milestone)) u100))
        )
        ;; Check milestone is completed
        (asserts! (get completed milestone) err-milestone-not-completed)

        ;; Transfer funds from contract to researcher
        (try! (as-contract (stx-transfer? release-amount tx-sender (get researcher proposal))))

        ;; Update funds released
        (map-set proposals
            { proposal-id: proposal-id }
            (merge proposal {
                funds-released: (+ (get funds-released proposal) release-amount)
            })
        )

        (ok release-amount)
    )
)

;; Update impact metrics
(define-public (update-impact-metrics
    (proposal-id uint)
    (impact-score uint)
    (data-collected uint)
    (publications uint)
    (community-benefit uint)
)
    (let
        (
            (proposal (unwrap! (map-get? proposals { proposal-id: proposal-id }) err-not-found))
            (current-metrics (unwrap! (map-get? impact-metrics { proposal-id: proposal-id }) err-not-found))
        )
        ;; Only researcher can update metrics
        (asserts! (is-eq tx-sender (get researcher proposal)) err-unauthorized)

        (map-set impact-metrics
            { proposal-id: proposal-id }
            {
                total-impact-score: (+ (get total-impact-score current-metrics) impact-score),
                data-collected: (+ (get data-collected current-metrics) data-collected),
                publications: (+ (get publications current-metrics) publications),
                community-benefit-score: (+ (get community-benefit-score current-metrics) community-benefit)
            }
        )

        (ok true)
    )
)

;; private functions
;; (none currently needed)
