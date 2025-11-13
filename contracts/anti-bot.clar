;; Anti-Bot Token Smart Contract
;; A SIP-010 compliant fungible token with built-in anti-bot protection mechanisms

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-transfer-cooldown (err u103))
(define-constant err-max-transfer-exceeded (err u104))
(define-constant err-blacklisted (err u105))
(define-constant err-not-whitelisted (err u106))
(define-constant err-trading-paused (err u107))
(define-constant err-invalid-amount (err u108))
(define-constant err-invalid-principal (err u109))

;; Token configuration
(define-fungible-token anti-bot-token u1000000000000) ;; 1 trillion tokens with 6 decimals

;; Data variables
(define-data-var token-name (string-ascii 32) "AntiBotToken")
(define-data-var token-symbol (string-ascii 10) "ABT")
(define-data-var token-decimals uint u6)
(define-data-var token-uri (optional (string-utf8 256)) none)

;; Anti-bot configuration
(define-data-var transfer-cooldown uint u10) ;; 10 blocks cooldown between transfers
(define-data-var max-transfer-per-tx uint u10000000000) ;; Max 10,000 tokens per transaction (with decimals)
(define-data-var trading-enabled bool false)
(define-data-var whitelist-enabled bool true)

;; Data maps
(define-map last-transfer-block principal uint)
(define-map blacklist principal bool)
(define-map whitelist principal bool)

;; Initialize contract owner as whitelisted
(map-set whitelist contract-owner true)

;; SIP-010 Standard Functions

(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (account principal))
  (ok (ft-get-balance anti-bot-token account))
)

(define-read-only (get-total-supply)
  (ok (ft-get-supply anti-bot-token))
)

(define-read-only (get-token-uri)
  (ok (var-get token-uri))
)

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    ;; Validate inputs
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (not (is-eq sender recipient)) err-invalid-principal)
    (asserts! (or (is-eq tx-sender sender) (is-eq contract-owner tx-sender)) err-not-token-owner)
    
    ;; Check anti-bot measures
    (try! (check-anti-bot-measures sender amount))
    
    ;; Execute transfer
    (try! (ft-transfer? anti-bot-token amount sender recipient))
    
    ;; Update last transfer block
    (map-set last-transfer-block sender block-height)
    
    ;; Print memo if provided
    (match memo to-print (print to-print) 0x)
    (ok true)
  )
)

;; Anti-bot measure checks
(define-private (check-anti-bot-measures (sender principal) (amount uint))
  (begin
    ;; Check if trading is enabled (whitelist bypasses this)
    (asserts! (or (var-get trading-enabled) 
                  (is-whitelisted sender)
                  (is-eq sender contract-owner)) err-trading-paused)
    
    ;; Check blacklist
    (asserts! (not (is-blacklisted sender)) err-blacklisted)
    
    ;; Check whitelist if enabled
    (asserts! (or (not (var-get whitelist-enabled))
                  (is-whitelisted sender)
                  (is-eq sender contract-owner)) err-not-whitelisted)
    
    ;; Check transfer cooldown (whitelist and owner bypass)
    (asserts! (or (is-whitelisted sender) 
                  (is-eq sender contract-owner)
                  (>= (- block-height (default-to u0 (map-get? last-transfer-block sender))) 
                      (var-get transfer-cooldown))) 
              err-transfer-cooldown)
    
    ;; Check max transfer amount (whitelist and owner bypass)
    (asserts! (or (is-whitelisted sender)
                  (is-eq sender contract-owner)
                  (<= amount (var-get max-transfer-per-tx))) 
              err-max-transfer-exceeded)
    
    (ok true)
  )
)

;; Read-only functions for anti-bot status
(define-read-only (is-blacklisted (account principal))
  (default-to false (map-get? blacklist account))
)

(define-read-only (is-whitelisted (account principal))
  (default-to false (map-get? whitelist account))
)

(define-read-only (get-last-transfer-block (account principal))
  (ok (default-to u0 (map-get? last-transfer-block account)))
)

(define-read-only (get-transfer-cooldown)
  (ok (var-get transfer-cooldown))
)

(define-read-only (get-max-transfer-per-tx)
  (ok (var-get max-transfer-per-tx))
)

(define-read-only (is-trading-enabled)
  (ok (var-get trading-enabled))
)

(define-read-only (is-whitelist-enabled)
  (ok (var-get whitelist-enabled))
)

;; Admin functions

(define-public (set-token-uri (new-uri (optional (string-utf8 256))))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match new-uri
      uri (begin
        (asserts! (> (len uri) u0) err-invalid-amount)
        (ok (var-set token-uri (some uri)))
      )
      (ok (var-set token-uri none))
    )
  )
)

(define-public (add-to-blacklist (account principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq account contract-owner)) err-invalid-principal)
    (ok (map-set blacklist account true))
  )
)

(define-public (remove-from-blacklist (account principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-standard account) err-invalid-principal)
    (ok (map-set blacklist account false))
  )
)

(define-public (add-to-whitelist (account principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-standard account) err-invalid-principal)
    (ok (map-set whitelist account true))
  )
)

(define-public (remove-from-whitelist (account principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (not (is-eq account contract-owner)) err-owner-only)
    (ok (map-set whitelist account false))
  )
)

(define-public (set-transfer-cooldown (new-cooldown uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-cooldown u1000) err-invalid-amount)
    (ok (var-set transfer-cooldown new-cooldown))
  )
)

(define-public (set-max-transfer-per-tx (new-max uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> new-max u0) err-invalid-amount)
    (asserts! (<= new-max u1000000000000) err-invalid-amount)
    (ok (var-set max-transfer-per-tx new-max))
  )
)

(define-public (enable-trading)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set trading-enabled true))
  )
)

(define-public (pause-trading)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set trading-enabled false))
  )
)

(define-public (enable-whitelist)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set whitelist-enabled true))
  )
)

(define-public (disable-whitelist)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set whitelist-enabled false))
  )
)

;; Mint function (only owner)
(define-public (mint (amount uint) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (not (is-eq recipient contract-owner)) err-invalid-principal)
    (ft-mint? anti-bot-token amount recipient)
  )
)