;; title: organoid-research-coordinator
;; version: 1.0.0
;; summary: Coordinate brain organoid research and development
;; description: Manage ethical oversight protocols, track research outcomes, facilitate data sharing, and ensure responsible neuroscience research

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u500))
(define-constant ERR-PROJECT-NOT-FOUND (err u501))
(define-constant ERR-INVALID-PARAMETERS (err u502))
(define-constant ERR-ORGANOID-NOT-FOUND (err u503))
(define-constant ERR-ETHICAL-VIOLATION (err u504))
(define-constant ERR-INSUFFICIENT-FUNDING (err u505))
(define-constant ERR-STUDY-NOT-APPROVED (err u506))
(define-constant ERR-DATA-ACCESS-DENIED (err u507))
(define-constant ERR-PROTOCOL-VIOLATION (err u508))

;; Research project status constants
(define-constant STATUS-PROPOSED u0)
(define-constant STATUS-UNDER-REVIEW u1)
(define-constant STATUS-APPROVED u2)
(define-constant STATUS-ACTIVE u3)
(define-constant STATUS-COMPLETED u4)
(define-constant STATUS-SUSPENDED u5)
(define-constant STATUS-TERMINATED u6)

;; Organoid development stages
(define-constant STAGE-INITIALIZATION u0)
(define-constant STAGE-DIFFERENTIATION u1)
(define-constant STAGE-MATURATION u2)
(define-constant STAGE-EXPERIMENTAL u3)
(define-constant STAGE-ANALYSIS u4)
(define-constant STAGE-ARCHIVED u5)

;; Disease types for modeling
(define-constant DISEASE-ALZHEIMER u0)
(define-constant DISEASE-PARKINSON u1)
(define-constant DISEASE-AUTISM u2)
(define-constant DISEASE-SCHIZOPHRENIA u3)
(define-constant DISEASE-EPILEPSY u4)
(define-constant DISEASE-ALS u5)
(define-constant DISEASE-HUNTINGTON u6)

;; Ethical approval levels
(define-constant ETHICS-PENDING u0)
(define-constant ETHICS-APPROVED u1)
(define-constant ETHICS-CONDITIONAL u2)
(define-constant ETHICS-REJECTED u3)

;; data vars
(define-data-var total-research-projects uint u0)
(define-data-var total-organoids uint u0)
(define-data-var total-researchers uint u0)
(define-data-var global-research-fund uint u0)
(define-data-var ethical-review-active bool true)
(define-data-var animal-testing-reduction-percentage uint u90)

;; data maps
(define-map research-projects
  { project-id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 300),
    principal-investigator: principal,
    collaborators: (list 10 principal),
    disease-focus: uint,
    funding-required: uint,
    funding-received: uint,
    ethical-approval: uint,
    start-date: uint,
    expected-duration: uint,
    status: uint,
    organoids-created: uint,
    publications-count: uint,
    institution: (string-ascii 100)
  }
)

(define-map brain-organoids
  { organoid-id: uint }
  {
    project-id: uint,
    creator: principal,
    development-stage: uint,
    creation-date: uint,
    patient-source: (optional (string-ascii 50)),
    genetic-profile: (string-ascii 100),
    disease-modeling: uint,
    neural-complexity-score: uint,
    consciousness-indicators: uint,
    drug-testing-results: (list 5 { drug-id: (string-ascii 50), response: uint }),
    ethical-clearance: bool,
    data-sharing-consent: bool
  }
)

(define-map researcher-profiles
  { researcher: principal }
  {
    name: (string-ascii 50),
    institution: (string-ascii 100),
    specialization: (string-ascii 50),
    projects-led: uint,
    projects-collaborated: uint,
    publications: uint,
    ethical-score: uint,
    certification-level: uint,
    research-areas: (list 3 uint)
  }
)

(define-map research-data
  { data-id: uint }
  {
    project-id: uint,
    organoid-id: uint,
    researcher: principal,
    data-type: (string-ascii 50),
    measurement-results: (list 10 uint),
    imaging-data-hash: (buff 32),
    electrophysiology-data: (optional (buff 32)),
    molecular-analysis: (optional (buff 32)),
    access-level: uint,
    peer-reviewed: bool,
    publication-date: (optional uint)
  }
)

