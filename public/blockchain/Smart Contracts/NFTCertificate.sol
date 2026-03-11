// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract NFTCertificate is ERC721URIStorage, Ownable {
    uint256 private _tokenIds;

    mapping(bytes32 => bool) private existingHashes;     // prevents duplicates
    mapping(uint256 => bytes32) private certificateHashes; // tokenId -> cert hash

    constructor() ERC721("BlockCertifyNFT", "BCERT") {}

    // Admin/Issuer mints to STUDENT
    function mintCertificate(
        address student,
        bytes32 certificateHash,
        string memory tokenURI
    ) external onlyOwner returns (uint256) {
        require(student != address(0), "Invalid student");
        require(!existingHashes[certificateHash], "Certificate already exists!");

        _tokenIds++;
        uint256 newItemId = _tokenIds;

        _safeMint(student, newItemId);
        _setTokenURI(newItemId, tokenURI);

        existingHashes[certificateHash] = true;
        certificateHashes[newItemId] = certificateHash;

        return newItemId;
    }

    function getCertificateHash(uint256 tokenId) external view returns (bytes32) {
        require(_exists(tokenId), "Token does not exist");
        return certificateHashes[tokenId];
    }

    function isCertificateStored(bytes32 hashId) external view returns (bool) {
        return existingHashes[hashId];
    }
}