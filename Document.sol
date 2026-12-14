// SPDX-License-Identifier: MIT

pragma solidity ^0.8.32;

contract documentHash {
    // state 
    uint public document_id = 1;
    // enum
    enum DocumentAccess {Pending, Access, Denial}
    // struct 
    struct Document{
        address ownerOfDocument;
        string documentName;
        bytes documentData;
        bytes32 documentHash;
        uint256 timeStamp;
        DocumentAccess status;
    }
    // mapping 
    mapping(uint => Document) public document;
    mapping(uint => bool) public isAvailable;
  
    mapping(address => bool) public temporaryAccess;
    // function

    function createHash(string memory _document_name, string memory document_data) external {
        require(!isAvailable[document_id], "This id alreday available in the data base");

        document[document_id].ownerOfDocument = msg.sender;
        document[document_id].documentName = _document_name;
        document[document_id].documentData = bytes(document_data);

        document[document_id].documentHash = keccak256( document[document_id].documentData);
        document[document_id].timeStamp = block.timestamp;

        document[document_id].status = DocumentAccess.Denial;

        isAvailable[document_id]  = true;
        // -- 
        document_id++;
    } 
    function verifyDocument(uint documentID, string memory checkTheData) external view returns(string memory result, bool){
        require(isAvailable[documentID], "Id is not Available");

        if (keccak256(bytes(checkTheData)) != document[documentID].documentHash) {
            return ("Document is not valid", false);
        }else {
            return ("Document is valid", true);
        }
    }
    // getDocument
    function getDocument(uint documentID) external view returns(string memory , bytes32){
        return (document[documentID].documentName, document[documentID].documentHash);
    }

    // requestAccess 
    function requestAccess(uint documentID) public {
        require(isAvailable[documentID], "Id is not Available");
        document[document_id].status = DocumentAccess.Pending;

    }

    // Request for get permission 
    function requestPermission(uint documentID) public {
        require(isAvailable[documentID], "Id is not Availabe");

    }
    // getFullDocument 
    function getFullDocument(uint documentID) public view returns(Document memory){
        require(isAvailable[documentID], "Id is not Available");
        return document[documentID];
    }


}