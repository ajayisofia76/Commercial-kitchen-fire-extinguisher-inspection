;; Fire Extinguisher Inspection Coordinator Contract
;; Conduct monthly inspections, schedule annual service, document maintenance,
;; verify placement, and ensure fire protection readiness

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-overdue-inspection (err u105))
(define-constant err-not-operational (err u106))

;; Inspection intervals (in blocks, ~10 minutes per block)
(define-constant monthly-interval u4320)  ;; ~30 days
(define-constant annual-interval u52560)  ;; ~365 days

;; Data Variables
(define-data-var extinguisher-counter uint u0)
(define-data-var inspection-counter uint u0)
(define-data-var service-counter uint u0)
(define-data-var deficiency-counter uint u0)

;; Authorization map
(define-map authorized-inspectors principal bool)
(define-map authorized-service-providers principal bool)

;; Extinguisher registry
(define-map fire-extinguishers
  uint
  {
    extinguisher-id: (string-ascii 50),
    location: (string-ascii 100),
    extinguisher-type: (string-ascii 30),
    capacity: (string-ascii 20),
    installation-date: uint,
    last-inspection-date: uint,
    last-service-date: uint,
    next-inspection-due: uint,
    next-service-due: uint,
    status: (string-ascii 20),
    registered-by: principal,
    registered-at: uint
  }
)

;; Monthly inspection records
(define-map monthly-inspections
  uint
  {
    extinguisher-key: uint,
    inspection-date: uint,
    inspector: principal,
    location-verified: bool,
    access-clear: bool,
    instructions-legible: bool,
    seal-intact: bool,
    pressure-adequate: bool,
    damage-present: bool,
    tag-current: bool,
    passed: bool,
    notes: (string-ascii 200)
  }
)

;; Annual service records
(define-map annual-services
  uint
  {
    extinguisher-key: uint,
    service-date: uint,
    service-provider: principal,
    internal-exam: bool,
    pressure-test: bool,
    recharged: bool,
    parts-replaced: (string-ascii 200),
    next-service-date: uint,
    service-notes: (string-ascii 300)
  }
)

;; Deficiency tracking
(define-map deficiencies
  uint
  {
    extinguisher-key: uint,
    reported-date: uint,
    reported-by: principal,
    issue-type: (string-ascii 50),
    description: (string-ascii 300),
    severity: (string-ascii 20),
    resolved: bool,
    resolved-date: uint,
    resolution-notes: (string-ascii 200)
  }
)

;; Compliance tracking
(define-map compliance-status
  uint
  {
    monthly-compliant: bool,
    annual-compliant: bool,
    operational: bool,
    open-deficiencies: uint,
    total-inspections: uint,
    total-services: uint
  }
)

;; Authorization Functions
(define-public (add-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-inspectors inspector true))
  )
)

(define-public (remove-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-inspectors inspector false))
  )
)

(define-public (add-service-provider (provider principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-service-providers provider true))
  )
)

(define-public (remove-service-provider (provider principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-service-providers provider false))
  )
)

(define-read-only (is-inspector (person principal))
  (default-to false (map-get? authorized-inspectors person))
)

(define-read-only (is-service-provider (person principal))
  (default-to false (map-get? authorized-service-providers person))
)

;; Extinguisher Registration
(define-public (register-extinguisher
  (extinguisher-id (string-ascii 50))
  (location (string-ascii 100))
  (extinguisher-type (string-ascii 30))
  (capacity (string-ascii 20))
  (installation-date uint))
  (let
    (
      (ext-key (+ (var-get extinguisher-counter) u1))
      (next-inspection (+ block-height monthly-interval))
      (next-service (+ block-height annual-interval))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-inspector tx-sender)) err-not-authorized)
    (map-set fire-extinguishers ext-key {
      extinguisher-id: extinguisher-id,
      location: location,
      extinguisher-type: extinguisher-type,
      capacity: capacity,
      installation-date: installation-date,
      last-inspection-date: block-height,
      last-service-date: block-height,
      next-inspection-due: next-inspection,
      next-service-due: next-service,
      status: "operational",
      registered-by: tx-sender,
      registered-at: block-height
    })
    (map-set compliance-status ext-key {
      monthly-compliant: true,
      annual-compliant: true,
      operational: true,
      open-deficiencies: u0,
      total-inspections: u0,
      total-services: u0
    })
    (var-set extinguisher-counter ext-key)
    (ok ext-key)
  )
)

