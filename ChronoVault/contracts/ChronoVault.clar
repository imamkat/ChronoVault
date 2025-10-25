;; ChronoVault - Decentralized Time-Locked Memory Storage on Stacks
;; A smart contract for preserving digital memories with cryptographic timestamps

;; Constants
(define-constant VAULT_MASTER tx-sender)
(define-constant ERR_ACCESS_DENIED (err u200))
(define-constant ERR_MEMORY_SEALED (err u201))
(define-constant ERR_MEMORY_ABSENT (err u202))
(define-constant ERR_INVALID_SIGNATURE (err u203))
(define-constant ERR_PRICING_ERROR (err u204))
(define-constant ERR_PAYMENT_FAILED (err u205))

;; Data Variables
(define-data-var preservation-cost uint u1500000) ;; 1.5 STX in microSTX
(define-data-var sealed-memories uint u0)
(define-data-var vault-operational bool true)

;; Data Maps
(define-map sealed-memories-vault 
  { memory-signature: (buff 32) }
  {
    preserver: principal,
    sealed-at: uint,
    chain-position: uint,
    memory-label: (string-ascii 256),
    preservation-fee: uint
  }
)

(define-map preserver-memory-index
  { preserver: principal }
  { total: uint }
)

(define-map memory-custodian
  { memory-signature: (buff 32) }
  { custodian: principal }
)

;; Public Functions

;; Seal a memory with cryptographic signature and label
(define-public (seal-memory (memory-signature (buff 32)) (memory-label (string-ascii 256)))
  (let
    (
      (fee-required (var-get preservation-cost))
      (position-now block-height)
      (moment-now (unwrap! (get-block-info? time position-now) ERR_INVALID_SIGNATURE))
    )
    (asserts! (var-get vault-operational) ERR_ACCESS_DENIED)
    (asserts! (> (len memory-signature) u0) ERR_INVALID_SIGNATURE)
    (asserts! (is-none (map-get? sealed-memories-vault { memory-signature: memory-signature })) ERR_MEMORY_SEALED)
    
    ;; Collect preservation fee
    (try! (stx-transfer? fee-required tx-sender (as-contract tx-sender)))
    
    ;; Archive memory record
    (map-set sealed-memories-vault
      { memory-signature: memory-signature }
      {
        preserver: tx-sender,
        sealed-at: moment-now,
        chain-position: position-now,
        memory-label: memory-label,
        preservation-fee: fee-required
      }
    )
    
    ;; Register custodianship
    (map-set memory-custodian
      { memory-signature: memory-signature }
      { custodian: tx-sender }
    )
    
    ;; Update preserver's index
    (map-set preserver-memory-index
      { preserver: tx-sender }
      { total: (+ (get-preserver-total tx-sender) u1) }
    )
    
    ;; Increment global counter
    (var-set sealed-memories (+ (var-get sealed-memories) u1))
    
    (ok { 
      memory-signature: memory-signature,
      preserver: tx-sender,
      sealed-at: moment-now,
      chain-position: position-now
    })
  )
)

;; Verify a sealed memory
(define-public (authenticate-memory (memory-signature (buff 32)))
  (match (map-get? sealed-memories-vault { memory-signature: memory-signature })
    memory-record (ok memory-record)
    ERR_MEMORY_ABSENT
  )
)

;; Update memory label
(define-public (revise-label (memory-signature (buff 32)) (new-label (string-ascii 256)))
  (let
    (
      (existing-memory (unwrap! (map-get? sealed-memories-vault { memory-signature: memory-signature }) ERR_MEMORY_ABSENT))
      (custodian-info (unwrap! (map-get? memory-custodian { memory-signature: memory-signature }) ERR_MEMORY_ABSENT))
    )
    (asserts! (is-eq tx-sender (get custodian custodian-info)) ERR_ACCESS_DENIED)
    
    (map-set sealed-memories-vault
      { memory-signature: memory-signature }
      (merge existing-memory { memory-label: new-label })
    )
    
    (ok true)
  )
)

