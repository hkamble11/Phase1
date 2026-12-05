
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract SimplePayment {

    // Structs
    struct Payment {address sender;address receiver; uint amount;}
    struct Data {address add; uint a; }
    // Mappings
    mapping(address => Data) private data;
    mapping(address => Payment) public history;
    mapping(address => bool) public hasRegister;
    // Registration
    function register() public {
        require(!hasRegister[msg.sender], "Already registered");
        data[msg.sender] = Data(msg.sender, 0);
        hasRegister[msg.sender] = true;
    }
    // Payment
    function sendPayment(address _receiver) public payable {
        // 1. Checks
        require(_receiver != address(0), "Invalid receiver");
        if (!hasRegister[msg.sender] || !hasRegister[_receiver]) {
            revert("Sender or receiver not registered");
        }
        require(msg.value > 0, "Zero payment");
        // 2. Effects
        history[msg.sender] = Payment( msg.sender, _receiver,msg.value);
        // 3. Interaction
        (bool success,) = payable(data[_receiver].add).call{value: msg.value}("");
        require(success, "Transfer failed");
    }
}
