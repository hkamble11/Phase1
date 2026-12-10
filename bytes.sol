// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract HashPractice {

bytes public data;
bytes32 public storedHash;
bytes32 public previousHash;

function storeData(string memory _data) public {
   data = bytes(_data);
    }

function generateHash() public {
     previousHash = storedHash;
    storedHash = keccak256(data);
}

function getHash() public view returns (bytes32) {
    return storedHash;
    }

function justPreviousHash() public view returns(bytes32){
    return previousHash;
 }

}

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

contract encodedD {

    bytes public hhh;

    // --
    function encodeData(uint _a, uint _b) public {
        hhh =  abi.encode(_a, _b);
    }
   
    // --- 
    
}