;; Mission Outcome Tracker Contract
;; Track drone swarm mission outcomes and effectiveness, measure search coverage efficiency,
;; calculate rescue success rates, optimize swarm algorithms, and reward swarm operators

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u400))
(define-constant ERR-NOT-FOUND (err u401))
(define-constant ERR-INVALID-METRICS (err u402))
(define-constant ERR-MISSION-NOT-COMPLETED (err u403))
(define-constant ERR-ALREADY-EVALUATED (err u404))
(define-constant ERR-INSUFFICIENT-DATA (err u405))
(define-constant ERR-INVALID-REWARD (err u406))

;; Mission Type Constants
(define-constant MISSION-SEARCH-RESCUE u0)
(define-constant MISSION-AGRICULTURAL u1)
(define-constant MISSION-SURVEILLANCE u2)
(define-constant MISSION-DELIVERY u3)
(define-constant MISSION-MAPPING u4)

;; Performance Grade Constants
(define-constant GRADE-EXCELLENT u90)
(define-constant GRADE-GOOD u75)
(define-constant GRADE-AVERAGE u60)
(define-constant GRADE-POOR u40)

;; Data Variables
(define-data-var outcome-counter uint u0)
(define-data-var total-missions-tracked uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var average-success-rate uint u0)

;; Mission outcome tracking
(define-map mission-outcomes
  { outcome-id: uint }
  {
    mission-id: uint,
    operator: principal,
    mission-type: uint,
    start-time: uint,
    completion-time: uint,
    target-coverage: uint,
    actual-coverage: uint,
    search-efficiency: uint,
    resource-utilization: uint,
    safety-incidents: uint,
    objectives-completed: uint,
    total-objectives: uint,
    success-rate: uint,
    evaluated: bool
  }
)

;; Operator performance tracking
(define-map operator-performance
  { operator: principal }
  {
    total-missions: uint,
    successful-missions: uint,
    total-coverage-achieved: uint,
    average-efficiency: uint,
    safety-record: uint,
    total-rewards-earned: uint,
    performance-grade: uint,
    last-mission-time: uint,
    specialization: uint
  }
)

;; Mission analytics and insights
(define-map mission-analytics
  { analytics-id: uint }
  {
    mission-type: uint,
    date-period: uint,
    total-missions: uint,
    success-rate: uint,
    average-duration: uint,
    coverage-efficiency: uint,
    cost-effectiveness: uint,
    improvement-recommendations: (string-ascii 512)
  }
)

;; Search pattern optimization
(define-map search-patterns
  { pattern-id: uint }
  {
    pattern-name: (string-ascii 64),
    mission-type: uint,
    grid-spacing: uint,
    overlap-percentage: uint,
    altitude-profile: (list 10 uint),
    success-rate: uint,
    efficiency-score: uint,
    usage-count: uint,
    created-by: principal
  }
)

;; Reward distribution records
(define-map reward-distributions
  { distribution-id: uint }
  {
    mission-id: uint,
    operator: principal,
    base-reward: uint,
    performance-bonus: uint,
    safety-bonus: uint,
    efficiency-bonus: uint,
    total-reward: uint,
    distribution-time: uint,
    payment-status: (string-ascii 32)
  }
)

;; Algorithm optimization tracking
(define-map algorithm-improvements
  { improvement-id: uint }
  {
    algorithm-type: (string-ascii 64),
    previous-performance: uint,
    new-performance: uint,
    improvement-percentage: uint,
    implementation-date: uint,
    validated: bool,
    created-by: principal
  }
)

;; Private Functions

;; Calculate mission success rate
(define-private (calculate-success-rate (objectives-completed uint) (total-objectives uint))
  (if (> total-objectives u0)
    (/ (* objectives-completed u100) total-objectives)
    u0
  )
)

;; Calculate efficiency score based on coverage and time
(define-private (calculate-efficiency-score (actual-coverage uint) (target-coverage uint) (mission-duration uint))
  (let
    (
      (coverage-ratio (if (> target-coverage u0) (/ (* actual-coverage u100) target-coverage) u0))
      (time-factor (if (> mission-duration u0) (/ u3600 mission-duration) u100)) ;; Assume 1 hour baseline
    )
    (/ (+ coverage-ratio time-factor) u2)
  )
)

;; Determine performance grade
(define-private (determine-performance-grade (success-rate uint) (efficiency uint) (safety-score uint))
  (let
    (
      (composite-score (/ (+ success-rate efficiency safety-score) u3))
    )
    (if (>= composite-score GRADE-EXCELLENT)
      GRADE-EXCELLENT
      (if (>= composite-score GRADE-GOOD)
        GRADE-GOOD
        (if (>= composite-score GRADE-AVERAGE)
          GRADE-AVERAGE
          GRADE-POOR
        )
      )
    )
  )
)

