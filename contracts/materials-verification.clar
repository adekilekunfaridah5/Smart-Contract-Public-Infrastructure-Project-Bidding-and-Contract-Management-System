;; Materials Verification Contract
;; Ensures construction materials meet environmental and safety standards

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-MATERIAL-NOT-FOUND (err u301))
(define-constant ERR-SUPPLIER-NOT-CERTIFIED (err u302))
(define-constant ERR-INVALID-CERTIFICATION (err u303))
(define-constant ERR-EXPIRED-CERTIFICATION (err u304))
(define-constant ERR-INSUFFICIENT-QUANTITY (err u305))
(define-constant ERR-QUALITY-TEST-FAILED (err u306))

;; Data Variables
(define-data-var next-material-id uint u1)
(define-data-var next-supplier-id uint u1)

;; Data Maps
(define-map certified-suppliers
  { supplier-id: uint }
  {
    name: (string-ascii 100),
    address: (string-ascii 200),
    contact: principal,
    certifications: (list 10 (string-ascii 50)),
    environmental-rating: uint,
    safety-rating: uint,
    certification-expiry: uint,
    is-active: bool
  }
)

(define-map material-standards
  { material-type: (string-ascii 50) }
  {
    environmental-requirements: (list 5 (string-ascii 100)),
    safety-requirements: (list 5 (string-ascii 100)),
    quality-standards: (list 5 (string-ascii 100)),
    testing-protocols: (list 3 (string-ascii 100)),
    minimum-rating: uint
  }
)

(define-map material-orders
  { material-id: uint }
  {
    project-id: uint,
    material-type: (string-ascii 50),
    supplier-id: uint,
    quantity: uint,
    unit-price: uint,
    order-date: uint,
    delivery-date: (optional uint),
    status: (string-ascii 20),
    quality-inspector: (optional principal)
  }
)

(define-map material-certifications
  { material-id: uint }
  {
    environmental-cert: (string-ascii 100),
    safety-cert: (string-ascii 100),
    quality-cert: (string-ascii 100),
    test-results: (list 5 uint),
    certification-date: uint,
    inspector: principal,
    approved: bool
  }
)

(define-map project-material-requirements
  { project-id: uint }
  {
    required-materials: (list 20 (string-ascii 50)),
    total-budget: uint,
    spent-amount: uint,
    compliance-status: (string-ascii 20)
  }
)

(define-map quality-inspectors
  { inspector: principal }
  {
    license-number: (string-ascii 50),
    specializations: (list 10 (string-ascii 50)),
    certification-level: uint,
    is-authorized: bool
  }
)

;; Authorization Functions
(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-authorized-inspector)
  (default-to false (get is-authorized (map-get? quality-inspectors { inspector: tx-sender })))
)

(define-private (is-certified-supplier (supplier-id uint))
  (match (map-get? certified-suppliers { supplier-id: supplier-id })
    supplier (and (get is-active supplier) (> (get certification-expiry supplier) block-height))
    false
  )
)

;; Supplier Management Functions
(define-public (register-supplier
  (name (string-ascii 100))
  (address (string-ascii 200))
  (certifications (list 10 (string-ascii 50)))
  (environmental-rating uint)
  (safety-rating uint)
  (certification-expiry uint)
)
  (let ((supplier-id (var-get next-supplier-id)))
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= environmental-rating u1) (<= environmental-rating u5)) ERR-INVALID-CERTIFICATION)
    (asserts! (and (>= safety-rating u1) (<= safety-rating u5)) ERR-INVALID-CERTIFICATION)
    (asserts! (> certification-expiry block-height) ERR-EXPIRED-CERTIFICATION)

    (map-set certified-suppliers
      { supplier-id: supplier-id }
      {
        name: name,
        address: address,
        contact: tx-sender,
        certifications: certifications,
        environmental-rating: environmental-rating,
        safety-rating: safety-rating,
        certification-expiry: certification-expiry,
        is-active: true
      }
    )

    (var-set next-supplier-id (+ supplier-id u1))
    (ok supplier-id)
  )
)

;; Material Standards Management
(define-public (set-material-standards
  (material-type (string-ascii 50))
  (environmental-requirements (list 5 (string-ascii 100)))
  (safety-requirements (list 5 (string-ascii 100)))
  (quality-standards (list 5 (string-ascii 100)))
  (testing-protocols (list 3 (string-ascii 100)))
  (minimum-rating uint)
)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= minimum-rating u1) (<= minimum-rating u5)) ERR-INVALID-CERTIFICATION)

    (map-set material-standards
      { material-type: material-type }
      {
        environmental-requirements: environmental-requirements,
        safety-requirements: safety-requirements,
        quality-standards: quality-standards,
        testing-protocols: testing-protocols,
        minimum-rating: minimum-rating
      }
    )
    (ok true)
  )
)

