# Blockchain-Powered Carbon Credit Trading Platform

Educational blockchain prototype for simulated carbon-credit issuance, ownership, trading, transfer and irreversible retirement using Solidity and Remix VM.

> **Disclaimer:** The credits created here are simulated educational assets. They are NOT legally recognized, registry-issued, or officially verified carbon credits.

## Technology
- Solidity 0.8.24
- Remix IDE
- Remix VM
- Ethereum-compatible smart contract

## Workflow
```text
Simulated Project -> Issuer Authorization -> Credit Issuance -> Owner -> Listing -> Buyer Purchase -> Ownership Transfer -> Retirement -> RETIRED
```

## Folder Structure
```text
Blockchain-Carbon-Credit-Trading-Platform/
├── contracts/CarbonCreditTrading.sol
├── sample_metadata/project_001.json
├── screenshots/
├── reports/Project_Report.md
├── docs/architecture.md
├── frontend/src/
├── frontend/components/
├── README.md
└── .gitignore
```

## Remix Simulation
1. Open Remix IDE.
2. Create `contracts/CarbonCreditTrading.sol` and paste the contract.
3. Select Solidity compiler 0.8.24 and compile.
4. Deploy with Remix VM using Account 1.
5. Account 1 registers Account 2 as issuer.
6. Switch to Account 2 and issue: Solar Energy Project / Renewable Energy / India / 2026 / 10 / Account 3 / QmSimulatedProject001.
7. Account 3 lists credit 1 for `100000000000000000` wei (0.1 test ETH).
8. Switch to Account 4, set Value to 0.1 ETH, and buy credit 1.
9. Verify `getCreditDetails(1)` shows Account 4 as owner.
10. Account 4 retires credit 1 with a purpose and beneficiary.
11. Verify status is `RETIRED`.
12. Attempt transfer and listing again; both should revert.

## Events
- IssuerRegistered
- CreditIssued
- CreditListed
- CreditPurchased
- CreditTransferred
- CreditRetired
- ListingCancelled

## Limitations
Blockchain can preserve submitted records and transaction history, but it cannot independently prove that a real-world project reduced or removed the claimed CO2. Real systems require appropriate MRV, verification, registries, governance and regulatory processes.

## Screenshots
Store evidence in `screenshots/`, such as compilation, deployment, issuance, listing, purchase, ownership, retirement, failed retired-credit actions and event logs.

## Author
Sumedha N