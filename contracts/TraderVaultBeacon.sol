// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
import "@openzeppelin/contracts/proxy/beacon/IBeacon.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract TraderVaultBeacon is Ownable, IBeacon {
    UpgradeableBeacon immutable beacon;

    address public blueprint;

    constructor(address _libraryAddress) Ownable(_msgSender()) {
        beacon = new UpgradeableBeacon(_libraryAddress, address(this));
        blueprint = _libraryAddress;
        transferOwnership(tx.origin);
    }

    function update(address _libraryAddress) public onlyOwner {
        beacon.upgradeTo(_libraryAddress);
        blueprint = _libraryAddress;
    }

    function implementation() external view returns (address) {
        return beacon.implementation();
    }
}
