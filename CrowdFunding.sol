// SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

contract CrowdFunding { 
    uint public campaign_ID;
    enum CampaignStatus {Active, Ended}
    struct Campaign {
        address campaignCreator;
        string campaignName;
        uint amountForCampaign;
        uint timeLimitForCampaign;
        uint storeCampaignAmount;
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
    function checkCampaignDetails(uint _campaign_id) public view
    campaignExist(_campaign_id) returns(Campaign memory) {
        return campaign[_campaign_id];
    }

    // Create the campaign details 
    function createCampaign(string memory _name, uint _amountforCampaign, uint _timeLimitForCampaign)
     public {
        require(address(0) != campaign[campaign_ID].campaignCreator, "Not Valid");

        campaign[campaign_ID].campaignCreator = msg.sender;
        campaign[campaign_ID].campaignName = _name;
        campaign[campaign_ID].amountForCampaign = _amountforCampaign;
        campaign[campaign_ID].timeLimitForCampaign = _timeLimitForCampaign + block.timestamp;

        campaign[campaign_ID].status = CampaignStatus.Active;

        isCampaignExist[campaign_ID] = true;

        campaign_ID++;

    }

    // contribute in the campaign 
    function contribute(uint _campaign_id) public campaignExist(_campaign_id) payable {
        // Check 
        require(isCampaignExist[_campaign_id], "Campaign does not Exist");
        if(campaign[_campaign_id].status != CampaignStatus.Active) {
            revert("Campaign has ended");
        }
        if(campaign[_campaign_id].timeLimitForCampaign > block.timestamp) { 
            revert ("The Funding Event is Ended");
        }
        
        if(campaign[_campaign_id].amountForCampaign !=  campaign[_campaign_id].storeCampaignAmount) {
            campaign[_campaign_id].storeCampaignAmount += msg.value;
        }else{
            campaign[_campaign_id].status = CampaignStatus.Ended;
        }
       
    } 
}