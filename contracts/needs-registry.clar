;; needs-registry.clar
;; A smart contract for managing disaster relief needs and coordination

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-AREA-NOT-FOUND (err u101))
(define-constant ERR-AREA-ALREADY-EXISTS (err u102))
(define-constant ERR-INVALID-STATUS (err u103))
(define-constant ERR-NEED-NOT-FOUND (err u104))
(define-constant ERR-ORG-NOT-FOUND (err u105))
(define-constant ERR-ORG-ALREADY-EXISTS (err u106))
(define-constant ERR-INVALID-PRIORITY (err u107))
(define-constant ERR-INVALID-QUANTITY (err u108))
(define-constant ERR-NEED-ALREADY-FULFILLED (err u109))
(define-constant ERR-ALLOCATION-FAILED (err u110))

;; Status constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-STABILIZED u2)
(define-constant STATUS-RESOLVED u3)

;; Priority levels
(define-constant PRIORITY-CRITICAL u3)
(define-constant PRIORITY-HIGH u2)
(define-constant PRIORITY-MEDIUM u1)

;; Data Variables
(define-data-var area-nonce uint u0)
(define-data-var need-nonce uint u0)
(define-data-var org-nonce uint u0)
(define-data-var allocation-nonce uint u0)

;; Data Maps
(define-map disaster-areas
  { area-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 200),
    severity: uint,
    status: uint,
    registered-by: principal,
    registered-at: uint,
    updated-at: uint,
    priority: uint
  }
)

(define-map resource-needs
  { need-id: uint }
  {
    area-id: uint,
    resource-type: (string-ascii 100),
    quantity-needed: uint,
    quantity-fulfilled: uint,
    urgency: uint,
    description: (string-ascii 500),
    is-fulfilled: bool,
    created-by: principal,
    created-at: uint
  }
)

(define-map relief-organizations
  { org-id: uint }
  {
    name: (string-ascii 100),
    contact: (string-ascii 200),
    registered-by: principal,
    is-active: bool,
    registered-at: uint,
    areas-served: uint
  }
)

(define-map resource-allocations
  { allocation-id: uint }
  {
    need-id: uint,
    org-id: uint,
    quantity-allocated: uint,
    allocated-by: principal,
    allocated-at: uint,
    status: (string-ascii 50)
  }
)

(define-map coordinators
  { coordinator: principal }
  { is-coordinator: bool }
)

(define-map area-needs-count
  { area-id: uint }
  { count: uint }
)

;; Authorization helpers
(define-private (is-coordinator (account principal))
  (default-to false (get is-coordinator (map-get? coordinators { coordinator: account })))
)

(define-private (is-contract-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

;; Public Functions

;; Register a new disaster-affected area
(define-public (register-disaster-area (name (string-ascii 100)) (location (string-ascii 200)) (severity uint) (priority uint))
  (let
    (
      (new-area-id (+ (var-get area-nonce) u1))
    )
    (asserts! (or (is-coordinator tx-sender) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? disaster-areas { area-id: new-area-id })) ERR-AREA-ALREADY-EXISTS)
    (asserts! (and (>= priority u1) (<= priority u3)) ERR-INVALID-PRIORITY)
    
    (map-set disaster-areas
      { area-id: new-area-id }
      {
        name: name,
        location: location,
        severity: severity,
        status: STATUS-ACTIVE,
        registered-by: tx-sender,
        registered-at: stacks-block-height,
        updated-at: stacks-block-height,
        priority: priority
      }
    )
    (var-set area-nonce new-area-id)
    (ok new-area-id)
  )
)

;; Update the status of a disaster area
(define-public (update-area-status (area-id uint) (new-status uint))
  (let
    (
      (area (unwrap! (map-get? disaster-areas { area-id: area-id }) ERR-AREA-NOT-FOUND))
    )
    (asserts! (or (is-coordinator tx-sender) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= new-status u1) (<= new-status u3)) ERR-INVALID-STATUS)
    
    (map-set disaster-areas
      { area-id: area-id }
      (merge area { status: new-status, updated-at: stacks-block-height })
    )
    (ok true)
  )
)

;; Add a resource need for a disaster area
(define-public (add-resource-need (area-id uint) (resource-type (string-ascii 100)) (quantity uint) (urgency uint) (description (string-ascii 500)))
  (let
    (
      (new-need-id (+ (var-get need-nonce) u1))
      (area (unwrap! (map-get? disaster-areas { area-id: area-id }) ERR-AREA-NOT-FOUND))
      (current-count (default-to u0 (get count (map-get? area-needs-count { area-id: area-id }))))
    )
    (asserts! (or (is-coordinator tx-sender) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (> quantity u0) ERR-INVALID-QUANTITY)
    (asserts! (and (>= urgency u1) (<= urgency u3)) ERR-INVALID-PRIORITY)
    
    (map-set resource-needs
      { need-id: new-need-id }
      {
        area-id: area-id,
        resource-type: resource-type,
        quantity-needed: quantity,
        quantity-fulfilled: u0,
        urgency: urgency,
        description: description,
        is-fulfilled: false,
        created-by: tx-sender,
        created-at: stacks-block-height
      }
    )
    
    (map-set area-needs-count
      { area-id: area-id }
      { count: (+ current-count u1) }
    )
    
    (var-set need-nonce new-need-id)
    (ok new-need-id)
  )
)

;; Mark a resource need as fulfilled
(define-public (fulfill-resource-need (need-id uint))
  (let
    (
      (need (unwrap! (map-get? resource-needs { need-id: need-id }) ERR-NEED-NOT-FOUND))
    )
    (asserts! (or (is-coordinator tx-sender) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-fulfilled need)) ERR-NEED-ALREADY-FULFILLED)
    
    (map-set resource-needs
      { need-id: need-id }
      (merge need { 
        is-fulfilled: true,
        quantity-fulfilled: (get quantity-needed need)
      })
    )
    (ok true)
  )
)

