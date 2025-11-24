# eduCert

A smart contract for issuing verifiable academic credentials as NFTs on the Stacks blockchain. eduCert enables trusted educational institutions to issue tamper-proof, decentralized academic credentials that can be verified on-chain, providing students with portable and verifiable proof of their qualifications.

## Overview

eduCert implements a credential issuance system where approved institutions can mint academic credential NFTs for recipients. Each credential contains metadata about the qualification, issuing institution, and issue date, all stored immutably on-chain. The system supports credential verification, revocation, and transfer capabilities while maintaining security through institutional authorization.

## Features

- **NFT-Based Credentials**: Academic credentials issued as SIP-009 compliant non-fungible tokens
- **Institutional Authorization**: Only approved institutions can issue credentials
- **On-Chain Metadata**: All credential information stored directly on the blockchain
- **Credential Verification**: Public verification of credential authenticity and validity
- **Revocation System**: Institutions can revoke credentials if necessary
- **Transfer Support**: Credentials can be transferred between addresses
- **Recipient Tracking**: View all credentials associated with a specific recipient
- **Immutable Audit Trail**: Complete history of credential issuance tracked via block height

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **NFT Standard**: SIP-009 Compatible

### Data Structures

#### Credential Metadata
```clarity
{
    recipient: principal,
    institution: principal,
    credential-type: (string-ascii 50),
    credential-name: (string-ascii 100),
    issue-date: uint,
    revoked: bool
}
```

#### Error Codes
- `u100`: Owner-only operation
- `u101`: Not authorized
- `u102`: Credential already exists
- `u103`: Credential not found
- `u104`: Invalid recipient
- `u105`: Institution not approved
- `u106`: Credential revoked

### Limitations
- Maximum 50 credentials per recipient
- Credential type: 50 character limit
- Credential name: 100 character limit

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js v16 or higher
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd eduCert
```

2. Install dependencies:
```bash
cd eduCert_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Initialize the Contract

After deployment, the contract owner must initialize the contract:

```clarity
(contract-call? .eduCert initialize)
```

### Add an Approved Institution

Only the contract owner can approve institutions to issue credentials:

```clarity
(contract-call? .eduCert add-institution 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### Issue a Credential

Approved institutions can issue credentials to recipients:

```clarity
(contract-call? .eduCert issue-credential
    'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
    "Bachelor of Science"
    "Computer Science - Honors")
