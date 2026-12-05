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

    // Has Voted here
    mapping(uint => mapping(address => bool)) public hasVotedLock;
    mapping(uint => mapping(address => bool)) public hasVotedRajya;
    // . Events
    event Oppose(uint indexed bill_id, address indexed _address);
    event Favor(uint indexed bill_id, address indexed _address);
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
    error noMember(string reason, address caller);
    // . Constructor
    constructor() {Speaker = msg.sender;}

    // . Functions
    //  Authorization function 
    enum PermissionStatus {Allowed, NotAllowed, Pending}

    enum HouseType {LokSabha, RajyaSabha}

    uint public candidate_id;

    struct Permission {
        address candidateAddress;
        PermissionStatus status;
        HouseType house;
        uint id;
    }

    mapping(uint => Permission) public permission;
    mapping(address => bool) public hasRequestedPermission;

    // Candidate submits a request
    function askPermission(HouseType _house) public {
        require(!hasRequestedPermission[msg.sender], "You have already requested");
        require(!isLockSabha[msg.sender] && !isRajyaSabha[msg.sender],
            "Already Registered as MP");

        permission[candidate_id] = Permission({
            candidateAddress: msg.sender,
            status: PermissionStatus.Pending,
            house: _house,
            id: candidate_id
        });

        hasRequestedPermission[msg.sender] = true;
        candidate_id++;
    }

    // Speaker views a candidate
    function listCandidate(uint _candidateId) public view returns (Permission memory) {
        require(msg.sender == Speaker, "Only Speaker");
        require(_candidateId < candidate_id, "Candidate does not exist");
        return permission[_candidateId];
    }

    // Speaker approves or rejects
    function speakerDecision(uint _candidateId, uint _decision) public {
        require(msg.sender == Speaker, "Only Speaker");
        require(_candidateId < candidate_id, "Candidate does not exist");
        require(permission[_candidateId].status == PermissionStatus.Pending,
            "Request already processed");

        if (_decision == 1) {
            permission[_candidateId].status = PermissionStatus.Allowed;
        } else if (_decision == 0) {
            permission[_candidateId].status = PermissionStatus.NotAllowed;
        } else {
            revert("Wrong Input");
        }
    }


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
        require(billNumber > _bill_id && _bill_id > 0, "Bill does not exist");
        return bill[_bill_id];
    }

    // --------- Lock Sabha Memeber voting favor ------
    function lockSabhaMemebrVotingFavor(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedLock[_bill_id][msg.sender], "You had voted");
      
        if(isLockSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Lock Sabha ", msg.sender);
        }
             voteCountForLockSabha[_bill_id].l_favor_vote += 1;
             voteCountForLockSabha[_bill_id].total_vote += 1;
    
        lockVotersHistory[_bill_id].push(LockVotersHistory(msg.sender, 1));
        
        hasVotedLock[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;
        emit Favor(_bill_id, msg.sender);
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

        emit Oppose(_bill_id, msg.sender);

    }

    // --- --- --- Rajya Sabha member Voting Favor --- --- 
     function rajyaSabhaMemebrVotingFavor(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedRajya[_bill_id][msg.sender], "You had Voted");

        if(isRajyaSabha[msg.sender] != true) {
            revert noMember("You are not the MP of Rajya Sabha ", msg.sender);
        }
        
        voteCountForRajyaSabha[_bill_id].r_favor_vote += 1;
        voteCountForRajyaSabha[_bill_id].total_vote += 1;
    
        rajyaVotersHistory[_bill_id].push(RajyaVotersHistory(msg.sender, 1));
        
        hasVotedRajya[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;

        emit Favor(_bill_id, msg.sender);

     }

     // ---- ---- ---- Rajya Sabha Against Voting ---- ---- ---- 

    function rajyaSabhaMemebrVotingAgainst(uint _bill_id) public votingPeriodHadClosed(_bill_id){
        require(!hasVotedRajya[_bill_id][msg.sender], "You had Voted");

        if(isRajyaSabha[msg.sender] != true) {
            revert noMember("You are not the MP of rajya Sabha ", msg.sender);
        }
        voteCountForRajyaSabha[_bill_id].r_against_vote +=1 ;
        voteCountForRajyaSabha[_bill_id].total_vote += 1;

        rajyaVotersHistory[_bill_id].push(RajyaVotersHistory(msg.sender, 0));

        hasVotedRajya[_bill_id][msg.sender] = true;
        bill[_bill_id].status = BillStatus.Active;

        emit Oppose(_bill_id, msg.sender);

    }

    // --- Vote Counting and Winner 
    function voteResult(uint _bill_id) public {
        require(msg.sender == Speaker, "You are not Speaker");
        require(billNumber > _bill_id && _bill_id > 0, "Bill does not exist");
        require(bill[_bill_id].status == BillStatus.Introduce || bill[_bill_id].status == BillStatus.Active,
        "Bill already finalized");
        if(voteCountForLockSabha[_bill_id].l_favor_vote > voteCountForLockSabha[_bill_id].l_against_vote
         && voteCountForRajyaSabha[_bill_id].r_favor_vote > voteCountForRajyaSabha[_bill_id].r_against_vote) {
            billResult[_bill_id] = "Pass";
        }else{
            billResult[_bill_id] = "Fail";
        }

        bill[_bill_id].status = BillStatus.Complete;
    }

    // --- --- --- Bill Result --- --- --- 
    function billResultandHistoyofVotes(uint _bill_id) public view  returns(string memory, LockVotersHistory [] memory,
     RajyaVotersHistory [] memory) {
        require(billNumber > _bill_id && _bill_id > 0, "Bill does not exist");

        return (billResult[_bill_id],lockVotersHistory[_bill_id], rajyaVotersHistory[_bill_id]);
    }

    function closeBill(uint _bill_id) public {
        require(Speaker == msg.sender, "Only Speaker can close the bill");
        require(billNumber > _bill_id && _bill_id > 0, "Bill does not exist");
        require(bill[_bill_id].status == BillStatus.Introduce || bill[_bill_id].status == BillStatus.Active,
    "Bill already finalized");
        bill[_bill_id].status = BillStatus.Expire;
    }
}