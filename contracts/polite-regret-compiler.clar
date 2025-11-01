;; Polite Regret Compiler
;; Assembles kind, professional decline messages with adjustable sincerity levels

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-invalid-sincerity (err u201))
(define-constant err-invalid-tone (err u202))
(define-constant err-decline-not-found (err u203))
(define-constant err-invalid-reason (err u204))

;; Sincerity level bounds
(define-constant min-sincerity u1)
(define-constant max-sincerity u10)

;; Tone types
(define-constant tone-formal u1)
(define-constant tone-casual u2)
(define-constant tone-apologetic u3)
(define-constant tone-brief u4)

;; Decline reason categories
(define-constant reason-calendar-conflict u1)
(define-constant reason-prior-commitment u2)
(define-constant reason-focus-time u3)
(define-constant reason-bandwidth u4)
(define-constant reason-health u5)
(define-constant reason-travel u6)
(define-constant reason-family u7)
(define-constant reason-other u8)

;; Data Variables
(define-data-var decline-counter uint u0)
(define-data-var total-declines uint u0)

;; Data Maps
(define-map declines
  { decline-id: uint }
  {
    creator: principal,
    reason-category: uint,
    sincerity-level: uint,
    tone-type: uint,
    created-at: uint,
    is-archived: bool
  }
)

(define-map user-declines
  { user: principal, decline-index: uint }
  { decline-id: uint }
)

(define-map user-decline-count
  { user: principal }
  { count: uint }
)

(define-map decline-templates
  { tone: uint, reason: uint, variant: uint }
  { 
    opening: (string-ascii 150),
    body: (string-ascii 200),
    closing: (string-ascii 100)
  }
)

(define-map sincerity-modifiers
  { level: uint }
  { modifier: (string-ascii 50) }
)

;; Private Functions

(define-private (initialize-templates)
  (begin
    ;; Formal tone templates
    (map-set decline-templates 
      { tone: tone-formal, reason: reason-calendar-conflict, variant: u1 }
      { 
        opening: "Thank you for thinking of me for this meeting.",
        body: "Unfortunately, I have a conflicting commitment during that time that I cannot reschedule. I truly appreciate your understanding.",
        closing: "I hope we can find an alternative time to connect."
      }
    )
    
    (map-set decline-templates 
      { tone: tone-formal, reason: reason-prior-commitment, variant: u1 }
      { 
        opening: "I appreciate the invitation to meet.",
        body: "Regrettably, I have a prior commitment that requires my attention at that time. I value the opportunity to collaborate.",
        closing: "Please let me know if there are other times that work."
      }
    )
    
    ;; Casual tone templates
    (map-set decline-templates 
      { tone: tone-casual, reason: reason-calendar-conflict, variant: u1 }
      { 
        opening: "Thanks for reaching out!",
        body: "I've got something else on my calendar at that time that I can't move. Would love to catch up though!",
        closing: "Let me know if another time works for you."
      }
    )
    
    (map-set decline-templates 
      { tone: tone-casual, reason: reason-bandwidth, variant: u1 }
      { 
        opening: "Hey, thanks for thinking of me!",
        body: "I'm pretty swamped right now and want to make sure I can give this proper attention. Don't want to overcommit.",
        closing: "Maybe we can sync up in a week or two?"
      }
    )
    
    ;; Apologetic tone templates
    (map-set decline-templates 
      { tone: tone-apologetic, reason: reason-calendar-conflict, variant: u1 }
      { 
        opening: "I'm so sorry, but I won't be able to make it.",
        body: "I have an unmovable conflict at that exact time. I really wish I could be there. I apologize for any inconvenience.",
        closing: "I hope you understand, and I'd love to reschedule."
      }
    )
    
    (map-set decline-templates 
      { tone: tone-apologetic, reason: reason-health, variant: u1 }
      { 
        opening: "I sincerely apologize for the late notice.",
        body: "I'm dealing with a health matter that needs my immediate attention. I'm truly sorry for any disruption this causes.",
        closing: "Thank you so much for your understanding."
      }
    )
    
    ;; Brief tone templates
    (map-set decline-templates 
      { tone: tone-brief, reason: reason-calendar-conflict, variant: u1 }
      { 
        opening: "Thanks for the invite.",
        body: "I have a conflict at that time.",
        closing: "Let me know other options."
      }
    )
    
    (map-set decline-templates 
      { tone: tone-brief, reason: reason-focus-time, variant: u1 }
      { 
        opening: "Appreciate you reaching out.",
        body: "I've blocked that time for focus work.",
        closing: "Can we find another slot?"
      }
    )
    
    true
  )
)

