//SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract bankProject1 {
    error FEEIsLow(uint256 _userFee);

    address public immutable bankOwner;
    uint256 public constant FEE = 1e18;
    uint public totalFee;
    struct accounts {
        string name;
        uint256 accountBalance;
        address accountAddress;
        bool accountStatus;
        // bytes bvn;
    }

    uint256 public totalAmountInBank;
    
    //mapping key address to the value accounts
    mapping (address => accounts) public differentAccounts;
    //1. bank can create different bank accounts
    //caller of this function is the account creator

    //constructor
    //set bank owner
    constructor (address _owner) {
        bankOwner = _owner;
    }

    //Create modifier
    modifier onlyBankOwner (address _owner) {
        require(bankOwner == _owner, "Baba you are not the bank owner joor");
        _;
    }
    function createAccount(string memory _name) public payable onlyBankOwner(bankOwner){
        //check
        if(msg.value < FEE){
            revert FEEIsLow(msg.value);
        }
        totalFee += msg.value;
        
        //User can't create account unless he is a bank owner
        require(msg.sender == bankOwner, "Go and meet the bank owner to create an account for you");
        differentAccounts[msg.sender] = accounts({
            name: _name,
            accountBalance: 0,
            accountAddress: msg.sender,
            accountStatus: true
        });

    }

    //2. user deposit money into different bank accounts
        //the function has to be a payable function because you want to put money for the user, we want the contract to collect and store money.
        //msg.value will be used

    function userDeposit() public payable {
        require(msg.value > 0, "You must send more than zero amount to the bank");
        //User will first pull out his bank account
        differentAccounts[msg.sender].accountBalance = differentAccounts[msg.sender].accountBalance + msg.value;

        // totalAmountInBank = totalAmountInBank + msg.value;
        totalAmountInBank += msg.value;
    }

    //3. owner of account can withdraw money from an account
    function userWithdraw(uint256 amount) public {
        //First, you must use a payable address
        //CEI - Check -> Effect -> Interaction
        //EFFECT
        differentAccounts[msg.sender].accountBalance = differentAccounts[msg.sender].accountBalance - amount;
        //INTERACTION
        (bool isWithdrawn, ) = payable(msg.sender).call{value: amount}("");
        require(isWithdrawn, "it is cancelled joor");

        totalAmountInBank -= amount;
    }

    //4. owner A can transfer to owner B
    function transferMoney(address _to, uint256 amount) public {
        //CHECKS 
        require(differentAccounts[msg.sender].accountBalance >= amount, "Insufficient funds");
        require(differentAccounts[msg.sender].accountStatus == true, "Account is not active");

        //EFFECTS
        differentAccounts[msg.sender].accountBalance -= amount;
        differentAccounts[_to].accountBalance += amount;
    }

    //5. close an account
    function closeAccount() public {
        //CHECKS
        require(differentAccounts[msg.sender].accountStatus == true, "Account already closed");
        //Get the balance of the account
        uint256 balance = differentAccounts[msg.sender].accountBalance;
        //Withdraw money from the contract for the user that want to close an account
        userWithdraw(balance);
        //Delete the account from the mapping after withdrawing the balance
        delete differentAccounts[msg.sender];
        
    }
}