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
    // Custom error
    error checkTheCampaignOnwer(address _add, string message);
    // Modifer 
    modifier campaignExist(uint _campaign_id) {
        require(campaign_ID > _campaign_id, "Sorry,this campaign id does not exist");
        _;
    }
    // Events 
    event Donate(uint indexed campaign_id, address indexed donerAddress);
    event CampaignCreated(uint indexed campaignId, address indexed creatorAddress);

    mapping(uint => Campaign) public campaign;
    mapping(uint => bool) public isCampaignExist;

    struct ContributerData {
        address contributerAddress;
        uint contributerAmount;
    }

    mapping(uint => mapping(address => ContributerData)) public contributerData;

    // Check the Campaign Details
    function checkCampaignDetails(uint _campaign_id) public view
    campaignExist(_campaign_id) returns(Campaign memory) {
        return campaign[_campaign_id];
    }

    // Create the campaign details 
    function createCampaign(string memory _name, uint _amountforCampaign, uint _timeLimitForCampaign)
     public {

        campaign[campaign_ID].campaignCreator = msg.sender;
        campaign[campaign_ID].campaignName = _name;
        campaign[campaign_ID].amountForCampaign = _amountforCampaign;
        campaign[campaign_ID].timeLimitForCampaign = _timeLimitForCampaign + block.timestamp;

        campaign[campaign_ID].status = CampaignStatus.Active;

        isCampaignExist[campaign_ID] = true;

        emit CampaignCreated(campaign_ID,  msg.sender);
        campaign_ID++;

    }

    // contribute in the campaign 
    function contribute(uint _campaign_id) public campaignExist(_campaign_id) payable {
        // Check 
        require(isCampaignExist[_campaign_id], "Campaign does not Exist");
        if(campaign[_campaign_id].status != CampaignStatus.Active) {
            revert("Campaign has ended");
        }
        if(campaign[_campaign_id].timeLimitForCampaign <= block.timestamp) { 
            revert ("The Funding Event is Ended");
        }
        
        if(campaign[_campaign_id].amountForCampaign !=  campaign[_campaign_id].storeCampaignAmount) {
            campaign[_campaign_id].storeCampaignAmount += msg.value;
        }else{
            campaign[_campaign_id].status = CampaignStatus.Ended;
        }
        // Contributer data 
        contributerData[_campaign_id][msg.sender].contributerAddress = msg.sender;
        contributerData[_campaign_id][msg.sender].contributerAmount += msg.value;

        /// 
        emit Donate(_campaign_id, msg.sender);
    } 
    // withdrawFunds
    function withdrawFunds(uint _campaign_id, uint _amount) public payable campaignExist(_campaign_id){  
        // Check 
        require(isCampaignExist[_campaign_id], "Campaign does not Exist");
        if(msg.sender != campaign[_campaign_id].campaignCreator) {
            revert checkTheCampaignOnwer(msg.sender, "You are not the Creator of this Campaign");
        }
        if(campaign[_campaign_id].status != CampaignStatus.Ended) {
            revert("Campaign still Gooing on, So You cna not withdral the Funds");
        }
        // Effect 
        campaign[_campaign_id].storeCampaignAmount -= _amount;
        // Interaction 
        (bool success,) = payable(msg.sender).call{value:msg.value}("");
        require(success, "Transfer Failed");

    }
    // claimRefund 
    function claimRefund(uint _campaign_id) public payable campaignExist(_campaign_id){
        // Check
        require(contributerData[_campaign_id][msg.sender].contributerAddress == msg.sender, "You data is not available ");
        if(msg.value > contributerData[_campaign_id][msg.sender].contributerAmount) {
            revert("Insufficient Balance");
        }
       if(campaign[_campaign_id].status == CampaignStatus.Ended) {
            revert("Campaign has ended now you can not get Refund you money this the Policy here");
        }
        // effect
        contributerData[_campaign_id][msg.sender].contributerAmount -= msg.value;
        campaign[_campaign_id].storeCampaignAmount -= msg.value;

        // intercation 
        (bool success,) = payable(msg.sender).call{value: msg.value}("");
        require(success, "Transfer failed");
    }

    // Creator of the campaign want to StopCampaign
    function stopCampaign(uint _campaign_id) public {
        require(campaign_ID > _campaign_id, "Id does not exist");
        require(campaign[_campaign_id].campaignCreator == msg.sender, "You are not the Creator");
        require(campaign[_campaign_id].status == CampaignStatus.Active,"Campaign already ended");
        campaign[_campaign_id].status = CampaignStatus.Ended;
    }
    // 
}