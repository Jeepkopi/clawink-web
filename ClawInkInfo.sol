// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

// ClawInk Info: logo, deskripsi, dan link token (semuanya opsional).
// Terpisah dari factory, jadi kontrak V6 tidak berubah.
// Hanya pembuat token yang bisa mengisi atau mengubah.

interface IClawInkFactory {
    function launches(address token) external view returns (address creator, address pool, uint256 positionId);
}

contract ClawInkInfo {
    struct Info {
        string description;
        string x;
        string telegram;
        string website;
        bytes logo; // gambar kecil, sudah dikecilkan oleh website
    }

    IClawInkFactory public immutable factory;
    mapping(address => Info) private infos;

    event InfoUpdated(address indexed token);

    constructor(address _factory) {
        factory = IClawInkFactory(_factory);
    }

    function setInfo(address token, Info calldata info) external {
        (address creator, , ) = factory.launches(token);
        require(creator == msg.sender, "not creator");
        require(bytes(info.description).length <= 280, "description too long");
        require(bytes(info.x).length <= 100, "x too long");
        require(bytes(info.telegram).length <= 100, "telegram too long");
        require(bytes(info.website).length <= 100, "website too long");
        require(info.logo.length <= 4096, "logo too big");
        infos[token] = info;
        emit InfoUpdated(token);
    }

    function getInfo(address token) external view returns (Info memory) {
        return infos[token];
    }
}
