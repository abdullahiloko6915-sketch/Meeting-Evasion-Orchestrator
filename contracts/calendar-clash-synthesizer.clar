;; Calendar Clash Synthesizer
;; Generates believable overlapping calendar events with realistic titles

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-event (err u101))
(define-constant err-event-not-found (err u102))
(define-constant err-invalid-duration (err u103))
(define-constant err-invalid-timestamp (err u104))
(define-constant err-event-exists (err u105))

;; Data Variables
(define-data-var event-counter uint u0)
(define-data-var total-conflicts uint u0)

;; Event categories
(define-constant category-client-meeting u1)
(define-constant category-team-standup u2)
(define-constant category-doctor-appointment u3)
(define-constant category-deep-work u4)
(define-constant category-training-session u5)
(define-constant category-one-on-one u6)
(define-constant category-quarterly-review u7)
(define-constant category-emergency-call u8)

;; Data Maps
(define-map events
  { event-id: uint }
  {
    creator: principal,
    title: (string-ascii 100),
    start-time: uint,
    end-time: uint,
    duration: uint,
    category: uint,
    is-active: bool,
    created-at: uint
  }
)

(define-map user-events
  { user: principal, event-index: uint }
  { event-id: uint }
)

(define-map user-event-count
  { user: principal }
  { count: uint }
)

(define-map event-titles
  { category: uint, variant: uint }
  { title: (string-ascii 100) }
)

;; Private Functions

(define-private (initialize-event-titles)
  (begin
    ;; Client Meeting variants
    (map-set event-titles { category: category-client-meeting, variant: u1 } { title: "Strategic Planning with Key Stakeholder" })
    (map-set event-titles { category: category-client-meeting, variant: u2 } { title: "Quarterly Business Review Session" })
    (map-set event-titles { category: category-client-meeting, variant: u3 } { title: "Executive Briefing Call" })
    
    ;; Team Standup variants
    (map-set event-titles { category: category-team-standup, variant: u1 } { title: "Daily Team Sync" })
    (map-set event-titles { category: category-team-standup, variant: u2 } { title: "Sprint Planning Meeting" })
    (map-set event-titles { category: category-team-standup, variant: u3 } { title: "Cross-functional Alignment" })
    
    ;; Doctor Appointment variants
    (map-set event-titles { category: category-doctor-appointment, variant: u1 } { title: "Medical Consultation" })
    (map-set event-titles { category: category-doctor-appointment, variant: u2 } { title: "Preventive Health Checkup" })
    
    ;; Deep Work variants
    (map-set event-titles { category: category-deep-work, variant: u1 } { title: "Focus Time: Critical Deliverable" })
    (map-set event-titles { category: category-deep-work, variant: u2 } { title: "Analysis & Documentation Block" })
    
    ;; Training Session variants
    (map-set event-titles { category: category-training-session, variant: u1 } { title: "Professional Development Workshop" })
    (map-set event-titles { category: category-training-session, variant: u2 } { title: "Mandatory Compliance Training" })
    
    ;; One-on-One variants
    (map-set event-titles { category: category-one-on-one, variant: u1 } { title: "1:1 with Manager" })
    (map-set event-titles { category: category-one-on-one, variant: u2 } { title: "Mentorship Session" })
    
    ;; Quarterly Review variants
    (map-set event-titles { category: category-quarterly-review, variant: u1 } { title: "Q4 Performance Review" })
    (map-set event-titles { category: category-quarterly-review, variant: u2 } { title: "Goal Setting Workshop" })
    
    ;; Emergency Call variants
    (map-set event-titles { category: category-emergency-call, variant: u1 } { title: "Urgent Issue Resolution" })
    (map-set event-titles { category: category-emergency-call, variant: u2 } { title: "Critical System Review" })
    
    true
  )
)

(define-private (calculate-end-time (start uint) (duration uint))
  (+ start duration)
)

(define-private (check-time-overlap (start1 uint) (end1 uint) (start2 uint) (end2 uint))
  (or 
    (and (>= start1 start2) (< start1 end2))
    (and (>= start2 start1) (< start2 end1))
  )
)

;; Public Functions

(define-public (create-event (start-time uint) (duration uint) (category uint) (variant uint))
  (let
    (
      (event-id (+ (var-get event-counter) u1))
      (end-time (calculate-end-time start-time duration))
      (title-data (map-get? event-titles { category: category, variant: variant }))
      (user-count (default-to { count: u0 } (map-get? user-event-count { user: tx-sender })))
    )
    (asserts! (> duration u0) err-invalid-duration)
    (asserts! (> start-time u0) err-invalid-timestamp)
    (asserts! (is-some title-data) err-invalid-event)
    
    (map-set events
      { event-id: event-id }
      {
        creator: tx-sender,
        title: (get title (unwrap-panic title-data)),
        start-time: start-time,
        end-time: end-time,
        duration: duration,
        category: category,
        is-active: true,
        created-at: stacks-block-height
      }
    )
    
    (map-set user-events
      { user: tx-sender, event-index: (get count user-count) }
      { event-id: event-id }
    )
    
    (map-set user-event-count
      { user: tx-sender }
      { count: (+ (get count user-count) u1) }
    )
    
    (var-set event-counter event-id)
    (ok event-id)
  )
)

(define-public (deactivate-event (event-id uint))
  (let
    (
      (event-data (unwrap! (map-get? events { event-id: event-id }) err-event-not-found))
    )
    (asserts! (is-eq (get creator event-data) tx-sender) err-owner-only)
    (map-set events
      { event-id: event-id }
      (merge event-data { is-active: false })
    )
    (ok true)
  )
)

(define-public (check-conflict (start-time uint) (duration uint) (check-event-id uint))
  (let
    (
      (end-time (calculate-end-time start-time duration))
      (event-data (unwrap! (map-get? events { event-id: check-event-id }) err-event-not-found))
    )
    (ok (check-time-overlap 
      start-time 
      end-time 
      (get start-time event-data) 
      (get end-time event-data)
    ))
  )
)

;; Read-only Functions

(define-read-only (get-event (event-id uint))
  (ok (map-get? events { event-id: event-id }))
)

(define-read-only (get-user-event-count (user principal))
  (ok (default-to { count: u0 } (map-get? user-event-count { user: user })))
)

(define-read-only (get-user-event-by-index (user principal) (index uint))
  (ok (map-get? user-events { user: user, event-index: index }))
)

(define-read-only (get-event-title (category uint) (variant uint))
  (ok (map-get? event-titles { category: category, variant: variant }))
)

(define-read-only (get-total-events)
  (ok (var-get event-counter))
)

(define-read-only (get-total-conflicts)
  (ok (var-get total-conflicts))
)

;; Initialize the contract
(initialize-event-titles)

;; title: calendar-clash-synthesizer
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

