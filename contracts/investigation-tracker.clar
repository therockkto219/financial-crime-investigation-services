;; Financial Crime Investigation Tracker
;; Forensic platform for fraud detection and case management

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))

(define-map investigations
    { case-id: uint }
    {
        investigator: principal,
        case-type: (string-ascii 50),
        status: (string-ascii 20),
        priority: uint,
        opened-at: uint,
        closed-at: uint
    }
)

(define-map transaction-traces
    { case-id: uint, trace-id: uint }
    {
        account-id: (string-ascii 100),
        amount: uint,
        timestamp: uint,
        flagged: bool,
        notes: (string-ascii 200)
    }
)

(define-map fraud-indicators
    { case-id: uint, indicator-id: uint }
    {
        indicator-type: (string-ascii 50),
        severity: uint,
        description: (string-ascii 200),
        verified: bool
    }
)

(define-map evidence-records
    { case-id: uint, evidence-id: uint }
    {
        evidence-type: (string-ascii 50),
        hash: (string-ascii 64),
        collected-by: principal,
        collected-at: uint,
        chain-of-custody: (string-ascii 200)
    }
)

(define-data-var next-case-id uint u1)

(define-read-only (get-investigation (case-id uint))
    (map-get? investigations { case-id: case-id })
)

(define-read-only (get-transaction-trace (case-id uint) (trace-id uint))
    (map-get? transaction-traces { case-id: case-id, trace-id: trace-id })
)

(define-read-only (get-fraud-indicator (case-id uint) (indicator-id uint))
    (map-get? fraud-indicators { case-id: case-id, indicator-id: indicator-id })
)

(define-read-only (get-evidence (case-id uint) (evidence-id uint))
    (map-get? evidence-records { case-id: case-id, evidence-id: evidence-id })
)

(define-public (open-investigation (case-type (string-ascii 50)) (priority uint))
    (let
        (
            (case-id (var-get next-case-id))
        )
        (map-set investigations
            { case-id: case-id }
            {
                investigator: tx-sender,
                case-type: case-type,
                status: "open",
                priority: priority,
                opened-at: burn-block-height,
                closed-at: u0
            }
        )
        (var-set next-case-id (+ case-id u1))
        (ok case-id)
    )
)

(define-public (add-transaction-trace (case-id uint) (trace-id uint) (account-id (string-ascii 100)) (amount uint) (timestamp uint) (notes (string-ascii 200)))
    (let
        (
            (investigation (unwrap! (map-get? investigations { case-id: case-id }) err-not-found))
        )
        (asserts! (is-eq (get investigator investigation) tx-sender) err-unauthorized)
        (ok (map-set transaction-traces
            { case-id: case-id, trace-id: trace-id }
            {
                account-id: account-id,
                amount: amount,
                timestamp: timestamp,
                flagged: false,
                notes: notes
            }
        ))
    )
)

(define-public (flag-transaction (case-id uint) (trace-id uint))
    (let
        (
            (investigation (unwrap! (map-get? investigations { case-id: case-id }) err-not-found))
            (trace (unwrap! (map-get? transaction-traces { case-id: case-id, trace-id: trace-id }) err-not-found))
        )
        (asserts! (is-eq (get investigator investigation) tx-sender) err-unauthorized)
        (ok (map-set transaction-traces
            { case-id: case-id, trace-id: trace-id }
            (merge trace { flagged: true })
        ))
    )
)

(define-public (record-fraud-indicator (case-id uint) (indicator-id uint) (indicator-type (string-ascii 50)) (severity uint) (description (string-ascii 200)))
    (let
        (
            (investigation (unwrap! (map-get? investigations { case-id: case-id }) err-not-found))
        )
        (asserts! (is-eq (get investigator investigation) tx-sender) err-unauthorized)
        (ok (map-set fraud-indicators
            { case-id: case-id, indicator-id: indicator-id }
            {
                indicator-type: indicator-type,
                severity: severity,
                description: description,
                verified: false
            }
        ))
    )
)

(define-public (verify-fraud-indicator (case-id uint) (indicator-id uint))
    (let
        (
            (indicator (unwrap! (map-get? fraud-indicators { case-id: case-id, indicator-id: indicator-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set fraud-indicators
            { case-id: case-id, indicator-id: indicator-id }
            (merge indicator { verified: true })
        ))
    )
)

(define-public (collect-evidence (case-id uint) (evidence-id uint) (evidence-type (string-ascii 50)) (hash (string-ascii 64)) (chain-of-custody (string-ascii 200)))
    (let
        (
            (investigation (unwrap! (map-get? investigations { case-id: case-id }) err-not-found))
        )
        (asserts! (is-eq (get investigator investigation) tx-sender) err-unauthorized)
        (ok (map-set evidence-records
            { case-id: case-id, evidence-id: evidence-id }
            {
                evidence-type: evidence-type,
                hash: hash,
                collected-by: tx-sender,
                collected-at: burn-block-height,
                chain-of-custody: chain-of-custody
            }
        ))
    )
)

(define-public (close-investigation (case-id uint))
    (let
        (
            (investigation (unwrap! (map-get? investigations { case-id: case-id }) err-not-found))
        )
        (asserts! (is-eq (get investigator investigation) tx-sender) err-unauthorized)
        (ok (map-set investigations
            { case-id: case-id }
            (merge investigation {
                status: "closed",
                closed-at: burn-block-height
            })
        ))
    )
)


;; title: investigation-tracker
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

