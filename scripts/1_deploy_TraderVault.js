const { ethers, upgrades } = require('hardhat');
require("dotenv").config();

const owner = process.env.OWNER_ADDRESS;

async function main() {
    const TraderVault = await ethers.getContractFactory("TraderVault");
    const vault = await upgrades.deployProxy(
        TraderVault,
        [owner],
        { initializer: "initialize" }
    )
    await vault.waitForDeployment();
    console.log(`Trader Vault Address:- ${await vault.getAddress()} `);
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});