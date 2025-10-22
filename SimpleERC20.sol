// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/**
 * @title 
 * @author 
 * @notice 实现一个简单的 ERC20 代币合约。要求：
 * 1:合约包含以下标准 ERC20 功能
 * 2:balanceOf：查询账户余额
 * 3:transfer：转账
 * 4:approve 和 transferFrom：授权和代扣转账
 * 5:使用 event 记录转账和授权操作
 * 6:提供 mint 函数，允许合约所有者增发代币
 * 
 * 部署到Sepolia
 * 1: 复制到 Remix IDE (https://remix.ethereum.org/)
 * 2: 选择 Solidity 编译器，编译版本选择 0.8
 * 3: 编译合约 SimpleERC20.sol
 * 4: 连接 MetaMask 钱包，选择 Sepolia 测试网络
 * 5: 在 Remix 部署面板选择 SimpleERC20 合约，点击部署
 * 6: 部署后可以在 Remix 的 Deployed Contracts 面板与合约
 * 
 * 对于一个标准的 ERC20 代币合约，理论上只需要继承 OpenZeppelin 的 ERC20 实现即可，
 * 但为了展示基本原理，这里手动实现了 ERC20 的核心功能
 * 继承实现的合约见 MyERC20.sol
 */
contract SimpleERC20 {
    // 基本参数
    string public name = 'SimpleERC20';
    string public symbol = 'MMTK';
    uint8 public decimals = 18;
    uint256 public totalSupply;

    // 账户映射
    mapping(address => uint256) private balances;

    // 授权额度 allowance[owner][spender] = amount
    mapping(address => mapping(address => uint256)) private allowances;

    // 事件
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // 合约所有者
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    // 铸币函数，只有合约所有者可以调用
    function mint(address to, uint256 amount) public {
        require(msg.sender == owner, 'Only owner can mint');
        require(to != address(0), 'Invalid address');

        totalSupply += amount;
        balances[to] += amount;
        emit Transfer(address(0), to, amount);
    }

    // 查询余额
    function balanceOf(address account) public view returns (uint256) {
        return balances[account];
    }

    // 转账函数
    function transfer(address to, uint256 amount) public returns (bool) {
        require(to != address(0), 'Invalid address');
        require(balances[msg.sender] >= amount, 'Insufficient balance');

        balances[msg.sender] -= amount;
        balances[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    // 授权代扣额度
    function approve(address spender, uint256 amount) public returns (bool) {
        allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    // 查询授权额度
    function allowance(address ownerAddr, address spender) public view returns (uint256) {
        return allowances[ownerAddr][spender];
    }

    // 被授权的转账
    function transferFrom(address from, address to, uint256 amount) public returns (bool) {
        require(to != address(0), 'Invalid address');
        require(balances[from] >= amount, 'Insufficient balance');
        require(allowances[from][msg.sender] >= amount, 'Allowance exceeded');

        balances[from] -= amount;
        balances[to] += amount;
        allowances[from][msg.sender] -= amount;
        emit Transfer(from, to, amount);
        return true;
    }
}
