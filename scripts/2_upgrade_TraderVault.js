const { ethers, upgrades } = require("hardhat");
require("dotenv").config();

// Fetch the address of the Trader Vault V1 contract
const vaultAddress = process.env.TRADER_VAULT_CONTRACT_ADDRESS;

async function main() {
  const TraderVaultV2 = await ethers.getContractFactory("TraderVaultV2");

  // Perform the upgrade
  const vault = await upgrades.upgradeProxy(vaultAddress, TraderVaultV2);
  await vault.waitForDeployment();
  console.log(
    `TraderVault contract upgraded to v2 at address:- ${await vault.getAddress()} `
  );
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
