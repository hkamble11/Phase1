// SPDX-License-Identifier: MIT

pragma solidity ^0.8.32;
// 1. Store and retrieve bytes.
// 2. Understand bytes32 and fixed-size data.
// 3. Generate hashes using keccak256.
// 4. Register documents with unique IDs.
// 5. Verify document integrity.
// 6. Add events and input validation.

contract documentHash {

    // state 
    uint public document_id = 1;
    // struct 
    struct Document{
        address ownerOfDocument;
        string documentName;
        bytes documentData;
        bytes32 documentHash;
        uint256 timeStamp;
    }
    // mapping 
    mapping(uint => Document) public document;
    mapping(uint => bool) public isAvailable;
    // function

    function createHash(string memory _document_name, string memory document_data) external {
        require(!isAvailable[document_id], "This id alreday availabe in the data base");

        document[document_id].ownerOfDocument = msg.sender;
        document[document_id].documentName = _document_name;
        document[document_id].documentData = bytes(document_data);

        document[document_id].documentHash = keccak256( document[document_id].documentData);
        document[document_id].timeStamp = block.timestamp;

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
    // calculateHash internal
    // validateDocument private

}