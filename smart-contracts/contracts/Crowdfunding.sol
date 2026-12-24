// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Crowdfunding {
    struct Campaign {
        uint256 id;
        address creator;
        uint256 target;
        uint256 deadline;
        uint256 amountRaised;
        bool withdrawn;
        string title;
    }

    Campaign[] public campaigns;
    uint256 public campaignCount;

    event CampaignCreated(uint256 id, address creator, uint256 target, uint256 deadline, string title);
    event Contributed(uint256 campaignId, address contributor, uint256 amount);
    event FundsWithdrawn(uint256 campaignId, uint256 amount);

    function createCampaign(uint256 _target, uint256 _deadline, string memory _title) public {
        require(_target > 0, "Target must be greater than 0");
        require(_deadline > block.timestamp, "Deadline must be in the future");

        campaignCount++;
        campaigns.push(Campaign({
            id: campaignCount,
            creator: msg.sender,
            target: _target,
            deadline: _deadline,
            amountRaised: 0,
            withdrawn: false,
            title: _title
        }));

        emit CampaignCreated(campaignCount, msg.sender, _target, _deadline, _title);
    }

    function contribute(uint256 _campaignId) public payable {
        require(_campaignId > 0 && _campaignId <= campaignCount, "Invalid campaign ID");
        Campaign storage campaign = campaigns[_campaignId - 1];
        require(block.timestamp < campaign.deadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than 0");

        campaign.amountRaised += msg.value;
        emit Contributed(_campaignId, msg.sender, msg.value);
    }

    function withdrawFunds(uint256 _campaignId) public {
        require(_campaignId > 0 && _campaignId <= campaignCount, "Invalid campaign ID");
        Campaign storage campaign = campaigns[_campaignId - 1];
        require(msg.sender == campaign.creator, "Only creator can withdraw");
        require(block.timestamp >= campaign.deadline, "Campaign not ended yet");
        require(campaign.amountRaised >= campaign.target, "Target not reached");
        require(!campaign.withdrawn, "Funds already withdrawn");

        campaign.withdrawn = true;
        payable(msg.sender).transfer(campaign.amountRaised);
        emit FundsWithdrawn(_campaignId, campaign.amountRaised);
    }

    function getCampaigns() public view returns (Campaign[] memory) {
        return campaigns;
    }

    function getCampaign(uint256 _campaignId) public view returns (Campaign memory) {
        require(_campaignId > 0 && _campaignId <= campaignCount, "Invalid campaign ID");
        return campaigns[_campaignId - 1];
    }
}