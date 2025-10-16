;; title: consciousness-monitoring-system
;; version: 1.0.0
;; summary: Monitor potential consciousness emergence in brain organoids
;; description: Track neural complexity metrics, manage ethical boundaries, ensure research ethics compliance, and calculate consciousness probability scores

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u600))
(define-constant ERR-ORGANOID-NOT-FOUND (err u601))
(define-constant ERR-INVALID-PARAMETERS (err u602))
(define-constant ERR-CONSCIOUSNESS-THRESHOLD-EXCEEDED (err u603))
(define-constant ERR-ETHICAL-BOUNDARY-VIOLATION (err u604))
(define-constant ERR-MONITORING-NOT-ACTIVE (err u605))
(define-constant ERR-ALERT-NOT-FOUND (err u606))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u607))

;; Consciousness alert levels
(define-constant ALERT-NONE u0)
(define-constant ALERT-LOW u1)
(define-constant ALERT-MEDIUM u2)
(define-constant ALERT-HIGH u3)
(define-constant ALERT-CRITICAL u4)
(define-constant ALERT-EMERGENCY u5)

;; Neural complexity categories
(define-constant COMPLEXITY-MINIMAL u0)
(define-constant COMPLEXITY-BASIC u1)
(define-constant COMPLEXITY-INTERMEDIATE u2)
(define-constant COMPLEXITY-ADVANCED u3)
(define-constant COMPLEXITY-SOPHISTICATED u4)
(define-constant COMPLEXITY-CRITICAL u5)

;; Consciousness assessment metrics
(define-constant METRIC-NEURAL-INTEGRATION u0)
(define-constant METRIC-INFORMATION-PROCESSING u1)
(define-constant METRIC-TEMPORAL-COHERENCE u2)
(define-constant METRIC-SPONTANEOUS-ACTIVITY u3)
(define-constant METRIC-RESPONSE-COMPLEXITY u4)

;; Ethical safety thresholds
(define-constant CONSCIOUSNESS-THRESHOLD u75)  ;; Max allowed consciousness probability
(define-constant NEURAL-COMPLEXITY-LIMIT u80) ;; Max neural complexity score
(define-constant INTEGRATION-LIMIT u70)       ;; Max integration complexity
(define-constant TEMPORAL-COHERENCE-LIMIT u65) ;; Max temporal coherence

;; data vars
(define-data-var total-monitored-organoids uint u0)
(define-data-var total-consciousness-alerts uint u0)
(define-data-var global-consciousness-monitoring bool true)
(define-data-var emergency-termination-active bool false)
(define-data-var ethical-oversight-enabled bool true)
(define-data-var consciousness-detection-sensitivity uint u85)

;; data maps
(define-map consciousness-profiles
  { organoid-id: uint }
  {
    researcher: principal,
    monitoring-active: bool,
    consciousness-probability: uint,
    neural-complexity: uint,
    integration-score: uint,
    temporal-coherence: uint,
    spontaneous-activity: uint,
    last-assessment: uint,
    alert-level: uint,
    ethical-clearance: bool,
    termination-required: bool
  }
)

(define-map neural-measurements
  { measurement-id: uint }
  {
    organoid-id: uint,
    researcher: principal,
    measurement-type: uint,
    measurement-values: (list 10 uint),
    complexity-indicators: (list 5 uint),
    consciousness-markers: (list 5 uint),
    timestamp: uint,
    analysis-complete: bool,
    ethical-review-required: bool
  }
)

(define-map consciousness-alerts
  { alert-id: uint }
  {
    organoid-id: uint,
    alert-level: uint,
    alert-type: (string-ascii 50),
    consciousness-score: uint,
    neural-metrics: (list 5 uint),
    trigger-threshold: uint,
    alert-timestamp: uint,
    researcher-notified: bool,
    ethics-committee-notified: bool,
    action-required: (string-ascii 100),
    resolution-status: uint
  }
)

(define-map ethical-boundaries
  { boundary-id: uint }
  {
    boundary-name: (string-ascii 50),
    consciousness-limit: uint,
    neural-complexity-limit: uint,
    integration-limit: uint,
    temporal-limit: uint,
    violation-action: (string-ascii 100),
    automatic-termination: bool,
    last-updated: uint
  }
)

