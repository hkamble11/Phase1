// SPDX-License-Identifier: MIT 

pragma solidity ^0.8.26;

contract Voting {
    // . State variables
    uint public billNumber = 1;
    address public Speaker;

    // . Structs
    // Lock Sabha Members
    struct Lock  {string name; string title; uint number; address l_addressOf_MP; }
    // Rajya Sabha Members
    struct Rajya {string name; string title; uint number; address r_addressOf_MP; }
    // Bill
    struct Bill {string billName; string explainBill; address billProposersAddress; }
    struct VoteCountForLockSabha {uint l_favor_vote; uint l_against_vote; uint total_vote;}
    struct VoteCountForRajyaSabha {uint r_favor_vote; uint r_against_vote; uint total_vote;}
    // . Enums
    enum BillStatus { Active , Complete, Expire }

    // . Mappings and Arrays
    mapping(address => Lock) public lockSabha;
    mapping(address => bool) public isLockSabha;

    mapping(address => Rajya) public rajyaSabha;
    mapping(address => bool) public isRajyaSabha;

    // ---- Bill vote count
    mapping(uint => VoteCountForLockSabha) public voteCountForLockSabha;
    mapping(uint => VoteCountForRajyaSabha) public voteCountForRajyaSabha;

    // bill
    mapping(uint => Bill) public bill;
    // bill result
    mapping(uint => string ) public result;
    // . Events
    event Oppose(address indexed _address);
    event Favor(address indexed _address);
    // . Modifiers

    // Custom Errors
    error noMember(string reason , address caller);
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
    
    //--- propose the bill
    function proposeTheBill(string memory _billName, string memory _explainBill) public {
        if(isLockSabha[msg.sender] != true || isRajyaSabha[msg.sender] != true) {
            revert("You are not the MP So you can not Propose the bill");
        }
        require(msg.sender != Speaker, "You are speaker you can not propose the. Bill");

        bill[billNumber].billName = _billName;
        bill[billNumber].explainBill= _explainBill;
        bill[billNumber].billProposersAddress = msg.sender;

    }   
    // Information anout the bill
    function informationOfBill(uint _bill_id) public view returns(Bill memory){
        require(msg.sender !=  address(0), "Incorrect address");
        return bill[_bill_id];
    }

    // --------- Lock Sabha Memeber voting ------
    function lockSabhaMemebrVotingFavor(uint _bill_id, uint vote) public {
        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
        voteCountForLockSabha[_bill_id].l_favor_vote += vote;
        voteCountForLockSabha[_bill_id].total_vote += 1;
    }
    // -- -- -- Lock Sabha Against Voting ------
    function lockSabhaMemebrVotingAgainst(uint _bill_id, uint vote) public {
        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
        voteCountForLockSabha[_bill_id].l_against_vote += vote;
        voteCountForLockSabha[_bill_id].total_vote += 1;
    }

    // --- --- --- Rajya Sabha member Voting ------ 
     function rajyaSabhaMemebrVotingFavor(uint _bill_id, uint vote) public {
        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
        voteCountForRajyaSabha[_bill_id].r_against_vote += vote;
        voteCountForRajyaSabha[_bill_id].total_vote += 1;

     }

     // Rajya Sabha Against Voting
    function rajyaSabhaMemebrVotingAgainst(uint _bill_id, uint vote) public {
        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
        voteCountForRajyaSabha[_bill_id].r_against_vote += vote;
        voteCountForRajyaSabha[_bill_id].total_vote += 1;
        
    }
    // --- Vote Counting and Winner 
    function voteCounting(uint _bill_id) public {
        require(msg.sender == Speaker, "You are not Speaker");

        if(voteCountForLockSabha[_bill_id].l_favor_vote > voteCountForLockSabha[_bill_id].l_against_vote
         && voteCountForRajyaSabha[_bill_id].r_favor_vote > voteCountForRajyaSabha[_bill_id].r_against_vote) {
            result[_bill_id] = "Pass";
        }else{
            result[_bill_id] = "Fail";
        }

    }

    // bill Result 
    function billResult(uint _bill_id) public view returns(string memory) {
        require(msg.sender !=  address(0), "Incorrect address");
        return result[_bill_id];
    }
    
}
