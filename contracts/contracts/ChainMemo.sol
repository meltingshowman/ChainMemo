// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract ChainMemo {
    struct Memo {
        address from;
        address to;
        string subject;
        string body;
        bool read;
        uint256 timestamp;
    }

    Memo[] public memos;
    mapping(address => uint256[]) private inbox;
    mapping(address => uint256[]) private outbox;

    function send(address to, string calldata subject, string calldata body) external returns (uint256) {
        require(to != address(0), "Invalid recipient");
        uint256 id = memos.length;
        memos.push(Memo(msg.sender, to, subject, body, false, block.timestamp));
        inbox[to].push(id);
        outbox[msg.sender].push(id);
        return id;
    }

    function markRead(uint256 id) external {
        require(memos[id].to == msg.sender, "Not recipient");
        memos[id].read = true;
    }

    function getMemo(uint256 id) external view returns (Memo memory) {
        Memo memory m = memos[id];
        require(m.from == msg.sender || m.to == msg.sender, "Not party");
        return m;
    }

    function getInbox() external view returns (uint256[] memory) { return inbox[msg.sender]; }
    function getOutbox() external view returns (uint256[] memory) { return outbox[msg.sender]; }
    function getUnreadCount() external view returns (uint256 count) {
        uint256[] memory ids = inbox[msg.sender];
        for (uint256 i = 0; i < ids.length; i++) {
            if (!memos[ids[i]].read) count++;
        }
    }
    function totalMemos() external view returns (uint256) { return memos.length; }
}
