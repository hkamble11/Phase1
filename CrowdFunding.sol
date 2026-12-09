
// SPDX-License-Identifier: MIT

pragma solidity ^0.8.26;

contract CrowdFunding {

    uint public campaign_ID;

    enum CampaignStatus { Active, Ended }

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

    // Modifier
    modifier campaignExist(uint _campaign_id) {
        require(
            campaign_ID > _campaign_id,
            "Sorry, this campaign id does not exist"
        );
        _;
    }

    // Events
    event Donate(uint indexed campaign_id, address indexed donerAddress);
    event CampaignCreated(uint indexed campaignId, address indexed creatorAddress);
    event CampaignStopped(uint indexed campaignId);
    event FundsWithdrawn(uint indexed campaignId, uint amount);
    event RefundClaimed(uint indexed campaignId, address indexed contributor, uint amount);

    // Campaign mappings
    mapping(uint => Campaign) public campaign;
    mapping(uint => bool) public isCampaignExist;

    // Remaining funding amount
    mapping(uint => uint) public remainingAmount;

    struct ContributerData {
        address contributerAddress;
        uint contributerAmount;
    }

    // Multiple contributors per campaign
    mapping(uint => mapping(address => ContributerData)) public contributerData;

    // Check campaign details
    function checkCampaignDetails(uint _campaign_id)
        public
        view
        campaignExist(_campaign_id)
        returns(Campaign memory)
    {
        return campaign[_campaign_id];
    }

    // Create campaign
    function createCampaign(
        string memory _name,
        uint _amountforCampaign,
        uint _timeLimitForCampaign
    ) public {

        require(_amountforCampaign > 0, "Target must be greater than zero");
        require(_timeLimitForCampaign > 0, "Invalid time limit");

        campaign[campaign_ID].campaignCreator = msg.sender;
        campaign[campaign_ID].campaignName = _name;
        campaign[campaign_ID].amountForCampaign = _amountforCampaign;
        campaign[campaign_ID].timeLimitForCampaign =
            _timeLimitForCampaign + block.timestamp;

        campaign[campaign_ID].status = CampaignStatus.Active;

        remainingAmount[campaign_ID] = _amountforCampaign;
        isCampaignExist[campaign_ID] = true;

        emit CampaignCreated(campaign_ID, msg.sender);

        campaign_ID++;
    }

    // Contribute to campaign
    function contribute(uint _campaign_id)
        public
        payable
        campaignExist(_campaign_id)
    {
        // Checks
        require(isCampaignExist[_campaign_id], "Campaign does not exist");

        require(
            campaign[_campaign_id].status == CampaignStatus.Active,
            "Campaign has ended"
        );

        require(
            campaign[_campaign_id].timeLimitForCampaign > block.timestamp,
            "Funding deadline has passed"
        );

        require(msg.value > 0, "Contribution must be greater than zero");

        require(
            msg.value <= remainingAmount[_campaign_id],
            "Contribution exceeds remaining amount"
        );

        // Effects
        remainingAmount[_campaign_id] -= msg.value;

        campaign[_campaign_id].storeCampaignAmount += msg.value;

        contributerData[_campaign_id][msg.sender].contributerAddress = msg.sender;

        contributerData[_campaign_id][msg.sender].contributerAmount += msg.value;

        // Event
        emit Donate(_campaign_id, msg.sender);
    }

    // Withdraw funds
    function withdrawFunds(uint _campaign_id, uint _amount)
        public
        campaignExist(_campaign_id)
    {
        // Checks
        require(isCampaignExist[_campaign_id], "Campaign does not exist");

        if (msg.sender != campaign[_campaign_id].campaignCreator) {
            revert checkTheCampaignOnwer(
                msg.sender,
                "You are not the creator of this campaign"
            );
        }

        require(
            campaign[_campaign_id].status == CampaignStatus.Ended,
            "Campaign is still active"
        );

        require(_amount > 0, "Invalid withdrawal amount");

        require(
            _amount <= campaign[_campaign_id].storeCampaignAmount,
            "Insufficient campaign balance"
        );

        // Effects
        campaign[_campaign_id].storeCampaignAmount -= _amount;

        // Interaction
        (bool success,) = payable(msg.sender).call{value: _amount}("");

        require(success, "Transfer failed");

        emit FundsWithdrawn(_campaign_id, _amount);
    }

    // Claim refund
    function claimRefund(uint _campaign_id, uint _amount)
        public
        campaignExist(_campaign_id)
    {
        // Checks
        require(
            contributerData[_campaign_id][msg.sender].contributerAmount > 0,
            "You have not contributed"
        );

        require(_amount > 0, "Invalid refund amount");

        require(
            _amount <= contributerData[_campaign_id][msg.sender].contributerAmount,
            "Insufficient contribution balance"
        );

        require(
            campaign[_campaign_id].status == CampaignStatus.Active,
            "Campaign has ended; refunds are disabled"
        );

        // Effects
        contributerData[_campaign_id][msg.sender].contributerAmount -= _amount;

        campaign[_campaign_id].storeCampaignAmount -= _amount;

        remainingAmount[_campaign_id] += _amount;

        // Interaction
        (bool success,) = payable(msg.sender).call{value: _amount}("");

        require(success, "Refund transfer failed");

        emit RefundClaimed(_campaign_id, msg.sender, _amount);
    }

    // Creator stops campaign
    function stopCampaign(uint _campaign_id)
        public
        campaignExist(_campaign_id)
    {
        require(
            campaign[_campaign_id].campaignCreator == msg.sender,
            "You are not the creator"
        );

        require(
            campaign[_campaign_id].status == CampaignStatus.Active,
            "Campaign already ended"
        );

        campaign[_campaign_id].status = CampaignStatus.Ended;

        emit CampaignStopped(_campaign_id);
    }
}
