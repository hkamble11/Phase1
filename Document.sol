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
    uint public document_id;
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
    // function

    function createData(string memory _document_name, string memory document_data) public {
        document[document_id].ownerOfDocument = msg.sender;
        document[document_id].documentName = _document_name;
        document[document_id].documentData = bytes(document_data);

        document[document_id].documentHash = keccak256( document[document_id].documentData);
        document[document_id].timeStamp = block.timestamp;
    } 

    
}