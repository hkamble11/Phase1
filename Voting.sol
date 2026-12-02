// SPDX-License-Identifier: MIT 

pragma solidity ^0.8.26;

contract Voting {
    // . State variables
    uint public billNumber;
    address public Speaker;

    // . Structs

    // Lock Sabha Members
    struct Lock  {string name; string title; uint number; address l_addressOf_MP; }
    // Rajya Sabha Members
    struct Rajya {string name; string title; uint number; address r_addressOf_MP; }
    // Bill
    struct Bill {string billName; string explainBill;}

    // . Enums
    enum BillStatus { Active , Complete, Expire }

    // . Mappings and Arrays
    mapping(address => Lock) public lockSabha;
    mapping(address=> bool) public isLockSabha;

    mapping(address => Rajya) public rajyaSabha;
    mapping(address=> bool) public isRajyaSabha;

    // bill
    mapping(uint => Bill) public bill;
    // . Events
    event Oppose(address indexed _address);
    event Favor(address indexed _address);
    // . Modifiers
    // . Constructor
    constructor() {Speaker = msg.sender;}

    // . Functions
    function lockSabha_Member(string memory _name, uint _number) public {
        require(isLockSabha[msg.sender], "You alreday memeber of the parliment");
        require(!isRajyaSabha[msg.sender], "You are member of the Rajya Sabha");
        lockSabha[msg.sender] = Lock(_name, "Lock Sabha", _number, msg.sender);   
        
        // Registration Confirm 
        isLockSabha[msg.sender] = true;                 
    }

    function rajyaSabha_Member(string memory _name, uint _number) public {
        require(isRajyaSabha[msg.sender], "You are member of the Rajya Sabha");
        require(!isLockSabha[msg.sender], "You alreday memeber of the parliment");
        rajyaSabha[msg.sender] = Rajya(_name, "Rajya Sabha", _number, msg.sender);  

        // Registration Confirm 
        isRajyaSabha[msg.sender] = true;                 
    }
    
    
    //--- 
    
}