;; Monthly Inspection
(define-public (conduct-monthly-inspection
  (ext-key uint)
  (location-verified bool)
  (access-clear bool)
  (instructions-legible bool)
  (seal-intact bool)
  (pressure-adequate bool)
  (damage-present bool)
  (tag-current bool)
  (notes (string-ascii 200)))
  (let
    (
      (extinguisher (unwrap! (map-get? fire-extinguishers ext-key) err-not-found))
      (compliance (unwrap! (map-get? compliance-status ext-key) err-not-found))
      (inspection-id (+ (var-get inspection-counter) u1))
      (passed (and location-verified
                   (and access-clear
                   (and instructions-legible
                   (and seal-intact
                   (and pressure-adequate
                   (and (not damage-present) tag-current)))))))
      (next-inspection (+ block-height monthly-interval))
    )
    (asserts! (is-inspector tx-sender) err-not-authorized)
    (map-set monthly-inspections inspection-id {
      extinguisher-key: ext-key,
      inspection-date: block-height,
      inspector: tx-sender,
      location-verified: location-verified,
      access-clear: access-clear,
      instructions-legible: instructions-legible,
      seal-intact: seal-intact,
      pressure-adequate: pressure-adequate,
      damage-present: damage-present,
      tag-current: tag-current,
      passed: passed,
      notes: notes
    })
    (map-set fire-extinguishers ext-key
      (merge extinguisher {
        last-inspection-date: block-height,
        next-inspection-due: next-inspection
      })
    )
    (map-set compliance-status ext-key
      (merge compliance {
        monthly-compliant: passed,
        total-inspections: (+ (get total-inspections compliance) u1)
      })
    )
    (var-set inspection-counter inspection-id)
    (ok inspection-id)
  )
)

;; Schedule Annual Service
(define-public (schedule-annual-service
  (ext-key uint)
  (scheduled-date uint))
  (let
    (
      (extinguisher (unwrap! (map-get? fire-extinguishers ext-key) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-inspector tx-sender)) err-not-authorized)
    (ok true)
  )
)

;; Complete Annual Service
(define-public (complete-annual-service
  (ext-key uint)
  (internal-exam bool)
  (pressure-test bool)
  (recharged bool)
  (parts-replaced (string-ascii 200))
  (service-notes (string-ascii 300)))
  (let
    (
      (extinguisher (unwrap! (map-get? fire-extinguishers ext-key) err-not-found))
      (compliance (unwrap! (map-get? compliance-status ext-key) err-not-found))
      (service-id (+ (var-get service-counter) u1))
      (next-service (+ block-height annual-interval))
    )
    (asserts! (is-service-provider tx-sender) err-not-authorized)
    (map-set annual-services service-id {
      extinguisher-key: ext-key,
      service-date: block-height,
      service-provider: tx-sender,
      internal-exam: internal-exam,
      pressure-test: pressure-test,
      recharged: recharged,
      parts-replaced: parts-replaced,
      next-service-date: next-service,
      service-notes: service-notes
    })
    (map-set fire-extinguishers ext-key
      (merge extinguisher {
        last-service-date: block-height,
        next-service-due: next-service,
        status: "operational"
      })
    )
    (map-set compliance-status ext-key
      (merge compliance {
        annual-compliant: true,
        operational: true,
        total-services: (+ (get total-services compliance) u1)
      })
    )
    (var-set service-counter service-id)
    (ok service-id)
  )
)

