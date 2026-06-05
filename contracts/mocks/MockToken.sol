// // SPDX-License-Identifier: MIT
// pragma solidity 0.8.30;

// import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
// import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

// contract MockToken is ERC20, Ownable {
//     uint8 private decimals_;

//     constructor(
//         string memory _tokenName,
//         string memory _symbol,
//         uint256 _amount,
//         uint8 _decimals
//     ) ERC20(_tokenName, _symbol) Ownable(_msgSender()) {
//         decimals_ = _decimals;
//         _mint(_msgSender(), _amount);
//     }

//     // Override the decimals
//     function decimals() public view override returns (uint8) {
//         return decimals_;
//     }
// }
