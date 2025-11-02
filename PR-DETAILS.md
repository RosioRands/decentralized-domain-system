## Overview

This PR introduces a comprehensive blockchain-based domain name system that provides true ownership of domain names with DNS-like resolution capabilities. The system enables censorship-resistant domain registration, subdomain management, and decentralized name resolution on the Stacks blockchain.

## Changes

### Domain Registry Contract

Implemented a full-featured decentralized naming system with the following capabilities:

**Core Features:**
- Domain registration with customizable metadata
- DNS-like address resolution for domains and subdomains
- Automatic domain expiration with configurable periods
- Grace period for domain renewal (50 days)
- Hierarchical subdomain creation and management
- Domain transfer mechanism for marketplace integration
- User domain count tracking

**Domain Management:**
- Registration period: ~1 year (52,560 blocks)
- Grace period: ~50 days after expiration
- Domain length: 3-64 characters
- Owner-controlled address resolution
- Domain renewal system with count tracking
- Re-registration of expired domains

**Subdomain System:**
- Unlimited subdomains per parent domain
- Parent owner control over subdomain creation
- Independent address resolution for each subdomain
- Subdomain owners can update their resolved addresses

**Security:**
- Owner-only operations for transfers and updates
- Automatic expiration enforcement
- Grace period for renewal before permanent loss
- Validation of domain name formats
- Protection against unauthorized modifications

## Public Functions

- `register-domain` - Register a new domain name with metadata
- `renew-domain` - Extend domain registration period
- `transfer-domain` - Transfer domain ownership to another user
- `set-resolved-address` - Update the resolved address for a domain
- `create-subdomain` - Create a subdomain under an owned parent domain
- `update-subdomain-address` - Update subdomain resolution address

## Read-Only Functions

- `get-domain-info` - Retrieve complete domain information
- `get-domain-owner` - Get the owner of a domain
- `resolve-domain` - Resolve domain to blockchain address
- `get-subdomain-info` - Retrieve subdomain details
- `resolve-subdomain` - Resolve subdomain to address
- `is-domain-available` - Check if domain is available for registration
- `get-user-domain-count` - Get total domains owned by user
- `get-total-domains` - View total registered domains
- `get-domain-expiry` - Check domain expiration block height
- `get-renewal-count` - View number of times domain was renewed
- `is-owner` - Verify domain ownership

## Technical Implementation

**Private Helper Functions:**
- `is-valid-domain-name` - Validates domain name length requirements
- `is-domain-expired` - Checks if domain has passed expiration
- `is-in-grace-period` - Determines if domain is in renewal grace period
- `increment-user-domains` - Tracks user domain ownership count
- `decrement-user-domains` - Decreases user domain count on transfer

**Data Structures:**
- Domains map with owner, timestamps, expiration, and metadata
- Subdomains map with composite keys for hierarchical organization
- User domain count tracking for statistics
- Domain renewal counter for analytics

## Testing

Contract passes Clarinet syntax validation with minor warnings about unchecked string inputs (expected behavior for user-generated domain names and metadata).

## Technical Notes

- Contract uses 308 lines of clean Clarity code
- No cross-contract calls or trait dependencies
- Implements comprehensive domain lifecycle management
- Uses block height for time-based operations
- Supports expired domain re-registration
- Grace period prevents accidental domain loss
