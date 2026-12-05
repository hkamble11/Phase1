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

    // Payment function
   function sendPayment(address _receiver) public payable {
        require(_receiver != address(0), "Invalid receiver");
        require(msg.value > 0, "Zero payment");
        (bool success,) = payable(_receiver).call{value: msg.value}("");
        require(success, "Transfer failed");

     }



}