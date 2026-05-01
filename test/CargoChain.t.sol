// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "forge-std/Test.sol";
import "../src/CargoChain.sol";

contract CargoChainTest is Test {
    CargoChain public cargo; 
    address user = address(0x1);
    address owner = address(this);

    function setUp() public {
        cargo = new CargoChain();
    }

    function testOwnerCanCancel() public {
         vm.deal(owner, 0.01 ether);
        cargo.addShipment{value: 0.01 ether}("New York", user);
        
        cargo.updateShipmentStatus(0, CargoChain.Status.IN_TRANSIT);
        
        // Mass cancel
        cargo.massCancelInTransit();
        
        (, , , CargoChain.Status status) = cargo.shipments(0);
        
        assertEq(uint(status), uint(CargoChain.Status.CANCELLED));
    }

    // 1. Rename the function to start with "test" (not testFail)
function test_NonOwnerCannotCancel() public {
    // 2. Create a shipment first so there is something to try to cancel
    // (Note: Since your addShipment is now payable, you must send 0.01 ether)
    vm.deal(owner, 0.01 ether);
    cargo.addShipment{value: 0.01 ether}("Laptop", user);

    // 3. Pretend to be the non-owner user
    vm.prank(user);

    // 4. TELL FOUNDRY: "I expect the very next line to revert with 'Ownable: caller is not the owner'"
    // Note: If you are using OpenZeppelin 5.x, the error might be "OwnableUnauthorizedAccount"
    // For now, you can leave it empty to just expect ANY revert:
    vm.expectRevert(); 

    // 5. Try the forbidden action
    cargo.massCancelInTransit();
}

    function testFuzz_OnlyExactPaymentAccepted(uint256 randomAmount) public {
    // 1. We want to test that only 0.01 ETH is accepted, so we assume the random amount is NOT 0.01 ETH
    vm.assume(randomAmount != 0.01 ether);
    vm.assume(randomAmount < 100 ether); // Optional: Limit the range to avoid extremely large values that might cause out-of-gas errors

    // 2. Giving the 'user' the random amount of ETH to play with
    vm.deal(user, randomAmount);

    // 3. Acting as the user
    vm.prank(user);

    // 4. We EXPECT the next call to fail (revert)
    vm.expectRevert();

    // 5. Adding shipment with the wrong amount should revert
    cargo.addShipment{value: randomAmount}("Fuzz Package", address(0x123));
}

function testFuzz_SuccessfulDeposit(address randomRecipient) public {
    vm.deal(user, 0.01 ether);
    vm.prank(user);
    cargo.addShipment{value: 0.01 ether}("Success", randomRecipient);

    assertEq(cargo.getShipmentCount(), 1);
}
}