;; Calculate reward based on performance
(define-private (calculate-performance-reward (base-reward uint) (success-rate uint) (efficiency uint) (safety-incidents uint))
  (let
    (
      (performance-multiplier (/ (+ success-rate efficiency) u200)) ;; Average of success and efficiency
      (safety-penalty (if (> safety-incidents u0) (/ safety-incidents u10) u0))
      (adjusted-multiplier (if (> performance-multiplier safety-penalty)
                            (- performance-multiplier safety-penalty)
                            u1))
    )
    (/ (* base-reward adjusted-multiplier) u100)
  )
)

;; Public Functions

;; Record mission outcome
(define-public (record-mission-outcome
  (mission-id uint)
  (mission-type uint)
  (completion-time uint)
  (target-coverage uint)
  (actual-coverage uint)
  (objectives-completed uint)
  (total-objectives uint)
  (safety-incidents uint)
)
  (let
    (
      (new-outcome-id (+ (var-get outcome-counter) u1))
      (success-rate (calculate-success-rate objectives-completed total-objectives))
      (mission-duration (if (> completion-time stacks-block-height) u0 (- completion-time stacks-block-height)))
      (efficiency (calculate-efficiency-score actual-coverage target-coverage mission-duration))
    )
    (map-set mission-outcomes
      { outcome-id: new-outcome-id }
      {
        mission-id: mission-id,
        operator: tx-sender,
        mission-type: mission-type,
        start-time: stacks-block-height,
        completion-time: completion-time,
        target-coverage: target-coverage,
        actual-coverage: actual-coverage,
        search-efficiency: efficiency,
        resource-utilization: u85, ;; Placeholder - would be calculated from real data
        safety-incidents: safety-incidents,
        objectives-completed: objectives-completed,
        total-objectives: total-objectives,
        success-rate: success-rate,
        evaluated: false
      }
    )
    (var-set outcome-counter new-outcome-id)
    (var-set total-missions-tracked (+ (var-get total-missions-tracked) u1))
    (ok new-outcome-id)
  )
)

;; Evaluate mission performance and update operator stats
(define-public (evaluate-mission-performance (outcome-id uint))
  (match (map-get? mission-outcomes { outcome-id: outcome-id })
    outcome-data
    (begin
      (asserts! (not (get evaluated outcome-data)) ERR-ALREADY-EVALUATED)
      (let
        (
          (operator (get operator outcome-data))
          (success-rate (get success-rate outcome-data))
          (efficiency (get search-efficiency outcome-data))
          (safety-score (if (is-eq (get safety-incidents outcome-data) u0) u100 u80))
        )
        ;; Update mission as evaluated
        (map-set mission-outcomes
          { outcome-id: outcome-id }
          (merge outcome-data { evaluated: true })
        )
        ;; Update operator performance
        (match (map-get? operator-performance { operator: operator })
          existing-performance
          (let
            (
              (new-total-missions (+ (get total-missions existing-performance) u1))
              (new-successful-missions (+ (get successful-missions existing-performance) 
                                        (if (>= success-rate u70) u1 u0)))
              (new-avg-efficiency (/ (+ (* (get average-efficiency existing-performance) 
                                         (get total-missions existing-performance))
                                      efficiency)
                                   new-total-missions))
            )
            (map-set operator-performance
              { operator: operator }
              (merge existing-performance {
                total-missions: new-total-missions,
                successful-missions: new-successful-missions,
                total-coverage-achieved: (+ (get total-coverage-achieved existing-performance) 
                                          (get actual-coverage outcome-data)),
                average-efficiency: new-avg-efficiency,
                performance-grade: (determine-performance-grade success-rate efficiency safety-score),
                last-mission-time: (get completion-time outcome-data)
              })
            )
          )
          ;; Create new operator record
          (map-set operator-performance
            { operator: operator }
            {
              total-missions: u1,
              successful-missions: (if (>= success-rate u70) u1 u0),
              total-coverage-achieved: (get actual-coverage outcome-data),
              average-efficiency: efficiency,
              safety-record: safety-score,
              total-rewards-earned: u0,
              performance-grade: (determine-performance-grade success-rate efficiency safety-score),
              last-mission-time: (get completion-time outcome-data),
              specialization: (get mission-type outcome-data)
            }
          )
        )
        (ok true)
      )
    )
    ERR-NOT-FOUND
  )
)

