// SPDX-License-Identifier: MIT
pragma solidity >=0.8.10;

import "forge-std/Test.sol";

/// @dev Mainnet-fork checks against live validator state observed at block ~25345941
interface IStakingProxy {
    function getGlobalFee() external view returns (uint256);
    function getWithdrawer(bytes calldata publicKey) external view returns (address);
    function getCLFeeRecipient(bytes calldata publicKey) external view returns (address);
    function getExitRequestedFromRoot(bytes32 root) external view returns (bool);
    function getWithdrawnFromPublicKeyRoot(bytes32 root) external view returns (bool);
    function withdrawCLFee(bytes calldata publicKey) external;
}

contract KilnForkLiveTest is Test {
    address constant STAKING_PROXY = 0x1e68238cE926DEC62b3FBC99AB06eB1D85CE0270;
    // ExitRequest tx 0xa9bcc5a551e08551578fb5c41ed55cee58190a6a8711f6bf2f45d26a305e7434
    bytes constant LIVE_PUBKEY =
        hex"889949553a5d8314f9a526630cbea3a7d754e9450c7ae6e3a8e3db6b8bb04bb0ba179082b36d9cd64e9fe7f64662570a";
    address constant LIVE_WITHDRAWER = 0xb0505f6fe10E84BD95281d59405c18710b02407B;
    address constant LIVE_CLONE = 0xac1b5eA8A01dC6D01069b54A7a8F4eec1D44F01B;

    function setUp() public {
        string memory rpc = vm.envOr("MAINNET_RPC_URL", string("https://ethereum-rpc.publicnode.com"));
        vm.createSelectFork(rpc);
    }

    function test_liveValidator_principalOnUndeployedClone() public view {
        IStakingProxy staking = IStakingProxy(STAKING_PROXY);

        assertEq(staking.getWithdrawer(LIVE_PUBKEY), LIVE_WITHDRAWER);
        assertEq(staking.getCLFeeRecipient(LIVE_PUBKEY), LIVE_CLONE);
        assertTrue(staking.getExitRequestedFromRoot(_root()));
        assertFalse(staking.getWithdrawnFromPublicKeyRoot(_root()));

        // Beacon principal landed at CREATE2 address before first withdraw deployed the clone
        assertGt(LIVE_CLONE.balance, 31 ether);
        assertEq(LIVE_CLONE.code.length, 0);
    }

    function test_liveValidator_withdrawerKeepsPrincipalExemption() public {
        IStakingProxy staking = IStakingProxy(STAKING_PROXY);

        uint256 withdrawerBefore = LIVE_WITHDRAWER.balance;
        uint256 cloneBefore = LIVE_CLONE.balance;

        vm.prank(LIVE_WITHDRAWER);
        staking.withdrawCLFee(LIVE_PUBKEY);

        uint256 received = LIVE_WITHDRAWER.balance - withdrawerBefore;
        uint256 globalFee = staking.getGlobalFee();

        // Exemption: only skim-reward portion taxed (~0.33 ETH), not full ~32 ETH principal
        assertGt(received, 32.5 ether);
        assertLt(received, cloneBefore);
        assertLt((cloneBefore - received) * 10_000 / cloneBefore, globalFee); // effective tax well under 8%

        assertTrue(staking.getWithdrawnFromPublicKeyRoot(_root()));
        assertEq(LIVE_CLONE.balance, 0);
        assertGt(LIVE_CLONE.code.length, 0);
    }

    function _root() internal pure returns (bytes32) {
        return sha256(abi.encodePacked(LIVE_PUBKEY, bytes16(0)));
    }
}