;; Batch seal multiple memories
(define-public (seal-memory-collection (signatures (list 10 (buff 32))) (labels (list 10 (string-ascii 256))))
  (let
    (
      (aggregate-fee (* (var-get preservation-cost) (len signatures)))
    )
    (asserts! (var-get vault-operational) ERR_ACCESS_DENIED)
    (asserts! (is-eq (len signatures) (len labels)) ERR_INVALID_SIGNATURE)
    
    ;; Collect total fee
    (try! (stx-transfer? aggregate-fee tx-sender (as-contract tx-sender)))
    
    ;; Process collection
    (ok (map archive-single-memory signatures labels))
  )
)

;; Admin Functions

;; Adjust preservation cost (vault master only)
(define-public (adjust-preservation-cost (new-cost uint))
  (begin
    (asserts! (is-eq tx-sender VAULT_MASTER) ERR_ACCESS_DENIED)
    (asserts! (> new-cost u0) ERR_PRICING_ERROR)
    (var-set preservation-cost new-cost)
    (ok new-cost)
  )
)

;; Toggle vault operations
(define-public (switch-vault-status (operational bool))
  (begin
    (asserts! (is-eq tx-sender VAULT_MASTER) ERR_ACCESS_DENIED)
    (var-set vault-operational operational)
    (ok operational)
  )
)

;; Extract accumulated fees (vault master only)
(define-public (extract-funds (sum uint) (destination principal))
  (begin
    (asserts! (is-eq tx-sender VAULT_MASTER) ERR_ACCESS_DENIED)
    (try! (as-contract (stx-transfer? sum tx-sender destination)))
    (ok sum)
  )
)

;; Read-only Functions

;; Retrieve memory details
(define-read-only (retrieve-memory-info (memory-signature (buff 32)))
  (map-get? sealed-memories-vault { memory-signature: memory-signature })
)

;; Get memory custodian
(define-read-only (get-memory-custodian (memory-signature (buff 32)))
  (map-get? memory-custodian { memory-signature: memory-signature })
)

;; Verify if memory is sealed
(define-read-only (is-memory-sealed (memory-signature (buff 32)))
  (is-some (map-get? sealed-memories-vault { memory-signature: memory-signature }))
)

;; Get preserver's total memories
(define-read-only (get-preserver-total (preserver principal))
  (default-to u0 (get total (map-get? preserver-memory-index { preserver: preserver })))
)

;; Get current preservation cost
(define-read-only (get-preservation-cost)
  (var-get preservation-cost)
)

;; Get total sealed memories
(define-read-only (get-total-sealed)
  (var-get sealed-memories)
)

;; Check vault operational status
(define-read-only (is-vault-operational)
  (var-get vault-operational)
)

;; Get vault overview
(define-read-only (get-vault-overview)
  {
    master: VAULT_MASTER,
    total-sealed: (var-get sealed-memories),
    current-cost: (var-get preservation-cost),
    operational: (var-get vault-operational)
  }
)

;; Private Functions

;; Helper for batch archiving
(define-private (archive-single-memory (memory-signature (buff 32)) (memory-label (string-ascii 256)))
  (let
    (
      (position-now block-height)
      (moment-now (unwrap-panic (get-block-info? time position-now)))
    )
    (if (is-none (map-get? sealed-memories-vault { memory-signature: memory-signature }))
      (begin
        (map-set sealed-memories-vault
          { memory-signature: memory-signature }
          {
            preserver: tx-sender,
            sealed-at: moment-now,
            chain-position: position-now,
            memory-label: memory-label,
            preservation-fee: (var-get preservation-cost)
          }
        )
        (map-set memory-custodian
          { memory-signature: memory-signature }
          { custodian: tx-sender }
        )
        (map-set preserver-memory-index
          { preserver: tx-sender }
          { total: (+ (get-preserver-total tx-sender) u1) }
        )
        (var-set sealed-memories (+ (var-get sealed-memories) u1))
        { archived: true, signature: memory-signature }
      )
      { archived: false, signature: memory-signature }
    )
  )
)

;; Validation Functions

;; Validate signature format
(define-read-only (is-valid-signature (memory-signature (buff 32)))
  (and 
    (> (len memory-signature) u0)
    (is-eq (len memory-signature) u32)
  )
)

;; Get preserver statistics
(define-read-only (get-preserver-stats (preserver principal))
  {
    memory-count: (get-preserver-total preserver),
    total-invested: (* (get-preserver-total preserver) (var-get preservation-cost))
  }
)