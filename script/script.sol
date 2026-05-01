// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "forge-std/Script.sol";
import "../src/CargoChain.sol";

contract DeployCargoChain is Script {
    function run() external returns (CargoChain) {

        uint256 deployerPrivateKey = vm.envUint("${PRIVATE_KEY}");

        // Broadcasting transactions to the blockchain
        vm.startBroadcast(deployerPrivateKey);

        CargoChain cargo = new CargoChain();

        vm.stopBroadcast();
        return cargo;
    }
}