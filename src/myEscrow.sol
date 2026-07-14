//SPDX-License-Identifier:MIT

pragma solidity ^0.8.20;

import {IERC20} from "./interfaces/IERC20.sol";

//status should show pending,paid,not paid 
contract Escrow{

 
    address public immutable buyer;
    address public immutable seller;
    IERC20 public immutable token;
    
    uint256 public amount;

    uint256 public deadline;



    enum State{ AWAITING_PAYMENT,PENDING,PAID,REFUNDED}

    State public state;

    event Deposited(address indexed Buyer, uint256 amount, uint256 timestamp);
    event Released( address indexed sender, uint256 amount, uint256 timestamp);
    event Refunded(address indexed buyer, uint256 amount, uint256 timestamp);

    // So turns out i can take this in two ways i can make the msg.sender to be the buyer or just pass and address for the buyer
    //ill take it the buyer being deployer cause 

    constructor(address _buyer, address _seller,address _tokenaddress, uint256 _duration){
       require( _duration > 0,"Duration must be greater than Zero !!");
       buyer=_buyer;
       seller=_seller;
       token=IERC20(_tokenaddress);
       deadline=block.timestamp + _duration;
       state=State.AWAITING_PAYMENT;
    }
    //buyer 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4
    //Seller 0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2


    modifier onlyBuyer(){
        require(msg.sender==buyer," Only Buyer Can Call this function please ");
        _;
    }

    modifier inState(State _expected){
       require(state == _expected," this is not a  valid State");
       _;
    }

    function deposit(uint256 _amount) external  onlyBuyer inState(State.AWAITING_PAYMENT){
      //require(msg.value != 0,"Amount must be greater than Zero !!");
      amount=_amount;

      state= State.PENDING;
      
      require(token.transferFrom(buyer,address(this),amount),"transfer failed");
      emit Deposited(msg.sender,amount,block.timestamp);
    }


    function release() external onlyBuyer inState(State.PENDING){
      uint256 payout=amount;
      state=State.PAID;

      //(bool success,)=payable(seller).call{value: payout}("");
      //require(success,"TransferFailed");
      require(token.transfer(seller,payout),"Transfer Failed");

      emit Released(seller, payout,block.timestamp);

    }

    function refund() external onlyBuyer inState(State.PENDING){
      require(block.timestamp >= deadline,"Time hasnt reached yet");

      uint256 payout= amount;

      state=State.REFUNDED;

      require(token.transfer(buyer,payout),"Transfer Failed");
      emit Refunded(msg.sender,payout, block.timestamp);

    }

    // escrow created as 0xCe71536bdF17292ca9e783267E677345D2da32E1,https://sepolia.etherscan.io/address/0xce71536bdf17292ca9e783267e677345d2da32e1


}