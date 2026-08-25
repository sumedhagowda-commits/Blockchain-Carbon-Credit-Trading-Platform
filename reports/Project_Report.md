# Project Report — Blockchain-Powered Carbon Credit Trading Platform

## Abstract
This educational prototype simulates carbon-credit issuance, ownership tracking, marketplace trading, direct transfer and irreversible retirement using Solidity and Remix VM. It does not create legally recognized or officially verified carbon credits.

## Objectives
- Implement issuer authorization.
- Issue simulated carbon credits.
- Track ownership.
- List and purchase credits with test ETH.
- Transfer and retire credits.
- Emit events for auditability.
- Demonstrate basic smart-contract security.

## Technology
- Solidity 0.8.24
- Remix IDE
- Remix VM
- Ethereum-compatible smart contract

## Actors
- Admin: authorizes issuers.
- Issuer: creates simulated credits.
- Owner: transfers, lists or retires eligible credits.
- Buyer: purchases listed credits.

## Testing Scenario
Account 1 = Admin; Account 2 = Issuer; Account 3 = Initial Owner; Account 4 = Buyer. Example: Solar Energy Project, Renewable Energy, India, vintage 2026, 10 tCO2e.

## Security
The contract validates roles, ownership, addresses, prices, credit existence and listing state, and prevents retired credits from being traded. Marketplace payment follows checks-effects-interactions ordering.

## Limitation
Blockchain alone cannot verify real-world carbon reductions. Actual carbon markets require trusted measurement, reporting, verification and registry processes.

## Future Scope
ERC-721/1155 assets, IPFS metadata, verification roles, oracle integration, registry integration, React frontend and analytics.
