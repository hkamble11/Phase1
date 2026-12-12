// SPDX-License-Identifier: MIT

pragma solidity ^0.8.25;


contract referenceType {

    uint [] public list;

    function add(uint _add) public returns(uint[] memory) {
        list.push(_add);
        uint [] memory l = new uint[](list.length);
    }
    // 

}   