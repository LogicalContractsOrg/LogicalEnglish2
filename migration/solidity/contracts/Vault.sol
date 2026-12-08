// SPDX-License-Identifier: MIT
// A small collateral vault that reads a price feed.
// The translator translates deposit. It leaves borrow, which calls the feed
// (an external contract), as residue; the residue is filled in by hand in
// lps2/examples/migration/solidity/vault/vault_oracle.le.
pragma solidity ^0.8.20;

interface IPriceFeed {
    function latestPrice() external view returns (uint256);
}

contract Vault {
    IPriceFeed public feed;
    mapping(address account => uint256) public collateral;
    mapping(address account => uint256) public debt;

    error Undercollateralised(address account);

    constructor(IPriceFeed feed_) { feed = feed_; }

    function deposit(uint256 amount) external {
        collateral[msg.sender] += amount;
    }

    function borrow(uint256 amount) external {
        uint256 price = feed.latestPrice();
        if (collateral[msg.sender] * price < 2 * (debt[msg.sender] + amount)) {
            revert Undercollateralised(msg.sender);
        }
        debt[msg.sender] += amount;
    }
}
