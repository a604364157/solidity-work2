// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract Begging {
    // 合约拥有者地址
    address public owner;
    // 捐款事件
    event Donation(address indexed donor, uint256 amount);
    // 提现事件
    event Withdrawal(address indexed owner, uint256 amount);
    // 记录捐赠者及其捐款金额
    mapping(address => uint256) private donations;
    // 捐赠者列表
    address[] private donors;
    // 开始时间
    uint256 public immutable startTime;
    // 截止时间（部署后30天）
    uint256 public immutable endTime;

    constructor() {
        owner = msg.sender;
        startTime = block.timestamp;
        endTime = block.timestamp + 30 days;
    }

    /// @notice 捐款函数，任何人都可以向合约捐款
    function donate() external payable {
        require(block.timestamp >= startTime, 'Donation not started yet'); // 验证时间
        require(block.timestamp <= endTime, 'Donation period has ended');
        require(msg.value > 0, 'Donation must be greater than 0');
        if (donations[msg.sender] == 0) {
            donors.push(msg.sender); // 新捐赠者，添加到捐赠者列表
        }
        donations[msg.sender] += msg.value; // 记录捐款金额（单位wei）
        emit Donation(msg.sender, msg.value); // 触发捐款事件
    }

    /// @notice 查询指定捐赠者的捐款总额
    function getDonation(address donor) external view returns (uint256) {
        return donations[donor];
    }

    /// @notice 获取捐赠金额排名前3的捐赠者地址及其捐款金额
    /// @dev 因为只是测试，实际情况对于这种大运算需要考虑gas消耗问题，所有基本是将全量数据返回给前端处理
    /// 由于不能直接返回mapping给前端，可以采用事件日志，由前端监听事件获取数据
    function getTopDonors() external view returns (address[3] memory topAddr, uint256[3] memory topAmounts) {
        uint256 donorCount = donors.length;
        if (donorCount == 0) {
            return (topAddr, topAmounts); // 没有捐赠者，返回空数组
        }
        // 复制所有捐赠者地址和金额，用简单排序求前3
        address[] memory tempAddresses = donors;
        uint256[] memory tempAmounts = new uint256[](donorCount);

        for (uint256 i = 0; i < donorCount; i++) {
            tempAmounts[i] = donations[tempAddresses[i]];
        }

        // 冒泡排序（按捐赠金额从大到小排序）
        for (uint256 i = 0; i < donorCount; i++) {
            for (uint256 j = i + 1; j < donorCount; j++) {
                if (tempAmounts[j] > tempAmounts[i]) {
                    // 交换金额
                    uint256 tempAmount = tempAmounts[i];
                    tempAmounts[i] = tempAmounts[j];
                    tempAmounts[j] = tempAmount;

                    // 同时交换对应地址
                    address tempAddr = tempAddresses[i];
                    tempAddresses[i] = tempAddresses[j];
                    tempAddresses[j] = tempAddr;
                }
            }
        }

        // 取前3（或少于3的全部）
        uint256 limit = donorCount < 3 ? donorCount : 3;
        for (uint256 i = 0; i < limit; i++) {
            topAddr[i] = tempAddresses[i];
            topAmounts[i] = tempAmounts[i];
        }
    }

    /// @notice 提取捐款函数，仅合约拥有者可调用
    function withdraw() external {
        require(msg.sender == owner, 'Only owner can withdraw'); // 仅允许合约拥有者调用
        uint256 balance = address(this).balance;
        require(balance > 0, 'No funds to withdraw');

        (bool ok, ) = payable(owner).call{value: balance}(''); // 提取合约余额
        require(ok, 'Withdrawal failed');
        emit Withdrawal(owner, balance); // 触发提现事件
    }

    /// @notice 获取合约当前余额
    /// @return 当前合约余额
    function getBalance() external view returns (uint256) {
        return address(this).balance;
    }

    /// @notice 允许直接向合约发送以太币，无需调用 donate 函数
    receive() external payable {
        require(msg.value > 0, 'value is 0');
        donations[msg.sender] += msg.value; // 记录捐款金额（单位wei）
        emit Donation(msg.sender, msg.value); // 触发捐款事件
    }

    fallback() external payable {
        revert('Fallback: function does not exist');
    }
}
