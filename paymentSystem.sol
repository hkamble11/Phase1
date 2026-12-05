// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract SimplePayment {

    // State variables
    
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
    function sender() public {

    }

}