;; Report Deficiency
(define-public (report-deficiency
  (ext-key uint)
  (issue-type (string-ascii 50))
  (description (string-ascii 300))
  (severity (string-ascii 20)))
  (let
    (
      (extinguisher (unwrap! (map-get? fire-extinguishers ext-key) err-not-found))
      (compliance (unwrap! (map-get? compliance-status ext-key) err-not-found))
      (deficiency-id (+ (var-get deficiency-counter) u1))
    )
    (asserts! (is-inspector tx-sender) err-not-authorized)
    (map-set deficiencies deficiency-id {
      extinguisher-key: ext-key,
      reported-date: block-height,
      reported-by: tx-sender,
      issue-type: issue-type,
      description: description,
      severity: severity,
      resolved: false,
      resolved-date: u0,
      resolution-notes: ""
    })
    (map-set fire-extinguishers ext-key
      (merge extinguisher { status: "deficient" })
    )
    (map-set compliance-status ext-key
      (merge compliance {
        operational: false,
        open-deficiencies: (+ (get open-deficiencies compliance) u1)
      })
    )
    (var-set deficiency-counter deficiency-id)
    (ok deficiency-id)
  )
)

;; Resolve Deficiency
(define-public (resolve-deficiency
  (deficiency-id uint)
  (resolution-notes (string-ascii 200)))
  (let
    (
      (deficiency (unwrap! (map-get? deficiencies deficiency-id) err-not-found))
      (ext-key (get extinguisher-key deficiency))
      (extinguisher (unwrap! (map-get? fire-extinguishers ext-key) err-not-found))
      (compliance (unwrap! (map-get? compliance-status ext-key) err-not-found))
    )
    (asserts! (or (is-service-provider tx-sender) (is-inspector tx-sender)) err-not-authorized)
    (map-set deficiencies deficiency-id
      (merge deficiency {
        resolved: true,
        resolved-date: block-height,
        resolution-notes: resolution-notes
      })
    )
    (map-set fire-extinguishers ext-key
      (merge extinguisher { status: "operational" })
    )
    (map-set compliance-status ext-key
      (merge compliance {
        operational: true,
        open-deficiencies: (if (> (get open-deficiencies compliance) u0)
                              (- (get open-deficiencies compliance) u1)
                              u0)
      })
    )
    (ok true)
  )
)

;; Update Extinguisher Status
(define-public (update-extinguisher-status
  (ext-key uint)
  (new-status (string-ascii 20)))
  (let
    (
      (extinguisher (unwrap! (map-get? fire-extinguishers ext-key) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-inspector tx-sender)) err-not-authorized)
    (map-set fire-extinguishers ext-key
      (merge extinguisher { status: new-status })
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-extinguisher-details (ext-key uint))
  (map-get? fire-extinguishers ext-key)
)

(define-read-only (get-inspection-record (inspection-id uint))
  (map-get? monthly-inspections inspection-id)
)

(define-read-only (get-service-record (service-id uint))
  (map-get? annual-services service-id)
)

(define-read-only (get-compliance-status (ext-key uint))
  (map-get? compliance-status ext-key)
)

(define-read-only (get-deficiency (deficiency-id uint))
  (map-get? deficiencies deficiency-id)
)

(define-read-only (get-extinguisher-counter)
  (ok (var-get extinguisher-counter))
)

(define-read-only (get-inspection-counter)
  (ok (var-get inspection-counter))
)

(define-read-only (get-service-counter)
  (ok (var-get service-counter))
)

(define-read-only (is-inspection-overdue (ext-key uint))
  (match (map-get? fire-extinguishers ext-key)
    extinguisher (ok (> block-height (get next-inspection-due extinguisher)))
    (ok false)
  )
)

(define-read-only (is-service-overdue (ext-key uint))
  (match (map-get? fire-extinguishers ext-key)
    extinguisher (ok (> block-height (get next-service-due extinguisher)))
    (ok false)
  )
)

;; Initialize contract owner as authorized
(map-set authorized-inspectors contract-owner true)
(map-set authorized-service-providers contract-owner true)


;; title: extinguisher-inspection-coordinator
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

