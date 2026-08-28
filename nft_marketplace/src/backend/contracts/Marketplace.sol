// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

import "hardhat/console.sol";

contract Marketplace is ReentrancyGuard {

    // Variables
    address payable public immutable feeAccount; // the account that receives fees
    uint public immutable feePercent; // the fee percentage on sales 
    uint public itemCount; 

    struct Item {
        uint itemId;
        IERC721 nft;
        uint tokenId;
        uint price;
        address payable seller;
        bool sold;
    }

    // itemId -> Item
    mapping(uint => Item) public items;
    // mapping(address => uint[]) public userListings

    event Offered(
        uint itemId,
        address indexed nft,
        uint tokenId,
        uint price,
        address indexed seller
    );
    event Bought(
        uint itemId,
        address indexed nft,
        uint tokenId,
        uint price,
        address indexed seller,
        address indexed buyer
    );

    constructor(uint _feePercent) {   //Ask chatGPT --> Does this mean the amount this smart contract receives(feePercent)
        feeAccount = payable(msg.sender);
        feePercent = _feePercent;
    }

    // Make item to offer on the marketplace
    function makeItem(IERC721 _nft, uint _tokenId, uint _price) external nonReentrant {
        require(_price > 0, "Price must be greater than zero");
        // increment itemCount
        itemCount ++;
        // transfer nft
        _nft.transferFrom(msg.sender, address(this), _tokenId);
        // add new item to items mapping
        items[itemCount] = Item (
            itemCount,
            _nft,
            _tokenId,
            _price,
            payable(msg.sender),
            false
        );//q should we not add this item to an array so we can fetch a list of multiple listed items of a user

        //info Changes to make it better
        // Item storage item = items[itemCount];
        // item.itemId = itemCount;
        // item.nft = _nft;
        // item.tokenId = _tokenId;
        // item.price = _price;
        // item.seller = payable(msg.sender);
        // item.sold = false;

        // userListings[msg.sender].push(itemCount);

        // emit Offered event
        emit Offered(
            itemCount,
            address(_nft),
            _tokenId,
            _price,
            msg.sender
        );
    }

    function purchaseItem(uint _itemId) external payable nonReentrant {
        uint _totalPrice = getTotalPrice(_itemId);

        // fetch specific item on the mapping
        Item storage item = items[_itemId];

        require(_itemId > 0 && _itemId <= itemCount, "item doesn't exist");
        require(msg.value >= _totalPrice, "not enough ether to cover item price and market fee");
        require(!item.sold, "item already sold"); //require(item.sold == false)
        // pay seller and feeAccount
        item.seller.transfer(item.price); 
        feeAccount.transfer(_totalPrice - item.price);
        // update item to sold
        item.sold = true;
        // transfer nft to buyer
        item.nft.transferFrom(address(this), msg.sender, item.tokenId);
        // emit Bought event
        emit Bought(
            _itemId,
            address(item.nft),
            item.tokenId,
            item.price,
            item.seller,
            msg.sender
        );
    }
    function getTotalPrice(uint _itemId) view public returns(uint){
        return((items[_itemId].price*(100 + feePercent))/100);
    }

    //info MODIFICTAION
    // function getUserListing(address _user) public returns(item[] memory){
    //     uint[] memory listingIds = userListings[_user];
    //     Item[] memory UserItems = new item[](listings.length);

    //     for(var i = 0; i < listingsIds.length; i++){
    //         userItems[i] = items[listingIds[i]];//info the userItems array already has a fixed number so need to push but instead assign 
    //     }

    //     return UserItems;
    // }
}



                    // things to know
// Why do we deploy a project first after writing and testing the smart contract?
// How is the getTotalPrice calculated?
// why did we make the feeaccount immutable or any variable immutable
// why did we pass in the fee percent into the constructor as an argument
// Does the emit event mean that we can list new items on the market place 
// Does the makeItem function turn the listed item to an NFT 
// Why did we emit both events 
// why did we use indexed on the emit events 
// what exactly is the token URI

