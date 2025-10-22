// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import '@openzeppelin/contracts/token/ERC20/ERC20.sol';
import '@openzeppelin/contracts/access/Ownable.sol';

contract MyERC20 is ERC20, Ownable {
    constructor() ERC20('MyERC20', 'MYT') Ownable(msg.sender) {
        // 初始铸造 10000 个代币给合约部署者
        _mint(msg.sender, 10000 * 10 ** uint256(decimals()));
    }

    /**
     * @notice 增发代币,仅合约拥有者
     * @param to 接受代币地址
     * @param amount 增发数量
     */
    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }
}
