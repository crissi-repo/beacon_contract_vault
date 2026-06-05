const { ethers } = require("hardhat");
require("dotenv").config();

const initialOwner = process.env.OWNER_ADDRESS;

async function main() {
  //Deploy TraderVault logic contract (v1)
  const TraderVault = await ethers.getContractFactory("TraderVault");
  const vault = await TraderVault.deploy();
  await vault.waitForDeployment();
  const logicAddress = await vault.getAddress();
  console.log("TraderVault Implemenatation deployed to:", logicAddress);

  //Deploy TraderVaultFactory (which creates TraderVaultBeacon)
  const Factory = await ethers.getContractFactory("TraderVaultFactory");
  const factory = await Factory.deploy();
  await factory.waitForDeployment();
  const factoryAddress = await factory.getAddress();
  console.log("TraderVaultFactory deployed to:", factoryAddress);

  //Initialize the logicAddress
  const tx = await factory.initialize(logicAddress, initialOwner);
  const receipt = await tx.wait();

  //Get Beacon and Implementation
  const beaconAddress = await factory.getBeaconAddress();
  const implementationAddress = await factory.getBeaconImplementation();
  console.log("Beacon address:", beaconAddress);
  console.log("Beacon implementation:", implementationAddress);

  //Create a TraderVault instance via BeaconProxy
  const tx1 = await factory.createVault(
    initialOwner
  );
  await tx1.wait();
  console.log("TraderVault instance created.");

  //Retrieve the deployed instance address
  const vaultId = 0;
  const deployedVault = await factory.getVault(vaultId);
  console.log(
    `TraderVault proxy (vaultId: ${vaultId}) deployed at:`,
    deployedVault
  );

  //Interact with the deployed proxy
  const proxyInstance = await ethers.getContractAt("TraderVault", deployedVault);
  const state = await proxyInstance.currentState();
  console.log("Initial State:", state);


  //Update to New Implemenattaion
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
  const upgradedImplementationAddress = await factory.getBeaconImplementation();
  console.log("Upgraded Beacon implementation:", upgradedImplementationAddress);
}

main().catch((error) => {
  console.error("Deployment failed:", error);
  process.exit(1);
});