;; Distribute rewards based on performance
(define-public (distribute-rewards (outcome-id uint) (base-reward uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (match (map-get? mission-outcomes { outcome-id: outcome-id })
      outcome-data
      (begin
        (asserts! (get evaluated outcome-data) ERR-MISSION-NOT-COMPLETED)
        (let
          (
            (operator (get operator outcome-data))
            (performance-reward (calculate-performance-reward base-reward 
                                                             (get success-rate outcome-data)
                                                             (get search-efficiency outcome-data)
                                                             (get safety-incidents outcome-data)))
            (safety-bonus (if (is-eq (get safety-incidents outcome-data) u0) (/ base-reward u10) u0))
            (efficiency-bonus (if (>= (get search-efficiency outcome-data) u85) (/ base-reward u20) u0))
            (total-reward (+ performance-reward safety-bonus efficiency-bonus))
            (new-distribution-id (+ (var-get total-missions-tracked) u1))
          )
          (map-set reward-distributions
            { distribution-id: new-distribution-id }
            {
              mission-id: (get mission-id outcome-data),
              operator: operator,
              base-reward: base-reward,
              performance-bonus: performance-reward,
              safety-bonus: safety-bonus,
              efficiency-bonus: efficiency-bonus,
              total-reward: total-reward,
              distribution-time: stacks-block-height,
              payment-status: "pending"
            }
          )
          ;; Update operator's total rewards
          (match (map-get? operator-performance { operator: operator })
            performance-data
            (map-set operator-performance
              { operator: operator }
              (merge performance-data {
                total-rewards-earned: (+ (get total-rewards-earned performance-data) total-reward)
              })
            )
            true ;; Should not happen if evaluate-mission-performance was called first
          )
          (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) total-reward))
          (ok total-reward)
        )
      )
      ERR-NOT-FOUND
    )
  )
)

;; Submit search pattern optimization
(define-public (submit-search-pattern
  (pattern-name (string-ascii 64))
  (mission-type uint)
  (grid-spacing uint)
  (overlap-percentage uint)
  (altitude-profile (list 10 uint))
)
  (let
    (
      (new-pattern-id (+ (var-get outcome-counter) u100))
    )
    (map-set search-patterns
      { pattern-id: new-pattern-id }
      {
        pattern-name: pattern-name,
        mission-type: mission-type,
        grid-spacing: grid-spacing,
        overlap-percentage: overlap-percentage,
        altitude-profile: altitude-profile,
        success-rate: u0, ;; To be updated as pattern is used
        efficiency-score: u0,
        usage-count: u0,
        created-by: tx-sender
      }
    )
    (ok new-pattern-id)
  )
)

;; Update algorithm performance metrics
(define-public (update-algorithm-performance
  (algorithm-type (string-ascii 64))
  (previous-performance uint)
  (new-performance uint)
)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (let
      (
        (improvement-id (+ (var-get outcome-counter) u200))
        (improvement-pct (if (> previous-performance u0)
                          (/ (* (- new-performance previous-performance) u100) previous-performance)
                          u0))
      )
      (map-set algorithm-improvements
        { improvement-id: improvement-id }
        {
          algorithm-type: algorithm-type,
          previous-performance: previous-performance,
          new-performance: new-performance,
          improvement-percentage: improvement-pct,
          implementation-date: stacks-block-height,
          validated: false,
          created-by: tx-sender
        }
      )
      (ok improvement-id)
    )
  )
)

;; Generate mission analytics report
(define-public (generate-mission-analytics (mission-type uint) (date-period uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (let
      (
        (analytics-id (+ (var-get outcome-counter) u300))
      )
      ;; Simplified analytics - in real implementation would aggregate actual mission data
      (map-set mission-analytics
        { analytics-id: analytics-id }
        {
          mission-type: mission-type,
          date-period: date-period,
          total-missions: (var-get total-missions-tracked),
          success-rate: (var-get average-success-rate),
          average-duration: u120, ;; minutes
          coverage-efficiency: u82,
          cost-effectiveness: u78,
          improvement-recommendations: "Optimize flight patterns for better coverage"
        }
      )
      (ok analytics-id)
    )
  )
)

;; Read-only Functions

;; Get mission outcome
(define-read-only (get-mission-outcome (outcome-id uint))
  (map-get? mission-outcomes { outcome-id: outcome-id })
)

;; Get operator performance
(define-read-only (get-operator-performance (operator principal))
  (map-get? operator-performance { operator: operator })
)

;; Get mission analytics
(define-read-only (get-mission-analytics (analytics-id uint))
  (map-get? mission-analytics { analytics-id: analytics-id })
)

;; Get search pattern
(define-read-only (get-search-pattern (pattern-id uint))
  (map-get? search-patterns { pattern-id: pattern-id })
)

;; Get reward distribution
(define-read-only (get-reward-distribution (distribution-id uint))
  (map-get? reward-distributions { distribution-id: distribution-id })
)

;; Get algorithm improvement
(define-read-only (get-algorithm-improvement (improvement-id uint))
  (map-get? algorithm-improvements { improvement-id: improvement-id })
)

;; Get system statistics
(define-read-only (get-system-statistics)
  {
    total-outcomes: (var-get outcome-counter),
    total-missions-tracked: (var-get total-missions-tracked),
    total-rewards-distributed: (var-get total-rewards-distributed),
    average-success-rate: (var-get average-success-rate)
  }
)