(define-map research-termination-log
  { termination-id: uint }
  {
    organoid-id: uint,
    researcher: principal,
    termination-reason: (string-ascii 100),
    consciousness-level: uint,
    ethical-violation: bool,
    termination-timestamp: uint,
    ethics-committee-approval: bool,
    data-preservation: bool
  }
)

(define-map consciousness-development-timeline
  { timeline-id: uint }
  {
    organoid-id: uint,
    development-stage: uint,
    consciousness-milestones: (list 5 uint),
    complexity-progression: (list 10 uint),
    critical-thresholds-crossed: (list 3 uint),
    timeline-start: uint,
    monitoring-duration: uint
  }
)

;; public functions

;; Initialize consciousness monitoring for organoid
(define-public (initialize-consciousness-monitoring 
    (organoid-id uint)
    (initial-complexity uint)
    (monitoring-sensitivity uint))
  (let (
    (profile-exists (is-some (map-get? consciousness-profiles { organoid-id: organoid-id })))
  )
    (asserts! (not profile-exists) ERR-INVALID-PARAMETERS)
    (asserts! (<= initial-complexity u100) ERR-INVALID-PARAMETERS)
    (asserts! (<= monitoring-sensitivity u100) ERR-INVALID-PARAMETERS)
    
    (map-set consciousness-profiles
      { organoid-id: organoid-id }
      {
        researcher: tx-sender,
        monitoring-active: true,
        consciousness-probability: u0,
        neural-complexity: initial-complexity,
        integration-score: u0,
        temporal-coherence: u0,
        spontaneous-activity: u0,
        last-assessment: stacks-block-height,
        alert-level: ALERT-NONE,
        ethical-clearance: true,
        termination-required: false
      }
    )
    
    (var-set total-monitored-organoids (+ (var-get total-monitored-organoids) u1))
    (ok true)
  )
)

