// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

//import "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract VaultBeacon is Ownable, IBeacon {
    UpgradeableBeacon immutable beacon;

    address public vLogic; //blueprint

    constructor(address _vLogic, address _owner) Ownable(msg.sender) {
        beacon = new UpgradeableBeacon(_vLogic, address(this));
        vLogic = _vLogic;
        transferOwnership(tx.origin);
    }

    function update(address _vLogic) public onlyOwner {
        vLogic = _vLogic;
        beacon.upgradeTo(_vLogic);
    }

    function implementation() public view returns (address) {
        return beacon.implementation();
    }
}
