# TraderVault

This contract demonstrates deployment using the **Beacon Upgradeable** logic pattern — all proxy instances share one beacon, so upgrading the beacon upgrades every vault at once.

This repository includes the TraderVault contract, test scripts, and deployment script.

## Getting Started

Follow the instructions below to set up and use the smart contracts on your local development environment.

### Prerequisites

Before you begin, ensure you have the following installed:

- [Node.js](https://nodejs.org/) (LTS version recommended)
- [npm](https://www.npmjs.com/) (Node.js package manager)
- [Hardhat](https://hardhat.org/) (Ethereum development environment)

### Installation

1. Clone the repository to your local machine:

2. Change into the project directory:

3. Install project dependencies:

   ```bash
   npm install
   ```
4. Change the name of `sample.env` to `.env`

5. Fill the missing values in the `.env` file

### Running Tests

To run the test cases for the smart contracts, use the following command:

```bash
npx hardhat test
```

### Compiling Contracts

Compile the smart contracts with the following command:

```bash
npx hardhat compile
```

### Deployment

Deploy the smart contracts to a specific network using the deployment script. Replace `<network_name>` with the desired network name (e.g., "sepolia," "goerli").

```bash
npx hardhat run scripts/1_deployERC20USDC.js --network hardhat
```

### Contract Verification

The contract will be verified using the Etherscan API. Replace `<network_name>` with the desired network name (e.g., "sepolia,")and contract_address with the contract address to verify.

```bash
npx hardhat verify --network <network_name> <contract_address> "arg1" "arg2" "arg3"
```

### Environment Configuration

Make sure to set up your environment variables. Create a `.env` file and add the following variables:

```
DEPLOYER_PRIVATE_KEY=
#Contract Parameters For Watt2Trade
TRADER_VAULT_CONTRACT_ADDRES =  
UPGRADEABLE_BEACON_ADDRESS = 
ALCHEMY_API_KEY=
#For Etherscan verification
ETHERSCAN_API_KEY=


```
### Contract Upgrade

The contract can be upgraded using the following script.Replace `<network_name>` with the desired network name (e.g., "sepolia," "goerli").

Note : Please update the `TRADER_VAULT_CONTRACT_ADDRES`  in the `.env`  before upgrading.

```bash
npx hardhat run --network <network_name> scripts/2_upgradeTraderVaultjs
```
## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.



