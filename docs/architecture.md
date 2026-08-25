# System Architecture

## Blockchain-Powered Carbon Credit Trading Platform

Educational prototype using simulated carbon-credit data.

```text
Admin
  |
  v
Register Issuer
  |
  v
Authorized Issuer ---> Issue Credit ---> Carbon Credit Registry
                                           |
                                           v
                                       Credit Owner
                                        /        \
                                       /          \
                                  Transfer      Marketplace
                                                    |
                                                    v
                                                  Buyer
                                                    |
                                                    v
                                             Ownership Change
                                                    |
                                                    v
                                               Retirement
                                                    |
                                                    v
                                                 RETIRED
```

## On-chain data

- Credit ID
- Project metadata fields
- Tonnes CO2e
- Issuer and owner wallets
- Metadata reference
- Status
- Creation timestamp
- Listing details
- Retirement record

## Limitation
Blockchain preserves the data submitted to the contract and the resulting transaction history. It cannot independently prove that a real-world project achieved the claimed emissions reduction. Real systems require measurement, reporting, verification, registry and governance processes.