;; Register a relief organization
(define-public (register-relief-organization (name (string-ascii 100)) (contact (string-ascii 200)))
  (let
    (
      (new-org-id (+ (var-get org-nonce) u1))
    )
    (map-set relief-organizations
      { org-id: new-org-id }
      {
        name: name,
        contact: contact,
        registered-by: tx-sender,
        is-active: true,
        registered-at: stacks-block-height,
        areas-served: u0
      }
    )
    (var-set org-nonce new-org-id)
    (ok new-org-id)
  )
)

;; Allocate resources to a need
(define-public (allocate-resources (need-id uint) (org-id uint) (quantity uint))
  (let
    (
      (need (unwrap! (map-get? resource-needs { need-id: need-id }) ERR-NEED-NOT-FOUND))
      (org (unwrap! (map-get? relief-organizations { org-id: org-id }) ERR-ORG-NOT-FOUND))
      (new-allocation-id (+ (var-get allocation-nonce) u1))
      (new-fulfilled-quantity (+ (get quantity-fulfilled need) quantity))
    )
    (asserts! (or (is-coordinator tx-sender) (is-contract-owner)) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active org) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-fulfilled need)) ERR-NEED-ALREADY-FULFILLED)
    (asserts! (<= new-fulfilled-quantity (get quantity-needed need)) ERR-ALLOCATION-FAILED)
    
    (map-set resource-allocations
      { allocation-id: new-allocation-id }
      {
        need-id: need-id,
        org-id: org-id,
        quantity-allocated: quantity,
        allocated-by: tx-sender,
        allocated-at: stacks-block-height,
        status: "allocated"
      }
    )
    
    (map-set resource-needs
      { need-id: need-id }
      (merge need { 
        quantity-fulfilled: new-fulfilled-quantity,
        is-fulfilled: (is-eq new-fulfilled-quantity (get quantity-needed need))
      })
    )
    
    (map-set relief-organizations
      { org-id: org-id }
      (merge org { areas-served: (+ (get areas-served org) u1) })
    )
    
    (var-set allocation-nonce new-allocation-id)
    (ok new-allocation-id)
  )
)

;; Add a coordinator
(define-public (add-coordinator (new-coordinator principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set coordinators
      { coordinator: new-coordinator }
      { is-coordinator: true }
    )
    (ok true)
  )
)

;; Remove a coordinator
(define-public (remove-coordinator (coordinator-to-remove principal))
  (begin
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set coordinators
      { coordinator: coordinator-to-remove }
      { is-coordinator: false }
    )
    (ok true)
  )
)

;; Update organization status
(define-public (update-organization-status (org-id uint) (is-active bool))
  (let
    (
      (org (unwrap! (map-get? relief-organizations { org-id: org-id }) ERR-ORG-NOT-FOUND))
    )
    (asserts! (is-contract-owner) ERR-NOT-AUTHORIZED)
    (map-set relief-organizations
      { org-id: org-id }
      (merge org { is-active: is-active })
    )
    (ok true)
  )
)

;; Read-Only Functions

;; Get disaster area information
(define-read-only (get-disaster-area (area-id uint))
  (ok (map-get? disaster-areas { area-id: area-id }))
)

;; Get resource need information
(define-read-only (get-resource-need (need-id uint))
  (ok (map-get? resource-needs { need-id: need-id }))
)

;; Get organization information
(define-read-only (get-organization-info (org-id uint))
  (ok (map-get? relief-organizations { org-id: org-id }))
)

;; Get area priority
(define-read-only (get-area-priority (area-id uint))
  (ok (get priority (map-get? disaster-areas { area-id: area-id })))
)

;; Get needs count for an area
(define-read-only (get-area-needs-count (area-id uint))
  (ok (get count (map-get? area-needs-count { area-id: area-id })))
)

;; Get allocation information
(define-read-only (get-allocation (allocation-id uint))
  (ok (map-get? resource-allocations { allocation-id: allocation-id }))
)

;; Check if address is coordinator
(define-read-only (check-coordinator (account principal))
  (ok (is-coordinator account))
)

;; Get total areas registered
(define-read-only (get-total-areas)
  (ok (var-get area-nonce))
)

;; Get total needs registered
(define-read-only (get-total-needs)
  (ok (var-get need-nonce))
)

;; Get total organizations registered
(define-read-only (get-total-organizations)
  (ok (var-get org-nonce))
)

;; Get total allocations made
(define-read-only (get-total-allocations)
  (ok (var-get allocation-nonce))
)

