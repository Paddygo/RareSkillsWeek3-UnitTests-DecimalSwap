//Line 15
//Line 33,36: //What happens with the dust that we loose when rounding on the division? Should we add a withdraw function (onlyOwner) on this contract to collect this dust?
//Line 41
// SPDX-License-Identifier: (c) RareSkills
pragma solidity 0.8.28;

import {IERC20Metadata} from "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

contract DecimalSwap {
    using SafeERC20 for IERC20Metadata; // Why are we using the SafeERC20 for IERC20Metadata if the only 3 functions in Metadata are name, symbol, decimals? I understand using SafeErc20 for IERC20 that have transfer functions but here what is the point?

    IERC20Metadata public immutable tokenA;
    IERC20Metadata public immutable tokenB;

    constructor(address tokenA_, address tokenB_) {
        tokenA = IERC20Metadata(tokenA_);
        tokenB = IERC20Metadata(tokenB_);
    }

    function swapAtoB(uint256 amountIn) external {
        uint8 decimalsA = tokenA.decimals();
        uint8 decimalsB = tokenB.decimals();

        uint256 amountOut;

        if (decimalsA < decimalsB) {
            uint256 precisionFactor = 10 ** (decimalsB - decimalsA);
            amountOut = amountIn * precisionFactor;
        } else if (decimalsA > decimalsB) {
            uint256 precisionFactor = 10 ** (decimalsA - decimalsB);
            amountOut = amountIn / precisionFactor; //What happens with the dust that we loose when rounding on the division? Should we add a withdraw function (onlyOwner) on this contract to collect this dust?
        } else {
            amountOut = amountIn;
        }

        tokenA.safeTransferFrom(msg.sender, address(this), amountIn); // I would need an approval before doing the swap. Is it possible to integrate the approval directly on the function somehow, like an atomic transfer?
        tokenB.safeTransfer(msg.sender, amountOut);
    }

    function swapBtoA(uint256 amountIn) external {
        uint8 decimalsA = tokenA.decimals();
        uint8 decimalsB = tokenB.decimals();

        uint256 amountOut;

        if (decimalsB < decimalsA) {
            uint256 precisionFactor = 10 ** (decimalsA - decimalsB);
            amountOut = amountIn * precisionFactor;
        } else if (decimalsB > decimalsA) {
            uint256 precisionFactor = 10 ** (decimalsB - decimalsA);
            amountOut = amountIn / precisionFactor;
        } else {
            amountOut = amountIn;
        }

        tokenB.safeTransferFrom(msg.sender, address(this), amountIn);
        tokenA.safeTransfer(msg.sender, amountOut);
    }
}
