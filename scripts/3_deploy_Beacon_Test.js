const { ethers, upgrades } = require("hardhat");
require("dotenv").config();
const initialOwner = process.env.OWNER_ADDRESS;

async function main() {
  //Deploy Vaultv1 contract 
  const Vaultv1 = await ethers.getContractFactory("Vaultv1");
  const vaultv1 = await Vaultv1.deploy();
  await vaultv1.waitForDeployment();
  console.log("Vaultv1 deployed to:", await vaultv1.getAddress());

  //Deploy Factory contract 
  const Factory = await ethers.getContractFactory("Factory");
  const factory = await Factory.deploy(
    await vaultv1.getAddress(),
    initialOwner
  );
  await factory.waitForDeployment();
  console.log("Factory deployed to:", await factory.getAddress());

  //Get the implementation address from the Factory contract
  const implementationFromFactory = await factory.getImplementation();
  console.log(
    "Implementation address from Factory:",
    implementationFromFactory
  );

  //Get the Beacon  address from the Factory contract
  const beaconFromFactory = await factory.getBeacon();
  console.log("Beacon address from Factory:", beaconFromFactory);

  //Call to create function to deploy a new Vault via Beacon Proxy
  const name = "MyVault";
  const vaLue = 1000;
  const vaultId = 1; // Example vault ID

  // Calling the `create` function from the Factory contract
  const tx = await factory.create(name, vaLue, vaultId);
  const receipt = await tx.wait();
  //console.log("Transaction mined. Receipt:", receipt);

  //Fetch the address of the Vault from the `vaults` mapping using `getVault`
  const vaultAddress = await factory.getVault(vaultId); // Get the Vault address at index `1`
  console.log("Vault address stored at index 1:", vaultAddress);

  //Interact with the Vault contract via its proxy address
  const vaultProxy = await ethers.getContractAt("Vaultv1", vaultAddress);
  console.log("Interacting with Vault Proxy at address:", vaultAddress);

  //Read vaLue from the Vault contract
  const currentValue = await vaultProxy.vaLue();
  console.log("Current vaLue in Vault:", currentValue.toString());

  //Call the `down` function on the Vault contract to decrement vaLue
  await vaultProxy.down();
  console.log("Called `down` function on the Vault");

  //Check the updated value
  const updatedValue = await vaultProxy.vaLue();
  console.log(
    "Updated vaLue in Vault after calling down:",
    updatedValue.toString()
  );

  //**********Update Testing*********** */
  console.log("Update to Valutv2")
  //Deploy the Vault v2 contract
  const VaultV2 = await ethers.getContractFactory("Vaultv2");
  const vaultV2 = await VaultV2.deploy();
  await vaultV2.waitForDeployment();

  const addr = await vaultV2.getAddress();
  console.log("Vaultv2 deployed to:", addr);


  const vaultBeacon = await ethers.getContractAt(
    "VaultBeacon",
    beaconFromFactory
  ); 
  const implementationAddressCurrent = await vaultBeacon.implementation();
  console.log(
    "Current/Existing implementation address from VaultBeacon:",
    implementationAddressCurrent
  );

  const owner= await vaultBeacon.owner();
  console.log(
    "Current Owner address from VaultBeacon:",
    owner
  );
  
  const tx1 = await vaultBeacon.update(addr);
  const receipt1 = await tx1.wait();
  console.log("VaultBeacon upgraded to VaultV2");

  // Check the current implementation address from the Beacon
  const implementationAddress = await vaultBeacon.implementation();
  console.log(
    "Current implementation address from VaultBeacon:",
    implementationAddress
  );
}

main();