```

Returns the credential ID upon success:
```clarity
(ok u1)
```

### Verify a Credential

Anyone can verify a credential's validity:

```clarity
(contract-call? .eduCert verify-credential
    u1
    'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

Returns:
```clarity
(ok {
    valid: true,
    credential-data: (some {
        recipient: 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5,
        institution: 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM,
        credential-type: "Bachelor of Science",
        credential-name: "Computer Science - Honors",
        issue-date: u100,
        revoked: false
    })
})
```

### Get Recipient's Credentials

Retrieve all credentials for a specific recipient:

```clarity
(contract-call? .eduCert get-recipient-credentials
    'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### Revoke a Credential

Only the issuing institution can revoke a credential:

```clarity
(contract-call? .eduCert revoke-credential u1)
```

### Transfer a Credential

The credential owner can transfer it to another address:

```clarity
(contract-call? .eduCert transfer
    u1
    'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Check Institution Approval Status

```clarity
(contract-call? .eduCert is-institution-approved
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract and adds the contract owner as the first approved institution.
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `add-institution (institution principal)`
Approves an institution to issue credentials.
- **Parameters**:
  - `institution`: Principal address of the institution
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `remove-institution (institution principal)`
Removes an institution's approval to issue credentials.
- **Parameters**:
  - `institution`: Principal address of the institution
- **Access**: Contract owner only
- **Returns**: `(response bool uint)`

#### `issue-credential (recipient principal) (credential-type string-ascii) (credential-name string-ascii)`
Issues a new academic credential NFT to a recipient.
- **Parameters**:
  - `recipient`: Principal address receiving the credential
  - `credential-type`: Type of credential (max 50 chars)
  - `credential-name`: Name/title of credential (max 100 chars)
- **Access**: Approved institutions only
- **Returns**: `(response uint uint)` - Returns credential ID on success

#### `revoke-credential (credential-id uint)`
Revokes a previously issued credential.
- **Parameters**:
  - `credential-id`: ID of the credential to revoke
- **Access**: Issuing institution only
- **Returns**: `(response bool uint)`

#### `transfer (credential-id uint) (sender principal) (recipient principal)`
Transfers a credential to a new owner.
- **Parameters**:
  - `credential-id`: ID of the credential
  - `sender`: Current owner's principal
  - `recipient`: New owner's principal
- **Access**: Credential owner only
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-last-token-id`
Returns the ID of the most recently issued credential.
- **Returns**: `(response uint uint)`

#### `get-token-uri (credential-id uint)`
Returns the token URI (returns none as metadata is stored on-chain).
- **Returns**: `(response (optional string-utf8) uint)`

#### `get-owner (credential-id uint)`
Returns the owner of a credential.
- **Parameters**:
  - `credential-id`: ID of the credential
- **Returns**: `(response (optional principal) uint)`

#### `is-institution-approved (institution principal)`
Checks if an institution is approved to issue credentials.
- **Parameters**:
  - `institution`: Principal address of the institution
- **Returns**: `(response bool uint)`

#### `get-credential-data (credential-id uint)`
Retrieves complete metadata for a credential.
- **Parameters**:
  - `credential-id`: ID of the credential
- **Returns**: `(response (optional credential-data) uint)`

#### `get-recipient-credentials (recipient principal)`
Returns all credential IDs owned by a recipient.
- **Parameters**:
  - `recipient`: Principal address of the recipient
- **Returns**: `(response (optional (list 50 uint)) uint)`

#### `verify-credential (credential-id uint) (claimed-owner principal)`
Verifies if a credential is valid and owned by the claimed owner.
- **Parameters**:
  - `credential-id`: ID of the credential
  - `claimed-owner`: Principal claiming ownership
- **Returns**: `(response {valid: bool, credential-data: (optional credential-data)} uint)`

#### `get-contract-owner`
Returns the contract owner's principal address.
- **Returns**: `(response principal uint)`

## Deployment Guide

### Local Deployment with Clarinet

1. Navigate to the contract directory:
```bash
cd eduCert_contract
```

2. Check contract syntax:
```bash
clarinet check
```

3. Test the contract:
```bash
clarinet test
```

4. Deploy to local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your testnet settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployment generate --testnet
clarinet deployment apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet deployment settings

3. Deploy to mainnet:
```bash
clarinet deployment generate --mainnet
clarinet deployment apply --mainnet
```

4. After deployment, call the `initialize` function to set up the contract

5. Add approved institutions using `add-institution`

## Security Notes

### Access Control
- **Contract Owner**: Only the contract owner can approve/remove institutions and initialize the contract
- **Approved Institutions**: Only approved institutions can issue credentials
- **Credential Owners**: Only credential owners can transfer their credentials
- **Issuing Institutions**: Only the institution that issued a credential can revoke it

### Security Considerations

1. **Immutable Issuance**: Once issued, credential metadata cannot be modified, ensuring data integrity

2. **Revocation vs Deletion**: Revoked credentials remain on-chain but are marked as invalid, maintaining audit trail

3. **Transfer Restrictions**: Revoked credentials cannot be transferred

4. **Recipient Validation**: Contract owner cannot be a credential recipient, preventing potential conflicts

5. **Institution Authorization**: All credential issuance requires institutional approval, preventing unauthorized credential creation

6. **On-Chain Storage**: All credential data stored on-chain ensures transparency and prevents off-chain manipulation

### Best Practices

1. **Institution Vetting**: Thoroughly vet institutions before granting approval
2. **Regular Audits**: Periodically review approved institutions and issued credentials
3. **Revocation Policy**: Establish clear policies for when credentials should be revoked
4. **Key Management**: Secure institutional signing keys with appropriate custody solutions
5. **Monitoring**: Monitor contract events for suspicious activity or unusual patterns
6. **Testing**: Always test on devnet and testnet before mainnet deployment
7. **Upgrades**: Consider implementing a contract upgrade strategy for future improvements

### Known Limitations

1. **Recipient Limit**: Each recipient can hold a maximum of 50 credentials
2. **No Metadata Updates**: Credential metadata cannot be updated after issuance
3. **Permanent Revocation**: Revoked credentials cannot be un-revoked
4. **String Length Limits**: Credential types and names have fixed character limits

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## License

ISC

## Contact

For questions or support regarding eduCert smart contract implementation, please open an issue in the repository.
