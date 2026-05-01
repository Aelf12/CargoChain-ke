# CargoChain 🚢

A Solidity smart contract for tracking shipments on-chain, with role-based access control, pausability, and ETH payment enforcement.

---

## Features

- Add shipments with a required payment of `0.01 ETH`
- Track shipment status: `PENDING → IN_TRANSIT → DELIVERED / CANCELLED`
- Owner-only mass cancel of all in-transit shipments
- Owner-only pause/unpause of the contract
- Owner can withdraw collected ETH
- Query shipments by recipient

---

## Contract Overview

**`CargoChain.sol`** inherits from OpenZeppelin's `Ownable`.

### Shipment Statuses

| Status | Value |
|---|---|
| PENDING | 0 |
| IN_TRANSIT | 1 |
| DELIVERED | 2 |
| CANCELLED | 3 |

### Functions

| Function | Access | Description |
|---|---|---|
| `addShipment(desc, recipient)` | Public (payable, 0.01 ETH) | Creates a new shipment |
| `updateShipmentStatus(index, status)` | Sender only | Updates a shipment's status |
| `massCancelInTransit()` | Owner only | Cancels all in-transit shipments |
| `getShipmentCount()` | Public | Returns total shipment count |
| `getShipmentsByRecipient()` | Public | Returns shipments for caller |
| `togglePause()` | Owner only | Pauses or unpauses the contract |
| `withdraw()` | Owner only | Withdraws contract ETH balance |

---

## Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [OpenZeppelin Contracts](https://github.com/OpenZeppelin/openzeppelin-contracts)

### Install

```bash
forge install
```

### Compile

```bash
forge build
```

### Run Tests

```bash
forge test
```

Run with verbosity for more detail:

```bash
forge test -vvv
```

---

## Tests

| Test | Description |
|---|---|
| `testOwnerCanCancel` | Owner can mass cancel in-transit shipments |
| `test_NonOwnerCannotCancel` | Non-owner calling `massCancelInTransit` reverts |
| `testFuzz_OnlyExactPaymentAccepted` | Any amount other than `0.01 ETH` reverts |
| `testFuzz_SuccessfulDeposit` | Any valid recipient can receive a shipment |

---

## License

MIT