(define-map drug-testing-protocols
  { protocol-id: uint }
  {
    protocol-name: (string-ascii 100),
    target-disease: uint,
    drug-compounds: (list 5 (string-ascii 50)),
    testing-phases: (list 3 (string-ascii 100)),
    safety-parameters: (list 5 uint),
    efficacy-metrics: (list 5 uint),
    approval-status: uint,
    organoids-tested: uint
  }
)

(define-map institutional-collaborations
  { collaboration-id: uint }
  {
    lead-institution: (string-ascii 100),
    partner-institutions: (list 5 (string-ascii 100)),
    research-focus: (string-ascii 100),
    shared-resources: (list 5 (string-ascii 50)),
    data-sharing-agreement: bool,
    funding-distribution: (list 5 uint),
    collaboration-start: uint,
    expected-outcomes: (list 3 (string-ascii 100))
  }
)

(define-map ethical-review-board
  { review-id: uint }
  {
    project-id: uint,
    review-committee: (list 5 principal),
    ethical-concerns: (list 3 (string-ascii 100)),
    approval-conditions: (list 3 (string-ascii 100)),
    review-date: uint,
    decision: uint,
    monitoring-requirements: (list 3 (string-ascii 100)),
    next-review-date: uint
  }
)

;; public functions

;; Register a new research project
(define-public (register-research-project 
    (title (string-ascii 100))
    (description (string-ascii 300))
    (disease-focus uint)
    (funding-required uint)
    (expected-duration uint)
    (institution (string-ascii 100)))
  (let (
    (project-id (+ (var-get total-research-projects) u1))
  )
    (asserts! (<= disease-focus DISEASE-HUNTINGTON) ERR-INVALID-PARAMETERS)
    (asserts! (> funding-required u0) ERR-INVALID-PARAMETERS)
    (asserts! (> expected-duration u0) ERR-INVALID-PARAMETERS)
    
    (map-set research-projects
      { project-id: project-id }
      {
        title: title,
        description: description,
        principal-investigator: tx-sender,
        collaborators: (list),
        disease-focus: disease-focus,
        funding-required: funding-required,
        funding-received: u0,
        ethical-approval: ETHICS-PENDING,
        start-date: stacks-block-height,
        expected-duration: expected-duration,
        status: STATUS-PROPOSED,
        organoids-created: u0,
        publications-count: u0,
        institution: institution
      }
    )
    
    ;; Initialize researcher profile if not exists
    (update-researcher-profile tx-sender)
    (var-set total-research-projects project-id)
    (ok project-id)
  )
)

