// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract SimplePayment {

    // Struct
    struct Payment {
        address sender;
        address receiver;
        uint amount;
    }
    // Mapping
    mapping(address => Payment) public history;
    // Events
    function sendPayment(address _receiver) public payable {

    // 1. Checks
    require(_receiver != address(0), "Invalid receiver");
    require(msg.value > 0, "Zero payment");

    // 2. Effects
    history[msg.sender] = Payment(
        msg.sender,
        _receiver,
        msg.value
    );

    // 3. Interaction
    (bool success,) = payable(_receiver).call{value: msg.value}("");
    require(success, "Transfer failed");

}
}