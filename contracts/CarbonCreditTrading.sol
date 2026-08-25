// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/**
 * @title Blockchain-Powered Carbon Credit Trading Platform
 * @notice Educational prototype using simulated carbon credits.
 * @dev These are NOT legally recognized or officially verified carbon credits.
 */
contract CarbonCreditTrading {
    enum CreditStatus { ISSUED, ACTIVE, LISTED, TRANSFERRED, RETIRED }

    struct CarbonCredit {
        uint256 creditId;
        string projectName;
        string projectType;
        string country;
        uint256 vintageYear;
        uint256 tonnesCO2e;
        address issuer;
        address owner;
        string metadataHash;
        CreditStatus status;
        uint256 createdAt;
    }

    struct Listing {
        uint256 creditId;
        address seller;
        uint256 price;
        bool active;
    }

    struct RetirementRecord {
        uint256 creditId;
        address owner;
        uint256 timestamp;
        string purpose;
        string beneficiary;
    }

    address public admin;
    uint256 private nextCreditId = 1;
    mapping(address => bool) public authorizedIssuers;
    mapping(uint256 => CarbonCredit) private credits;
    mapping(uint256 => Listing) public listings;
    mapping(address => uint256[]) private ownerCredits;
    mapping(uint256 => RetirementRecord) public retirementRecords;

    event IssuerRegistered(address indexed issuer, bool authorized);
    event CreditIssued(uint256 indexed creditId, address indexed issuer, address indexed owner, uint256 tonnesCO2e, string projectName);
    event CreditListed(uint256 indexed creditId, address indexed seller, uint256 price);
    event CreditPurchased(uint256 indexed creditId, address indexed seller, address indexed buyer, uint256 price);
    event CreditTransferred(uint256 indexed creditId, address indexed from, address indexed to);
    event CreditRetired(uint256 indexed creditId, address indexed owner, uint256 timestamp, string purpose, string beneficiary);
    event ListingCancelled(uint256 indexed creditId, address indexed seller);

    modifier onlyAdmin() { require(msg.sender == admin, "Only admin can perform this action"); _; }
    modifier onlyIssuer() { require(authorizedIssuers[msg.sender], "Caller is not an authorized issuer"); _; }
    modifier onlyOwner(uint256 creditId) { require(credits[creditId].owner == msg.sender, "Caller is not the credit owner"); _; }
    modifier creditExists(uint256 creditId) { require(creditId > 0 && creditId < nextCreditId, "Carbon credit does not exist"); _; }

    constructor() { admin = msg.sender; }

    function registerIssuer(address issuer, bool authorized) external onlyAdmin {
        require(issuer != address(0), "Invalid issuer address");
        authorizedIssuers[issuer] = authorized;
        emit IssuerRegistered(issuer, authorized);
    }

    function issueCarbonCredit(
        string calldata projectName,
        string calldata projectType,
        string calldata country,
        uint256 vintageYear,
        uint256 tonnesCO2e,
        address owner,
        string calldata metadataHash
    ) external onlyIssuer returns (uint256) {
        require(owner != address(0), "Invalid owner address");
        require(tonnesCO2e > 0, "Tonnes CO2e must be greater than zero");

        uint256 creditId = nextCreditId;
        credits[creditId] = CarbonCredit({
            creditId: creditId,
            projectName: projectName,
            projectType: projectType,
            country: country,
            vintageYear: vintageYear,
            tonnesCO2e: tonnesCO2e,
            issuer: msg.sender,
            owner: owner,
            metadataHash: metadataHash,
            status: CreditStatus.ACTIVE,
            createdAt: block.timestamp
        });
        ownerCredits[owner].push(creditId);
        nextCreditId++;
        emit CreditIssued(creditId, msg.sender, owner, tonnesCO2e, projectName);
        return creditId;
    }

    function getCreditDetails(uint256 creditId) external view creditExists(creditId) returns (CarbonCredit memory) {
        return credits[creditId];
    }

    function getOwnerCredits(address owner) external view returns (uint256[] memory) {
        return ownerCredits[owner];
    }

    function getNextCreditId() external view returns (uint256) { return nextCreditId; }

    function getListing(uint256 creditId) external view creditExists(creditId) returns (Listing memory) {
        return listings[creditId];
    }

    function getRetirementRecord(uint256 creditId) external view creditExists(creditId) returns (RetirementRecord memory) {
        return retirementRecords[creditId];
    }

    function isAuthorizedIssuer(address issuer) external view returns (bool) { return authorizedIssuers[issuer]; }

    function listCreditForSale(uint256 creditId, uint256 price) external creditExists(creditId) onlyOwner(creditId) {
        CarbonCredit storage credit = credits[creditId];
        require(credit.status != CreditStatus.RETIRED, "Retired credit cannot be listed");
        require(price > 0, "Price must be greater than zero");
        require(!listings[creditId].active, "Credit is already listed");
        credit.status = CreditStatus.LISTED;
        listings[creditId] = Listing(creditId, msg.sender, price, true);
        emit CreditListed(creditId, msg.sender, price);
    }

    function cancelListing(uint256 creditId) external creditExists(creditId) {
        Listing storage listing = listings[creditId];
        require(listing.active, "Listing is not active");
        require(listing.seller == msg.sender, "Only seller can cancel listing");
        listing.active = false;
        CarbonCredit storage credit = credits[creditId];
        require(credit.status != CreditStatus.RETIRED, "Retired credit");
        credit.status = CreditStatus.ACTIVE;
        emit ListingCancelled(creditId, msg.sender);
    }

    function buyCredit(uint256 creditId) external payable creditExists(creditId) {
        Listing storage listing = listings[creditId];
        require(listing.active, "Listing is not active");
        require(msg.value == listing.price, "Incorrect payment amount");
        require(msg.sender != listing.seller, "Seller cannot buy own credit");

        CarbonCredit storage credit = credits[creditId];
        require(credit.status != CreditStatus.RETIRED, "Retired credit cannot be purchased");

        address seller = listing.seller;
        uint256 price = listing.price;
        listing.active = false;
        credit.owner = msg.sender;
        credit.status = CreditStatus.TRANSFERRED;
        _removeCreditFromOwner(seller, creditId);
        ownerCredits[msg.sender].push(creditId);

        emit CreditPurchased(creditId, seller, msg.sender, price);
        emit CreditTransferred(creditId, seller, msg.sender);

        (bool success, ) = payable(seller).call{value: price}("");
        require(success, "Payment to seller failed");
    }

    function transferCredit(uint256 creditId, address newOwner) external creditExists(creditId) onlyOwner(creditId) {
        require(newOwner != address(0), "Invalid new owner address");
        CarbonCredit storage credit = credits[creditId];
        require(credit.status != CreditStatus.RETIRED, "Retired credit cannot be transferred");
        require(!listings[creditId].active, "Cancel listing before transfer");
        address previousOwner = credit.owner;
        _removeCreditFromOwner(previousOwner, creditId);
        credit.owner = newOwner;
        credit.status = CreditStatus.TRANSFERRED;
        ownerCredits[newOwner].push(creditId);
        emit CreditTransferred(creditId, previousOwner, newOwner);
    }

    function retireCredit(uint256 creditId, string calldata purpose, string calldata beneficiary)
        external creditExists(creditId) onlyOwner(creditId) {
        CarbonCredit storage credit = credits[creditId];
        require(credit.status != CreditStatus.RETIRED, "Credit is already retired");
        require(!listings[creditId].active, "Cancel listing before retirement");
        credit.status = CreditStatus.RETIRED;
        retirementRecords[creditId] = RetirementRecord(creditId, msg.sender, block.timestamp, purpose, beneficiary);
        emit CreditRetired(creditId, msg.sender, block.timestamp, purpose, beneficiary);
    }

    function _removeCreditFromOwner(address owner, uint256 creditId) internal {
        uint256[] storage ownedCredits = ownerCredits[owner];
        for (uint256 i = 0; i < ownedCredits.length; i++) {
            if (ownedCredits[i] == creditId) {
                ownedCredits[i] = ownedCredits[ownedCredits.length - 1];
                ownedCredits.pop();
                return;
            }
        }
    }

    receive() external payable { revert("Direct ETH transfers are not accepted"); }
    fallback() external payable { revert("Unknown function"); }
}
