// SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

contract CrowdFunding { 

    uint public campaign_ID;
    
    enum CampaignStatus {Ongoing, Active, Ended}

    struct Campaign {
        address campaignCreator;
        string campaignName;
        uint amountForCampaign;
        uint timeLimitofCampaign;
        CampaignStatus status;
    }
    modifier campaignExist(uint _campaign_id) {
        require(campaign_ID <  _campaign_id, "Sorry,this campaign id does not exist");
        _;
    }
    // Events 
    event Donate(uint indexed campaign_id, address indexed donerAddress);
    event CampaignCreated(uint indexed creator, address indexed creatorAddress);

    mapping(uint => Campaign) public campaign;
    mapping(uint => bool) public isCampaignExist;

    // Check the Campaign Details
    function checkCampaignDetails(uint _campaign_id) public 
    campaignExist(_campaign_id) returns(Campaign memory) {
        return campaign[_campaign_id];
    }

    function createCampaign(uint _campaign_id) public {

    }

}