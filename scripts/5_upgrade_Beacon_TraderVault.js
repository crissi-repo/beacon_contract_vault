const { ethers } = require("hardhat");
require("dotenv").config();

const beaconAddress = process.env.UPGRADEABLE_BEACON_ADDRESS;

async function main() {
  console.log("Upgrade/Update to TraderVault");
  const TraderVaultV2 = await ethers.getContractFactory("TraderVaultV2");
  const upgradedLogic = await TraderVaultV2.deploy();
  await upgradedLogic.waitForDeployment();
  const newLogicAddress = await upgradedLogic.getAddress();
  console.log("TraderVault V2 deployed at:", newLogicAddress);

  const beacon = await ethers.getContractAt("TraderVaultBeacon", beaconAddress);
  const upgradeTx = await beacon.update(newLogicAddress);
  await upgradeTx.wait();
  console.log("Beacon upgraded to TraderVault V2.");
  // const upgradedImplementationAddress = await factory.getBeaconImplementation();
  // console.log("Upgraded Beacon implementation:", upgradedImplementationAddress);
}

main().catch((error) => {
  console.error("Deployment failed:", error);
  process.exit(1);
});