;; Inspector Authorization
(define-public (authorize-quality-inspector
  (inspector principal)
  (license-number (string-ascii 50))
  (specializations (list 10 (string-ascii 50)))
  (certification-level uint)
)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= certification-level u1) (<= certification-level u5)) ERR-INVALID-CERTIFICATION)

    (map-set quality-inspectors
      { inspector: inspector }
      {
        license-number: license-number,
        specializations: specializations,
        certification-level: certification-level,
        is-authorized: true
      }
    )
    (ok true)
  )
)

;; Material Ordering Functions
(define-public (order-materials
  (project-id uint)
  (material-type (string-ascii 50))
  (supplier-id uint)
  (quantity uint)
  (unit-price uint)
)
  (let ((material-id (var-get next-material-id)))
    (asserts! (is-certified-supplier supplier-id) ERR-SUPPLIER-NOT-CERTIFIED)
    (asserts! (> quantity u0) ERR-INSUFFICIENT-QUANTITY)
    (asserts! (> unit-price u0) ERR-INVALID-CERTIFICATION)

    ;; Verify material standards exist
    (asserts! (is-some (map-get? material-standards { material-type: material-type })) ERR-MATERIAL-NOT-FOUND)

    (map-set material-orders
      { material-id: material-id }
      {
        project-id: project-id,
        material-type: material-type,
        supplier-id: supplier-id,
        quantity: quantity,
        unit-price: unit-price,
        order-date: block-height,
        delivery-date: none,
        status: "ordered",
        quality-inspector: none
      }
    )

    (var-set next-material-id (+ material-id u1))
    (ok material-id)
  )
)

;; Material Delivery and Inspection
(define-public (confirm-material-delivery (material-id uint))
  (let ((order (unwrap! (map-get? material-orders { material-id: material-id }) ERR-MATERIAL-NOT-FOUND)))
    (let ((supplier (unwrap! (map-get? certified-suppliers { supplier-id: (get supplier-id order) }) ERR-SUPPLIER-NOT-CERTIFIED)))
      (asserts! (is-eq tx-sender (get contact supplier)) ERR-NOT-AUTHORIZED)
      (asserts! (is-eq (get status order) "ordered") ERR-INVALID-CERTIFICATION)

      (map-set material-orders
        { material-id: material-id }
        (merge order {
          delivery-date: (some block-height),
          status: "delivered"
        })
      )
      (ok true)
    )
  )
)

(define-public (inspect-materials
  (material-id uint)
  (environmental-cert (string-ascii 100))
  (safety-cert (string-ascii 100))
  (quality-cert (string-ascii 100))
  (test-results (list 5 uint))
)
  (let ((order (unwrap! (map-get? material-orders { material-id: material-id }) ERR-MATERIAL-NOT-FOUND)))
    (asserts! (is-authorized-inspector) ERR-NOT-AUTHORIZED)
    (asserts! (is-eq (get status order) "delivered") ERR-INVALID-CERTIFICATION)

    ;; Get material standards
    (let ((standards (unwrap! (map-get? material-standards { material-type: (get material-type order) }) ERR-MATERIAL-NOT-FOUND)))
      (let ((average-score (/ (fold + test-results u0) (len test-results))))
        (let ((approved (>= average-score (get minimum-rating standards))))

          ;; Record certification
          (map-set material-certifications
            { material-id: material-id }
            {
              environmental-cert: environmental-cert,
              safety-cert: safety-cert,
              quality-cert: quality-cert,
              test-results: test-results,
              certification-date: block-height,
              inspector: tx-sender,
              approved: approved
            }
          )

          ;; Update order status
          (map-set material-orders
            { material-id: material-id }
            (merge order {
              status: (if approved "approved" "rejected"),
              quality-inspector: (some tx-sender)
            })
          )

          (ok approved)
        )
      )
    )
  )
)

;; Project Material Requirements
(define-public (set-project-material-requirements
  (project-id uint)
  (required-materials (list 20 (string-ascii 50)))
  (total-budget uint)
)
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (asserts! (> total-budget u0) ERR-INVALID-CERTIFICATION)

    (map-set project-material-requirements
      { project-id: project-id }
      {
        required-materials: required-materials,
        total-budget: total-budget,
        spent-amount: u0,
        compliance-status: "pending"
      }
    )
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-supplier (supplier-id uint))
  (map-get? certified-suppliers { supplier-id: supplier-id })
)

(define-read-only (get-material-standards (material-type (string-ascii 50)))
  (map-get? material-standards { material-type: material-type })
)

(define-read-only (get-material-order (material-id uint))
  (map-get? material-orders { material-id: material-id })
)

(define-read-only (get-material-certification (material-id uint))
  (map-get? material-certifications { material-id: material-id })
)

(define-read-only (get-project-requirements (project-id uint))
  (map-get? project-material-requirements { project-id: project-id })
)

(define-read-only (is-material-approved (material-id uint))
  (match (map-get? material-certifications { material-id: material-id })
    cert (get approved cert)
    false
  )
)

(define-read-only (get-inspector-info (inspector principal))
  (map-get? quality-inspectors { inspector: inspector })
)
