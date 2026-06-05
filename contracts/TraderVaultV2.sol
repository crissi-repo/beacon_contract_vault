// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/utils/ReentrancyGuardUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/utils/PausableUpgradeable.sol";
import "@openzeppelin/contracts/interfaces/IERC20.sol";
import "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";

contract TraderVaultV2 is Initializable,
    ReentrancyGuardUpgradeable,
    PausableUpgradeable {
    enum State {
        IDLE,
        OPEN,
        LIVE,
        SETTLEMENT,
        CLOSED
    }

    State public currentState;
    address public owner;
    uint256 public vaultSize;

    uint256 public baseAmount;
    uint256 public minimumDeposit;

    uint256 public nextCycleId;
    uint256 public nextAssetId;
    uint256 public nextInvestorId;

    // Mappings
    mapping(uint256 => address[]) public cycleInvestors; // List of investors per cycle
    mapping(address => uint256) public shares; // Shares per investor in current cycle

    // Structs
    struct Asset {
        uint256 id;
        string symbol;
        address tokenAddress;
    }

    struct Cycle {
        uint256 cycleId;
        uint256 assetId;
        uint256 totalDeposit;
        uint256 totalPnL;
        bytes32 whitelistRoot;
        uint256 startTime;
        uint256 endTime;
    }

    mapping(uint256 => Asset) public assets; // Mapping of assetId to Asset struct
    mapping(uint256 => Cycle) public cycles; // Mapping of cycleId to Cycle struct

    // Events
    event Deposit(uint256 cycleId, address investor, uint256 amount);
    event Withdraw(uint256 cycleId, address investor, uint256 amount);
    event CycleStarted(uint256 cycleId, uint256 assetId, uint256 startTime, uint256 endTime);
    event CycleSettled(uint256 cycleId, int256 pnl);
    event AssetCreated(uint256 assetId, string symbol, address tokenAddress);
    event WhitelistRootUpdated(bytes32 newWhitelistRoot);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    modifier onlyDuringOpenState() {
        require(currentState == State.OPEN, "Cycle must be OPEN");
        _;
    }

    modifier cycleEnded(uint256 _cycleId) {
        require(block.timestamp >= cycles[_cycleId].endTime, "Cycle has not ended yet");
        _;
    }

   /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address _owner) external initializer {
        __ReentrancyGuard_init();
        __Pausable_init();

        owner = _owner;
        currentState = State.IDLE;
    }

    // Add an asset to the contract
    function addAsset(string memory _symbol, address _tokenAddress) external onlyOwner {
        uint256 assetId = nextAssetId++;
        assets[assetId] = Asset({id: assetId, symbol: _symbol, tokenAddress: _tokenAddress});
        emit AssetCreated(assetId, _symbol, _tokenAddress);
    }

    // Initialize a new cycle
    function initializeCycle(uint256 _minimumDeposit, uint256 _baseAmount, uint256 _assetId) external onlyOwner {
        require(currentState == State.IDLE, "State must be idle");
        require(assets[_assetId].tokenAddress != address(0), "Asset does not exist");

        uint256 cycleId = nextCycleId++;
        Cycle storage newCycle = cycles[cycleId];
        newCycle.cycleId = cycleId;
        newCycle.assetId = _assetId;
        newCycle.startTime = block.timestamp;
        newCycle.endTime = 0;

        baseAmount = _baseAmount;
        minimumDeposit = _minimumDeposit;

        currentState = State.OPEN;

        emit CycleStarted(cycleId, _assetId, block.timestamp, newCycle.endTime);
    }

    // Deposit into the cycle
    function deposit(uint256 _amount) external payable onlyDuringOpenState nonReentrant {
        uint256 cycleId = nextCycleId - 1; // Reference the current cycle
        Cycle storage cycle = cycles[cycleId];
        Asset storage asset = assets[cycle.assetId];

        require(block.timestamp < cycle.endTime, "Cycle has ended");

        // Transfer the deposit amount to the contract
        IERC20(asset.tokenAddress).transferFrom(msg.sender, address(this), _amount);

        // Update the total deposit and shares for the investor
        cycle.totalDeposit += _amount;
        shares[msg.sender] += _amount;

        if (shares[msg.sender] == _amount) {
            cycleInvestors[cycleId].push(msg.sender); // Add investor to cycle
        }

        vaultSize += _amount;
        emit Deposit(cycleId, msg.sender, _amount);
    }

    // Withdraw from the cycle
    function withdraw(uint256 _cycleId, uint256 _amount) external nonReentrant cycleEnded(_cycleId) {
        Cycle storage cycle = cycles[_cycleId];
        Asset storage asset = assets[cycle.assetId];

        require(shares[msg.sender] >= _amount, "Insufficient shares to withdraw");

        // Update shares and total deposit
        shares[msg.sender] -= _amount;
        cycle.totalDeposit -= _amount;

        // Transfer the funds to the investor
        IERC20(asset.tokenAddress).transfer(msg.sender, _amount);

        emit Withdraw(_cycleId, msg.sender, _amount);
    }

    // Settle the cycle after it ends, calculating PnL and updating the cycle
    function settleCycle(uint256 _cycleId, bytes32 _whitelistRoot, int256 _pnl) external onlyOwner {
        Cycle storage cycle = cycles[_cycleId];
        cycle.whitelistRoot = _whitelistRoot;
        cycle.totalPnL = uint256(_pnl);
        currentState = State.SETTLEMENT;
        emit CycleSettled(_cycleId, _pnl);
    }

    // Reset the data for a new cycle (deposits, shares, and investors list)
    function resetCycleData(uint256 _cycleId) internal {
        Cycle storage cycle = cycles[_cycleId];
        cycle.endTime = block.timestamp;
        
        // Clear investors and shares for the next cycle
        for (uint256 i = 0; i < cycleInvestors[_cycleId].length; i++) {
            address investor = cycleInvestors[_cycleId][i];
            delete shares[investor];
        }

        delete cycleInvestors[_cycleId];
    }

    // Verify Merkle proof for whitelist claims
    function verifyClaim(address _user, uint256 _tokenCount, bytes32[] calldata _whitelistProof) public view returns (bool) {
        bytes32 leaf = keccak256(abi.encodePacked(_user, _tokenCount));
        return MerkleProof.verify(_whitelistProof, cycles[nextCycleId - 1].whitelistRoot, leaf);
    }

    // Pause the contract (only callable by the owner)
    function pause() external onlyOwner {
        _pause();
    }

    // Unpause the contract (only callable by the owner)
    function unpause() external onlyOwner {
        _unpause();
    }

    // Get cycle details
    function getCycleDetails(uint256 _cycleId) external view returns (uint256 cycleId, uint256 assetId, uint256 totalDeposit, uint256 totalPnL, uint256 startTime, uint256 endTime) {
        Cycle storage cycle = cycles[_cycleId];
        return (cycle.cycleId, cycle.assetId, cycle.totalDeposit, cycle.totalPnL, cycle.startTime, cycle.endTime);
    }

    // Get investor shares for a cycle
    function getInvestorShares(address _investor) external view returns (uint256) {
        return shares[_investor];
    }

    // Get asset details
    function getAssetDetails(uint256 _assetId) external view returns (string memory symbol, address tokenAddress) {
        Asset storage asset = assets[_assetId];
        return (asset.symbol, asset.tokenAddress);
    }
}
