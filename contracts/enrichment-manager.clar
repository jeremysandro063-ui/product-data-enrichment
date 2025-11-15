
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED u401)
(define-constant ERR_PRODUCT_NOT_FOUND u404)
(define-constant ERR_INVALID_QUALITY_SCORE u400)

(define-map products
  { product-id: uint }
  {
    owner: principal,
    sku: (string-ascii 50),
    name: (string-ascii 256),
    description: (string-ascii 1024),
    base-price: uint,
    attributes: (list 20 (string-ascii 100)),
    image-url: (string-ascii 256),
    quality-score: uint,
    enriched: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map product-counter
  { owner: principal }
  { count: uint }
)

(define-data-var next-product-id uint u1)

(define-private (increment-product-count (account principal))
  (let ((current (default-to { count: u0 } (map-get? product-counter { owner: account }))))
    (map-set product-counter { owner: account } { count: (+ (get count current) u1) })
  )
)

(define-public (register-product
  (sku (string-ascii 50))
  (name (string-ascii 256))
  (description (string-ascii 1024))
  (price uint)
  (image-url (string-ascii 256)))
  (let ((product-id (var-get next-product-id)))
    (map-set products
      { product-id: product-id }
      {
        owner: tx-sender,
        sku: sku,
        name: name,
        description: description,
        base-price: price,
        attributes: (list),
        image-url: image-url,
        quality-score: u0,
        enriched: false,
        created-at: burn-block-height,
        updated-at: burn-block-height
      }
    )
    (increment-product-count tx-sender)
    (var-set next-product-id (+ product-id u1))
    (ok product-id)
  )
)

(define-public (add-attribute
  (product-id uint)
  (attribute (string-ascii 100)))
  (match (map-get? products { product-id: product-id })
    product (if (is-eq (get owner product) tx-sender)
      (let ((current-attrs (get attributes product)))
        (if (< (len current-attrs) u20)
          (begin
            (map-set products
              { product-id: product-id }
              (merge product { attributes: (unwrap-panic (as-max-len? (append current-attrs attribute) u20)) })
            )
            (ok true)
          )
          (err ERR_UNAUTHORIZED)
        )
      )
      (err ERR_UNAUTHORIZED)
    )
    (err ERR_PRODUCT_NOT_FOUND)
  )
)

(define-public (update-quality-score
  (product-id uint)
  (score uint))
  (match (map-get? products { product-id: product-id })
    product (if (is-eq (get owner product) tx-sender)
      (if (and (>= score u0) (<= score u100))
        (begin
          (map-set products
            { product-id: product-id }
            (merge product { quality-score: score, enriched: (>= score u75) })
          )
          (ok true)
        )
        (err ERR_INVALID_QUALITY_SCORE)
      )
      (err ERR_UNAUTHORIZED)
    )
    (err ERR_PRODUCT_NOT_FOUND)
  )
)

(define-public (optimize-image
  (product-id uint)
  (new-image-url (string-ascii 256)))
  (match (map-get? products { product-id: product-id })
    product (if (is-eq (get owner product) tx-sender)
      (begin
        (map-set products
          { product-id: product-id }
          (merge product { image-url: new-image-url, updated-at: burn-block-height })
        )
        (ok true)
      )
      (err ERR_UNAUTHORIZED)
    )
    (err ERR_PRODUCT_NOT_FOUND)
  )
)

(define-public (finalize-enrichment
  (product-id uint))
  (match (map-get? products { product-id: product-id })
    product (if (is-eq (get owner product) tx-sender)
      (begin
        (map-set products
          { product-id: product-id }
          (merge product { enriched: true, updated-at: burn-block-height })
        )
        (ok true)
      )
      (err ERR_UNAUTHORIZED)
    )
    (err ERR_PRODUCT_NOT_FOUND)
  )
)

(define-read-only (get-product (product-id uint))
  (map-get? products { product-id: product-id })
)

(define-read-only (get-product-count (account principal))
  (default-to u0 (get count (map-get? product-counter { owner: account })))
)

(define-read-only (is-enriched (product-id uint))
  (match (map-get? products { product-id: product-id })
    product (get enriched product)
    false
  )
)

