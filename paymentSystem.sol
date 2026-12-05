// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract SimplePayment {

    // Struct
    struct Payment { address sender; address receiver; uint amount;}
    struct Data {address add; uint a; }

    // Mapping 
    mapping(address => Data) private data;
    mapping(address => Payment) public history;
    mapping(address => bool) public hasRegister;
    // --- --- --- 
    function register() public{
        require(data[msg.sender].add == address(0), "Data already here");
        data[msg.sender] = Data(msg.sender, 0);
    }
    // Events
    function sendPayment(address _receiver) public payable {
     // 1. check
    if(!hasRegister[msg.sender] || !hasRegister[_receiver]) {
        revert("Sender or receiver not registered");
    }
    require(_receiver != address(0), "Invalid receiver");
    require(msg.value > 0, "Zero payment");
    // 2. Effects
    history[msg.sender] = Payment( msg.sender, _receiver, msg.value );
    // 3. Interaction
    (bool success,) = payable(data[_receiver].add).call{value: msg.value}("");
    require(success, "Transfer failed");

    }
}