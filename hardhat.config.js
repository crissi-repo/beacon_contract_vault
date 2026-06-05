require("@nomicfoundation/hardhat-toolbox");
require("@openzeppelin/hardhat-upgrades");
require("@nomicfoundation/hardhat-verify");
require("dotenv").config();


const { DEPLOYER_PRIVATE_KEY, ALCHEMY_API_KEY, ETHERSCAN_API_KEY } = process.env;

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: {
    version: "0.8.30",
    settings: {
      optimizer: {
        enabled: true, // Enable the optimizer
        runs: 200      // Number of optimization runs
      }
    }
  },
  networks: {
    ethereum_sepolia: {
      url: `https://eth-sepolia.g.alchemy.com/v2/${ALCHEMY_API_KEY}`,
      chainId: 0xaa36a7,
      accounts: [DEPLOYER_PRIVATE_KEY],
    },
    ethereum_mainnet: {
      url: `https://eth-mainnet.g.alchemy.com/v2/${ALCHEMY_API_KEY}`,
      accounts: [DEPLOYER_PRIVATE_KEY],
    },
    ethereum_holesky: {
      url: `https://eth-holesky.g.alchemy.com/v2/${ALCHEMY_API_KEY}`,
      chainId: 17000,
      accounts: [DEPLOYER_PRIVATE_KEY],
    },
    hyperevm: {
      url: `https://hyperliquid-testnet.g.alchemy.com/v2/${ALCHEMY_API_KEY}`,
      accounts: [DEPLOYER_PRIVATE_KEY],
      chainId: 998,
    },
    hardhat: {
      chainId: 1337,
    },
  },
 etherscan: {
    apiKey: 'empty',
    customChains: [
      {
        network: "hyperevm",
        chainId: 998,
        urls: {
          apiURL: "https://testnet.purrsec.com/verify",
          browserURL: "https://testnet.purrsec.com/"
          // apiURL: "https://app.hyperliquid-testnet.xyz/api",
          // browserURL: "https://app.hyperliquid-testnet.xyz"
          //https://app.hyperliquid-testnet.xyz/
        }
      }
    ]
  },
  sourcify: {
    enabled: true,
  },
  // gasReporter: {
  //   enabled: (REPORT_GAS) ? true : false
  // }
};
// https://sourcify.parsec.finance/verify