;; Create a brain organoid for research
(define-public (create-brain-organoid 
    (project-id uint)
    (patient-source (optional (string-ascii 50)))
    (genetic-profile (string-ascii 100))
    (disease-modeling uint))
  (let (
    (project (unwrap! (map-get? research-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    (organoid-id (+ (var-get total-organoids) u1))
  )
    (asserts! (is-eq (get principal-investigator project) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get ethical-approval project) ETHICS-APPROVED) ERR-STUDY-NOT-APPROVED)
    (asserts! (>= (get status project) STATUS-APPROVED) ERR-STUDY-NOT-APPROVED)
    
    (map-set brain-organoids
      { organoid-id: organoid-id }
      {
        project-id: project-id,
        creator: tx-sender,
        development-stage: STAGE-INITIALIZATION,
        creation-date: stacks-block-height,
        patient-source: patient-source,
        genetic-profile: genetic-profile,
        disease-modeling: disease-modeling,
        neural-complexity-score: u0,
        consciousness-indicators: u0,
        drug-testing-results: (list),
        ethical-clearance: true,
        data-sharing-consent: false
      }
    )
    
    ;; Update project organoid count
    (map-set research-projects
      { project-id: project-id }
      (merge project { organoids-created: (+ (get organoids-created project) u1) })
    )
    
    (var-set total-organoids organoid-id)
    (ok organoid-id)
  )
)

;; Update organoid development stage
(define-public (update-organoid-development (organoid-id uint) (new-stage uint) (complexity-score uint))
  (let (
    (organoid (unwrap! (map-get? brain-organoids { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
    (project (unwrap! (map-get? research-projects { project-id: (get project-id organoid) }) ERR-PROJECT-NOT-FOUND))
  )
    (asserts! (is-eq (get creator organoid) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (<= new-stage STAGE-ARCHIVED) ERR-INVALID-PARAMETERS)
    (asserts! (<= complexity-score u100) ERR-INVALID-PARAMETERS)
    
    ;; Check for ethical concerns with neural complexity
    (asserts! (< complexity-score u85) ERR-ETHICAL-VIOLATION) ;; Prevent high complexity development
    
    (map-set brain-organoids
      { organoid-id: organoid-id }
      (merge organoid {
        development-stage: new-stage,
        neural-complexity-score: complexity-score
      })
    )
    
    (ok true)
  )
)

;; Conduct drug testing on organoid
(define-public (conduct-drug-testing 
    (organoid-id uint)
    (drug-id (string-ascii 50))
    (dosage uint)
    (expected-response uint))
  (let (
    (organoid (unwrap! (map-get? brain-organoids { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
    (project (unwrap! (map-get? research-projects { project-id: (get project-id organoid) }) ERR-PROJECT-NOT-FOUND))
    (current-results (get drug-testing-results organoid))
  )
    (asserts! (is-eq (get creator organoid) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (get ethical-clearance organoid) ERR-ETHICAL-VIOLATION)
    (asserts! (>= (get development-stage organoid) STAGE-EXPERIMENTAL) ERR-PROTOCOL-VIOLATION)
    
    (let (
      (new-result { drug-id: drug-id, response: expected-response })
      (updated-results (unwrap! (as-max-len? (append current-results new-result) u5) ERR-INVALID-PARAMETERS))
    )
      (map-set brain-organoids
        { organoid-id: organoid-id }
        (merge organoid { drug-testing-results: updated-results })
      )
    )
    
    (ok true)
  )
)

;; Submit research data
(define-public (submit-research-data 
    (project-id uint)
    (organoid-id uint)
    (data-type (string-ascii 50))
    (measurement-results (list 10 uint))
    (imaging-data-hash (buff 32))
    (access-level uint))
  (let (
    (project (unwrap! (map-get? research-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    (organoid (unwrap! (map-get? brain-organoids { organoid-id: organoid-id }) ERR-ORGANOID-NOT-FOUND))
    (data-id (+ (var-get total-organoids) u1))
  )
    (asserts! (is-eq (get principal-investigator project) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get project-id organoid) project-id) ERR-INVALID-PARAMETERS)
    (asserts! (<= access-level u3) ERR-INVALID-PARAMETERS)
    
    (map-set research-data
      { data-id: data-id }
      {
        project-id: project-id,
        organoid-id: organoid-id,
        researcher: tx-sender,
        data-type: data-type,
        measurement-results: measurement-results,
        imaging-data-hash: imaging-data-hash,
        electrophysiology-data: none,
        molecular-analysis: none,
        access-level: access-level,
        peer-reviewed: false,
        publication-date: none
      }
    )
    
    (ok data-id)
  )
)

;; Join research collaboration
(define-public (join-collaboration (project-id uint))
  (let (
    (project (unwrap! (map-get? research-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    (current-collaborators (get collaborators project))
  )
    (asserts! (not (is-eq (get principal-investigator project) tx-sender)) ERR-INVALID-PARAMETERS)
    (asserts! (< (len current-collaborators) u10) ERR-INVALID-PARAMETERS)
    
    (map-set research-projects
      { project-id: project-id }
      (merge project {
        collaborators: (unwrap! (as-max-len? (append current-collaborators tx-sender) u10) ERR-INVALID-PARAMETERS)
      })
    )
    
    (update-researcher-collaboration tx-sender)
    (ok true)
  )
)

;; Allocate research funding
(define-public (allocate-funding (project-id uint) (amount uint))
  (let (
    (project (unwrap! (map-get? research-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    (current-funding (get funding-received project))
  )
    (asserts! (> amount u0) ERR-INVALID-PARAMETERS)
    
    (map-set research-projects
      { project-id: project-id }
      (merge project { funding-received: (+ current-funding amount) })
    )
    
    (var-set global-research-fund (+ (var-get global-research-fund) amount))
    (ok true)
  )
)

;; Submit project for ethical review
(define-public (submit-ethical-review 
    (project-id uint)
    (review-committee (list 5 principal))
    (ethical-considerations (list 3 (string-ascii 100))))
  (let (
    (project (unwrap! (map-get? research-projects { project-id: project-id }) ERR-PROJECT-NOT-FOUND))
    (review-id (+ (var-get total-research-projects) u1))
  )
    (asserts! (is-eq (get principal-investigator project) tx-sender) ERR-UNAUTHORIZED)
    (asserts! (is-eq (get status project) STATUS-PROPOSED) ERR-INVALID-PARAMETERS)
    
    (map-set ethical-review-board
      { review-id: review-id }
      {
        project-id: project-id,
        review-committee: review-committee,
        ethical-concerns: ethical-considerations,
        approval-conditions: (list),
        review-date: stacks-block-height,
        decision: ETHICS-PENDING,
        monitoring-requirements: (list),
        next-review-date: (+ stacks-block-height u1000)
      }
    )
    
    ;; Update project status
    (map-set research-projects
      { project-id: project-id }
      (merge project { status: STATUS-UNDER-REVIEW })
    )
    
    (ok review-id)
  )
)

;; read only functions

;; Get research project information
(define-read-only (get-research-project (project-id uint))
  (map-get? research-projects { project-id: project-id })
)

;; Get brain organoid information
(define-read-only (get-brain-organoid (organoid-id uint))
  (map-get? brain-organoids { organoid-id: organoid-id })
)

;; Get researcher profile
(define-read-only (get-researcher-profile (researcher principal))
  (map-get? researcher-profiles { researcher: researcher })
)

;; Get research data
(define-read-only (get-research-data (data-id uint))
  (map-get? research-data { data-id: data-id })
)

;; Get ethical review information
(define-read-only (get-ethical-review (review-id uint))
  (map-get? ethical-review-board { review-id: review-id })
)

;; Get global research statistics
(define-read-only (get-global-research-stats)
  (ok {
    total-projects: (var-get total-research-projects),
    total-organoids: (var-get total-organoids),
    total-researchers: (var-get total-researchers),
    global-funding: (var-get global-research-fund),
    animal-testing-reduction: (var-get animal-testing-reduction-percentage),
    ethical-review-active: (var-get ethical-review-active)
  })
)

;; Check research ethics compliance
(define-read-only (check-ethics-compliance (project-id uint))
  (match (map-get? research-projects { project-id: project-id })
    project
      (ok {
        ethical-approval: (get ethical-approval project),
        compliance-status: (is-eq (get ethical-approval project) ETHICS-APPROVED),
        review-required: (is-eq (get status project) STATUS-UNDER-REVIEW)
      })
    ERR-PROJECT-NOT-FOUND
  )
)

;; private functions

;; Update researcher profile
(define-private (update-researcher-profile (researcher principal))
  (match (map-get? researcher-profiles { researcher: researcher })
    profile
      (map-set researcher-profiles
        { researcher: researcher }
        (merge profile { projects-led: (+ (get projects-led profile) u1) })
      )
    ;; Create new profile if doesn't exist
    (map-set researcher-profiles
      { researcher: researcher }
      {
        name: "",
        institution: "",
        specialization: "",
        projects-led: u1,
        projects-collaborated: u0,
        publications: u0,
        ethical-score: u100,
        certification-level: u1,
        research-areas: (list)
      }
    )
  )
)

;; Update researcher collaboration count
(define-private (update-researcher-collaboration (researcher principal))
  (match (map-get? researcher-profiles { researcher: researcher })
    profile
      (map-set researcher-profiles
        { researcher: researcher }
        (merge profile { projects-collaborated: (+ (get projects-collaborated profile) u1) })
      )
    ;; Create new profile if doesn't exist
    (map-set researcher-profiles
      { researcher: researcher }
      {
        name: "",
        institution: "",
        specialization: "",
        projects-led: u0,
        projects-collaborated: u1,
        publications: u0,
        ethical-score: u100,
        certification-level: u1,
        research-areas: (list)
      }
    )
  )
)

