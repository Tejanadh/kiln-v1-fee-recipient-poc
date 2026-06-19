# Kiln V1  FeeRecipient Exemption Grief PoC

**Finding:** Permissionless `FeeRecipient.withdraw()` lets third parties burn users' one-shot CL principal commission exemption.

## Run (requires full `kiln-staking-contracts` repo with `src/kiln/`)

```bash
forge test --match-contract "KilnFrontrun|KilnExploit|KilnForkLive" -vv
```

## Key tests

| Test | File |
|------|------|
| `test_permissionlessWithdraw_burnsExitExemption` | KilnExploit.t.sol |
| `test_frontrun_exitRequest_forcesFullTaxOnPrincipal` | KilnFrontrun.t.sol |
| `test_liveValidator_principalOnUndeployedClone` | KilnForkLive.t.sol |

## Mainnet

- Staking proxy: `0x1e68238cE926DEC62b3FBC99AB06eB1D85CE0270`
- FeeRecipient impl: `0x933fBfeb4Ed1F111D12A39c2aB48657e6fc875C6`

Tested on local mainnet forks only. No live chain txs.
