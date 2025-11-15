# Product Data Enrichment

A Clarity smart contract for managing product data enrichment operations. This system handles attribute management, quality scoring, and image optimization for product data providers.

## Core Functionality

- **Product Registration**: Register products with SKU, name, description, and pricing
- **Attribute Management**: Add up to 20 product attributes with validation
- **Quality Scoring**: Assign and track quality scores (0-100 range) with automatic enrichment status
- **Image Optimization**: Update product image URLs with timestamp tracking
- **Enrichment Tracking**: Monitor enrichment status and product metadata

## Key Features

The contract uses Clarity maps for efficient storage and tracking:
- Products map maintains complete product metadata
- Product counter tracks ownership and product counts per user
- Ownership validation ensures only authorized users modify products
- Timestamping with burn-block-height for audit trails

## Functions

**Public Functions:**
- `register-product` - Create new product entry with base information
- `add-attribute` - Append attributes to existing products
- `update-quality-score` - Set quality score and auto-flag enrichment
- `optimize-image` - Update product image URL
- `finalize-enrichment` - Mark product enrichment as complete

**Read-Only Functions:**
- `get-product` - Retrieve full product details
- `get-product-count` - Query product count for an account
- `is-enriched` - Check enrichment status
