// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import "@openzeppelin/contracts/access/Ownable.sol";

contract CargoChain is Ownable {
    
    bool public paused = false;

    modifier whenNotPaused {
        _whenNotPaused();
        _;
    }

    function _whenNotPaused() internal view {
        require(!paused, "Contract is paused");
    }

    enum Status {
        PENDING,
        IN_TRANSIT,
        DELIVERED,
        CANCELLED // Added this so your massCancel function works!
    }

    struct Shipment {
        string description;
        address recipient;
        address sender;
        Status status;
    }

    event ShipmentStatusUpdated(uint256 indexed _index, Status newStatus);

    Shipment[] public shipments;

    // Pass msg.sender to the OpenZeppelin Ownable constructor
    constructor() Ownable(msg.sender) {}

    function togglePause() public onlyOwner{
        paused = !paused;
    }

    function addShipment(string memory _desc, address _recipient) public payable whenNotPaused {
        require(msg.value == 0.01 ether, "Must send exactly 0.01 ETH");
        shipments.push(Shipment({
            description: _desc,
            recipient: _recipient,
            sender: msg.sender,
            status: Status.PENDING
        }));
    }

    function updateShipmentStatus(uint256 _index, Status _newStatus) public whenNotPaused {
        require(_index < shipments.length, "Invalid index");
        require(msg.sender == shipments[_index].sender, "Only sender can update status");
        
        if (shipments[_index].status == Status.DELIVERED) {
            revert("Shipment already delivered");
        }

        shipments[_index].status = _newStatus;
        emit ShipmentStatusUpdated(_index, _newStatus);
    }

    function getShipmentCount() public view returns (uint256) {
        return shipments.length;
    }

    // Fixed: Returns the actual array of shipments, not just a number
    function getShipmentsByRecipient() public view returns (Shipment[] memory) {
        uint256 count = 0;
        for (uint256 i = 0; i < shipments.length; i++) {
            if (shipments[i].recipient == msg.sender) {
                count++;
            }
        }

        Shipment[] memory result = new Shipment[](count);
        uint256 j = 0;
        for (uint256 i = 0; i < shipments.length; i++) {
            if (shipments[i].recipient == msg.sender) {
                result[j] = shipments[i];
                j++;
            }
        }
        return result;
    }

    function massCancelInTransit() public onlyOwner {
        uint256 length = shipments.length; // Declare length
        for (uint256 i = 0; i < length; ) { // Declare i
            Shipment storage s = shipments[i];
            
            // Fixed: Casing must match the Enum definition
            if (s.status == Status.IN_TRANSIT) {
                s.status = Status.CANCELLED;
            }

            unchecked { i++; }
        }
    }

    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        (bool success, ) = owner().call{value: balance}("");
        require(success, "Withdrawal failed");
    }
}