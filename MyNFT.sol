// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import '@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol';
import '@openzeppelin/contracts/access/Ownable.sol';

/**
 * @title MyNFT
 * @author jiangjx
 * @notice 使用 Solidity 编写一个符合 ERC721 标准的 NFT 合约，并使用Sepolia测试网测试并验证
 * 
 * 1: 编写如下MyNFT合约
 * 2: 复制到remix.ethereum.org进行编译和部署
 * 3: 将项目的resources内文件上传到IPFS，获取tokenURI（我使用的pinata）
 * 4: 部署后，调用 mintNFT 方法铸造 NFT，传入接收者地址和 tokenURI
 * 5: 在 Etherscan 上查看交易记录和合约信息，验证 NFT 是否成功铸造
 * 
 * 我的理解，这个作业是用来熟悉 ERC721 标准和 NFT 铸造流程的
 * 我的整个测试过程是基于 Remix 和 Sepolia 测试网完成的
 * pinata是手动上传，没有编写脚本
 * 
 * 最终效果可见目录内效果图
 */
contract MyNFT is ERC721URIStorage, Ownable {
    uint256 private _tokenIds;

    constructor(string memory name, string memory symbol) ERC721(name, symbol) Ownable(msg.sender) {}

    /// @notice 铸造 NFT
    /// @param recipient 接收者地址
    /// @param tokenURI NFT 元数据链接（ipfs://...）
    function mintNFT(address recipient, string memory tokenURI) public onlyOwner returns (uint256) {
        _tokenIds++;
        uint256 newItemId = _tokenIds;

        _mint(recipient, newItemId);
        _setTokenURI(newItemId, tokenURI);

        return newItemId;
    }
}
