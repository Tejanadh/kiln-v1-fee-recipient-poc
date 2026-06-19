// SPDX-License-Identifier: MIT
pragma solidity >=0.8.10;

import {IDepositContract} from "kiln/contracts/interfaces/IDepositContract.sol";

contract MockDepositContract is IDepositContract {
    uint256 public depositCount;

    function deposit(
        bytes calldata,
        bytes calldata,
        bytes calldata,
        bytes32
    ) external payable {
        require(msg.value == 32 ether, "bad value");
        depositCount++;
    }
}