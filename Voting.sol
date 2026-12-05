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
    struct Bill {string billName; string explainBill; address billProposersAddress; BillStatus status; }
    struct VoteCountForLockSabha {uint l_favor_vote; uint l_against_vote; uint total_vote;}
    struct VoteCountForRajyaSabha {uint r_favor_vote; uint r_against_vote; uint total_vote;}
    // . Enums
    enum BillStatus {Introduce, Active, Complete, Expire}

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
    // Bill result 
    mapping(uint => string) public billResult;
    // bill history of lock sabha
    struct LockVotersHistory {address voterAddres; uint voterDecision;}
    mapping(uint => LockVotersHistory []) public lockVotersHistory;
    // bill history of rajya sabha
    struct RajyaVotersHistory {address voterAddres; uint voterDecision;}
    mapping(uint => RajyaVotersHistory []) public rajyaVotersHistory;

    // HAs Voted here
    mapping(uint => mapping(address => bool)) public hasVotedLock;
    mapping(uint => mapping(address => bool)) public hasVotedRajya;
    // . Events
    event Oppose(address indexed _address);
    event Favor(address indexed _address);
    // . Modifiers
    modifier votingPeriodHadClosed(uint _bill_id) {
        // Check the bill exist or not 
        require(billNumber > _bill_id && _bill_id > 0, "Bill does not exist");
        // Check the bill currently Active or not 
        require(bill[_bill_id].status == BillStatus.Introduce || bill[_bill_id].status == BillStatus.Active, 
        "Voting period is closed");
        _;
    }
    // Custom Errors
    error noMember(string reason , address caller);
    // . Constructor
    constructor() {Speaker = msg.sender;}

    // . Functions
    // Lock sabha Member
    function lockSabha_Member(string memory _name, uint _number) public {
        require(!isLockSabha[msg.sender], "You alreday memeber of the parliment");
        require(!isRajyaSabha[msg.sender], "You are member of the Rajya Sabha");
        lockSabha[msg.sender] = Lock(_name, "Lock Sabha", _number, msg.sender);   
        
        // Registration Confirm 
        isLockSabha[msg.sender] = true;                 
    }

    // Rajya sabha Member
    function rajyaSabha_Member(string memory _name, uint _number) public {
        require(!isRajyaSabha[msg.sender], "You are member of the Rajya Sabha");
        require(!isLockSabha[msg.sender], "You alreday memeber of the parliment");
        rajyaSabha[msg.sender] = Rajya(_name, "Rajya Sabha", _number, msg.sender);  

        // Registration Confirm 
        isRajyaSabha[msg.sender] = true;  
    }
    
    // --- propose the bill
    function proposeTheBill(string memory _billName, string memory _explainBill) public {
        if(!isLockSabha[msg.sender] && !isRajyaSabha[msg.sender]) {
            revert("You are not the MP So you can not Propose the bill");
        }
        require(msg.sender != Speaker, "You are speaker you can not propose the. Bill");

        bill[billNumber].billName = _billName;
        bill[billNumber].explainBill= _explainBill;
        bill[billNumber].billProposersAddress = msg.sender;

        bill[billNumber].status = BillStatus.Introduce;

        billNumber++;
    }   
    // --- Information anout the bill
    function informationOfBill(uint _bill_id) public view returns(Bill memory){
        require(msg.sender !=  address(0), "Incorrect address");
        return bill[_bill_id];
    }

    // --------- Lock Sabha Memeber voting favor ------
    function lockSabhaMemebrVotingFavor(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedLock[_bill_id][msg.sender], "You had voted" );
      
        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
             voteCountForLockSabha[_bill_id].l_favor_vote += 1;
             voteCountForLockSabha[_bill_id].total_vote += 1;
    
        lockVotersHistory[_bill_id].push(LockVotersHistory(msg.sender, 1));
        
        hasVotedLock[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;
    }
    // -- -- -- Lock Sabha Against Voting ------

    function lockSabhaMemebrVotingAgainst(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedLock[_bill_id][msg.sender], "You had Voted");

        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
             voteCountForLockSabha[_bill_id].l_against_vote += 1;
             voteCountForLockSabha[_bill_id].total_vote += 1;
    
        lockVotersHistory[_bill_id].push(LockVotersHistory(msg.sender, 0));

        hasVotedLock[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;
    }

    // --- --- --- Rajya Sabha member Voting Favor --- --- 
     function rajyaSabhaMemebrVotingFavor(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedRajya[_bill_id][msg.sender], "You had Voted");

        if(isRajyaSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
        
        voteCountForRajyaSabha[_bill_id].r_favor_vote += 1;
        voteCountForRajyaSabha[_bill_id].total_vote += 1;
    
        rajyaVotersHistory[_bill_id].push(RajyaVotersHistory(msg.sender, 1));
        
        hasVotedRajya[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;
     }

     // ---- ---- ---- Rajya Sabha Against Voting ---- ---- ---- 

    function rajyaSabhaMemebrVotingAgainst(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedRajya[_bill_id][msg.sender], "You had Voted");

        if(isRajyaSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
        voteCountForRajyaSabha[_bill_id].r_against_vote +=1 ;
        voteCountForRajyaSabha[_bill_id].total_vote += 1;

        rajyaVotersHistory[_bill_id].push(RajyaVotersHistory(msg.sender, 0));

        hasVotedRajya[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;
    }

    // --- Vote Counting and Winner 
    function voteResult(uint _bill_id) public {
        require(msg.sender == Speaker, "You are not Speaker");

        if(voteCountForLockSabha[_bill_id].l_favor_vote > voteCountForLockSabha[_bill_id].l_against_vote
         && voteCountForRajyaSabha[_bill_id].r_favor_vote > voteCountForRajyaSabha[_bill_id].r_against_vote) {
            billResult[_bill_id] = "Pass";
        }else{
            billResult[_bill_id] = "Fail";
        }
        bill[_bill_id].status = BillStatus.Complete;
    }

    // --- --- --- Bill Result --- --- --- --- 
    function billResultandHistoyofVotes(uint _bill_id) public view  returns(string memory, LockVotersHistory [] memory,
     RajyaVotersHistory [] memory) {
        require(msg.sender !=  address(0), "Incorrect address");
        return (billResult[_bill_id],lockVotersHistory[_bill_id], rajyaVotersHistory[_bill_id]);
    }

    function closeBill(uint _bill_id) public {
        require(Speaker == msg.sender, "Only Speaker can close the bill");
        bill[_bill_id].status = BillStatus.Expire;
    }
}