(define-private (initialize-sincerity-modifiers)
  (begin
    (map-set sincerity-modifiers { level: u1 } { modifier: "" })
    (map-set sincerity-modifiers { level: u2 } { modifier: "quite" })
    (map-set sincerity-modifiers { level: u3 } { modifier: "very" })
    (map-set sincerity-modifiers { level: u4 } { modifier: "truly" })
    (map-set sincerity-modifiers { level: u5 } { modifier: "genuinely" })
    (map-set sincerity-modifiers { level: u6 } { modifier: "sincerely" })
    (map-set sincerity-modifiers { level: u7 } { modifier: "deeply" })
    (map-set sincerity-modifiers { level: u8 } { modifier: "profoundly" })
    (map-set sincerity-modifiers { level: u9 } { modifier: "tremendously" })
    (map-set sincerity-modifiers { level: u10 } { modifier: "extraordinarily" })
    true
  )
)

(define-private (validate-sincerity (level uint))
  (and (>= level min-sincerity) (<= level max-sincerity))
)

(define-private (validate-tone (tone uint))
  (or 
    (is-eq tone tone-formal)
    (is-eq tone tone-casual)
    (is-eq tone tone-apologetic)
    (is-eq tone tone-brief)
  )
)

;; Public Functions

(define-public (generate-decline (reason uint) (sincerity uint) (tone uint) (variant uint))
  (let
    (
      (decline-id (+ (var-get decline-counter) u1))
      (user-count (default-to { count: u0 } (map-get? user-decline-count { user: tx-sender })))
      (template (map-get? decline-templates { tone: tone, reason: reason, variant: variant }))
    )
    (asserts! (validate-sincerity sincerity) err-invalid-sincerity)
    (asserts! (validate-tone tone) err-invalid-tone)
    (asserts! (is-some template) err-invalid-reason)
    
    (map-set declines
      { decline-id: decline-id }
      {
        creator: tx-sender,
        reason-category: reason,
        sincerity-level: sincerity,
        tone-type: tone,
        created-at: stacks-block-height,
        is-archived: false
      }
    )
    
    (map-set user-declines
      { user: tx-sender, decline-index: (get count user-count) }
      { decline-id: decline-id }
    )
    
    (map-set user-decline-count
      { user: tx-sender }
      { count: (+ (get count user-count) u1) }
    )
    
    (var-set decline-counter decline-id)
    (var-set total-declines (+ (var-get total-declines) u1))
    (ok decline-id)
  )
)

(define-public (archive-decline (decline-id uint))
  (let
    (
      (decline-data (unwrap! (map-get? declines { decline-id: decline-id }) err-decline-not-found))
    )
    (asserts! (is-eq (get creator decline-data) tx-sender) err-owner-only)
    (map-set declines
      { decline-id: decline-id }
      (merge decline-data { is-archived: true })
    )
    (ok true)
  )
)

;; Read-only Functions

(define-read-only (get-decline (decline-id uint))
  (ok (map-get? declines { decline-id: decline-id }))
)

(define-read-only (get-template (tone uint) (reason uint) (variant uint))
  (ok (map-get? decline-templates { tone: tone, reason: reason, variant: variant }))
)

(define-read-only (get-sincerity-modifier (level uint))
  (ok (map-get? sincerity-modifiers { level: level }))
)

(define-read-only (get-user-decline-count (user principal))
  (ok (default-to { count: u0 } (map-get? user-decline-count { user: user })))
)

(define-read-only (get-user-decline-by-index (user principal) (index uint))
  (ok (map-get? user-declines { user: user, decline-index: index }))
)

(define-read-only (get-total-declines)
  (ok (var-get total-declines))
)

;; Initialize the contract
(initialize-templates)
(initialize-sincerity-modifiers)

;; title: polite-regret-compiler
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

