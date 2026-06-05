// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import "@openzeppelin/contracts/proxy/beacon/BeaconProxy.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

import "./TraderVaultBeacon.sol";
import "./TraderVault.sol";

contract TraderVaultFactory is Initializable, OwnableUpgradeable {
    TraderVaultBeacon public vaultBeacon;
    uint256 public vaultCounter;

    mapping(uint256 => address) private vaults;

    event InstanceCreated(address indexed trader, address indexed vaultAddress);

    function initialize(address _libraryAddress, address _owner) public initializer {
        __Ownable_init(_owner);
        vaultBeacon = new TraderVaultBeacon(_libraryAddress);
        //transferOwnership(_owner);
    }

    function createVault(address owner) external {
        BeaconProxy proxy = new BeaconProxy(
            address(vaultBeacon),
            abi.encodeWithSelector(
                TraderVault(address(0)).initialize.selector,
                owner
            )
        );

        vaults[vaultCounter] = address(proxy);

        emit InstanceCreated(msg.sender, address(proxy));
        vaultCounter++;
    }

    function getVault(uint256 vaultId) external view returns (address) {
        return vaults[vaultId];
    }

    function getBeaconImplementation() external view returns (address) {
        return vaultBeacon.implementation();
    }

    function getBeaconAddress() external view returns (address) {
        return address(vaultBeacon);
    }
}