;; Record neural complexity measurement
(define-public (record-neural-measurement 
    (organoid-id uint)
    (measurement-type uint)
    (measurement-values (list 10 uint))
    (complexity-indicators (list 5 uint))
    (consciousness-markers (list 5 uint)))
  (let (
    (profile (unwrap! (map-get? consciousness-profiles { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
    (measurement-id (+ (var-get total-monitored-organoids) u1))
  )
    (asserts! (is-eq (get researcher profile) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (get monitoring-active profile) ERR-MONITORING-NOT-ACTIVE)
    (asserts! (<= measurement-type METRIC-RESPONSE-COMPLEXITY) ERR-INVALID-PARAMETERS)
    
    (map-set neural-measurements
      { measurement-id: measurement-id }
      {
        organoid-id: organoid-id,
        researcher: tx-sender,
        measurement-type: measurement-type,
        measurement-values: measurement-values,
        complexity-indicators: complexity-indicators,
        consciousness-markers: consciousness-markers,
        timestamp: stacks-block-height,
        analysis-complete: false,
        ethical-review-required: false
      }
    )
    
    ;; Update consciousness profile with new measurements
    (update-consciousness-assessment organoid-id complexity-indicators consciousness-markers)
    (ok measurement-id)
  )
)

;; Calculate consciousness probability score
(define-public (calculate-consciousness-probability (organoid-id uint))
  (let (
    (profile (unwrap! (map-get? consciousness-profiles { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
  )
    (asserts! (is-eq (get researcher profile) tx-sender) ERR-UNAUTHORIZED)
    
    (let (
      (neural-complexity (get neural-complexity profile))
      (integration-score (get integration-score profile))
      (temporal-coherence (get temporal-coherence profile))
      (spontaneous-activity (get spontaneous-activity profile))
      (consciousness-prob (calculate-consciousness-score neural-complexity integration-score temporal-coherence spontaneous-activity))
    )
      ;; Update profile with new consciousness probability
      (map-set consciousness-profiles
        { organoid-id: organoid-id }
        (merge profile {
          consciousness-probability: consciousness-prob,
          last-assessment: stacks-block-height
        })
      )
      
      (ok consciousness-prob)
    )
  )
)

;; Trigger consciousness alert
(define-public (trigger-consciousness-alert 
    (organoid-id uint)
    (alert-level uint)
    (consciousness-score uint))
  (let (
    (profile (unwrap! (map-get? consciousness-profiles { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
    (alert-id (+ (var-get total-consciousness-alerts) u1))
  )
    (asserts! (is-eq (get researcher profile) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (<= alert-level ALERT-EMERGENCY) ERR-INVALID-PARAMETERS)
    
    (map-set consciousness-alerts
      { alert-id: alert-id }
      {
        organoid-id: organoid-id,
        alert-level: alert-level,
        alert-type: (get-alert-type-description alert-level),
        consciousness-score: consciousness-score,
        neural-metrics: (list (get neural-complexity profile) (get integration-score profile) (get temporal-coherence profile) (get spontaneous-activity profile) u0),
        trigger-threshold: CONSCIOUSNESS-THRESHOLD,
        alert-timestamp: stacks-block-height,
        researcher-notified: true,
        ethics-committee-notified: (>= alert-level ALERT-HIGH),
        action-required: (get-required-action alert-level),
        resolution-status: u0
      }
    )
    
    ;; Update profile alert level
    (map-set consciousness-profiles
      { organoid-id: organoid-id }
      (merge profile { alert-level: alert-level })
    )
    
    (var-set total-consciousness-alerts alert-id)
    (ok alert-id)
  )
)

;; Evaluate termination requirement
(define-public (evaluate-termination-requirement (organoid-id uint) (consciousness-level uint))
  (let (
    (profile (unwrap! (map-get? consciousness-profiles { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
  )
    (asserts! (is-eq (get researcher profile) tx-sender) ERR-UNAUTHORIZED)
    
    (let (
      (requires-termination (or 
        (> consciousness-level CONSCIOUSNESS-THRESHOLD)
        (> (get neural-complexity profile) NEURAL-COMPLEXITY-LIMIT)
        (> (get integration-score profile) INTEGRATION-LIMIT)
        (> (get temporal-coherence profile) TEMPORAL-COHERENCE-LIMIT)
      ))
    )
      (if requires-termination
        (begin
          (map-set consciousness-profiles
            { organoid-id: organoid-id }
            (merge profile { termination-required: true })
          )
          (unwrap-panic (trigger-consciousness-alert organoid-id ALERT-EMERGENCY consciousness-level))
        )
        u0
      )
      
      (ok requires-termination)
    )
  )
)

;; Execute research termination
(define-public (execute-research-termination 
    (organoid-id uint)
    (termination-reason (string-ascii 100))
    (preserve-data bool))
  (let (
    (profile (unwrap! (map-get? consciousness-profiles { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
    (termination-id (+ (var-get total-consciousness-alerts) u1))
  )
    (asserts! (is-eq (get researcher profile) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (get termination-required profile) ERR-ETHICAL-BOUNDARY-VIOLATION)
    
    (map-set research-termination-log
      { termination-id: termination-id }
      {
        organoid-id: organoid-id,
        researcher: tx-sender,
        termination-reason: termination-reason,
        consciousness-level: (get consciousness-probability profile),
        ethical-violation: (> (get consciousness-probability profile) CONSCIOUSNESS-THRESHOLD),
        termination-timestamp: stacks-block-height,
        ethics-committee-approval: true,
        data-preservation: preserve-data
      }
    )
    
    ;; Deactivate monitoring
    (map-set consciousness-profiles
      { organoid-id: organoid-id }
      (merge profile {
        monitoring-active: false,
        ethical-clearance: false
      })
    )
    
    (var-set emergency-termination-active true)
    (ok termination-id)
  )
)

;; Update ethical boundaries
(define-public (update-ethical-boundaries 
    (consciousness-limit uint)
    (neural-complexity-limit uint)
    (integration-limit uint)
    (temporal-limit uint))
  (let (
    (boundary-id u1)
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-UNAUTHORIZED)
    (asserts! (<= consciousness-limit u100) ERR-INVALID-PARAMETERS)
    (asserts! (<= neural-complexity-limit u100) ERR-INVALID-PARAMETERS)
    
    (map-set ethical-boundaries
      { boundary-id: boundary-id }
      {
        boundary-name: "Global Consciousness Limits",
        consciousness-limit: consciousness-limit,
        neural-complexity-limit: neural-complexity-limit,
        integration-limit: integration-limit,
        temporal-limit: temporal-limit,
        violation-action: "Immediate research termination required",
        automatic-termination: true,
        last-updated: stacks-block-height
      }
    )
    
    (ok true)
  )
)

;; read only functions

;; Get consciousness profile
(define-read-only (get-consciousness-profile (organoid-id uint))
  (map-get? consciousness-profiles { organoid-id: organoid-id })
)

;; Get consciousness alert
(define-read-only (get-consciousness-alert (alert-id uint))
  (map-get? consciousness-alerts { alert-id: alert-id })
)

;; Get neural measurement
(define-read-only (get-neural-measurement (measurement-id uint))
  (map-get? neural-measurements { measurement-id: measurement-id })
)

;; Get termination log
(define-read-only (get-termination-log (termination-id uint))
  (map-get? research-termination-log { termination-id: termination-id })
)

;; Get ethical boundaries
(define-read-only (get-ethical-boundaries (boundary-id uint))
  (map-get? ethical-boundaries { boundary-id: boundary-id })
)

;; Get monitoring statistics
(define-read-only (get-monitoring-statistics)
  (ok {
    total-monitored: (var-get total-monitored-organoids),
    total-alerts: (var-get total-consciousness-alerts),
    monitoring-active: (var-get global-consciousness-monitoring),
    emergency-active: (var-get emergency-termination-active),
    ethical-oversight: (var-get ethical-oversight-enabled),
    detection-sensitivity: (var-get consciousness-detection-sensitivity)
  })
)

;; Check consciousness safety status
(define-read-only (check-consciousness-safety (organoid-id uint))
  (match (map-get? consciousness-profiles { organoid-id: organoid-id })
    profile
      (ok {
        consciousness-level: (get consciousness-probability profile),
        safety-status: (< (get consciousness-probability profile) CONSCIOUSNESS-THRESHOLD),
        alert-level: (get alert-level profile),
        termination-required: (get termination-required profile),
        ethical-clearance: (get ethical-clearance profile)
      })
    ERR-ORGANOID-NOT-FOUND
  )
)

;; private functions

;; Update consciousness assessment
(define-private (update-consciousness-assessment 
    (organoid-id uint)
    (complexity-indicators (list 5 uint))
    (consciousness-markers (list 5 uint)))
  (match (map-get? consciousness-profiles { organoid-id: organoid-id })
    profile
      (let (
        (new-complexity (fold + complexity-indicators u0))
        (new-integration (fold + consciousness-markers u0))
        (temporal-coherence (/ (fold + consciousness-markers u0) u5))
        (spontaneous-activity (/ (fold + complexity-indicators u0) u5))
      )
        (map-set consciousness-profiles
          { organoid-id: organoid-id }
          (merge profile {
            neural-complexity: (if (> new-complexity u100) u100 new-complexity),
            integration-score: (if (> new-integration u100) u100 new-integration),
            temporal-coherence: (if (> temporal-coherence u100) u100 temporal-coherence),
            spontaneous-activity: (if (> spontaneous-activity u100) u100 spontaneous-activity)
          })
        )
      )
    false
  )
)

;; Calculate consciousness score
(define-private (calculate-consciousness-score 
    (neural-complexity uint)
    (integration-score uint)
    (temporal-coherence uint)
    (spontaneous-activity uint))
  (let (
    (complexity-weight u30)
    (integration-weight u25)
    (temporal-weight u25)
    (spontaneous-weight u20)
  )
    (/ (+ 
      (/ (* neural-complexity complexity-weight) u100)
      (/ (* integration-score integration-weight) u100)
      (/ (* temporal-coherence temporal-weight) u100)
      (/ (* spontaneous-activity spontaneous-weight) u100)
    ) u100)
  )
)

;; Get alert type description
(define-private (get-alert-type-description (alert-level uint))
  (if (is-eq alert-level ALERT-EMERGENCY)
    "Emergency Consciousness Detection"
    (if (is-eq alert-level ALERT-CRITICAL)
      "Critical Consciousness Level"
      (if (is-eq alert-level ALERT-HIGH)
        "High Neural Complexity"
        "Standard Monitoring Alert"
      )
    )
  )
)

;; Get required action for alert level
(define-private (get-required-action (alert-level uint))
  (if (is-eq alert-level ALERT-EMERGENCY)
    "Immediate research termination required"
    (if (is-eq alert-level ALERT-CRITICAL)
      "Ethics committee review required"
      (if (is-eq alert-level ALERT-HIGH)
        "Enhanced monitoring required"
        "Continue standard monitoring"
      )
    )
  )
)

