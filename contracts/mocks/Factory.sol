// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import "@openzeppelin/contracts/proxy/beacon/UpgradeableBeacon.sol";
import "./VaultBeacon.sol";
import "./Vaultv1.sol";

contract Factory {

    mapping(uint256 => address) private vaults;
    event instanceCreated(address deployerContract);

    VaultBeacon immutable beacon;

    constructor(address _vLogic, address _owner) {
        beacon = new VaultBeacon(_vLogic, _owner);
    }

    function create(string calldata _name, uint256 _vaLue, uint256 x) external {
        BeaconProxy proxy = new BeaconProxy(address(beacon), 
            abi.encodeWithSelector(Vaultv1(address(0)).initialize.selector, _name, _vaLue)
        );
        vaults[x] = address(proxy);
        emit instanceCreated(address(proxy));
    }

    function getImplementation() public view returns (address) {
        return beacon.implementation();
    }

     function getBeacon() public view returns (address) {
        return address(beacon);
    }

     function getVault(uint256 x) public view returns (address) {
        return vaults[x];
    }


}