// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test} from "forge-std/Test.sol";
import {Raffle} from "../../src/Raffle.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {DeployRaffle} from "../../script/DeployRaffle.s.sol";
import {CreateSubscription, FundSubscription, AddConsumer} from "../../script/Interactions.s.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract Interactions is Test {
    Raffle raffle;
    HelperConfig helperConfig;

    function setUp() external {
        DeployRaffle deploy = new DeployRaffle();
        (raffle, helperConfig) = deploy.deployRaffle();
    }

    function testRaffleInitializesInOpenState() public view {
        assert(raffle.getRaffleState() == Raffle.RaffleState.OPEN);
    }

    function testCreateSubscriptionIsValid() public {
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        CreateSubscription createSub = new CreateSubscription();
        (uint256 subId,) = createSub.createSubscription(config.vrfCoordinator, config.account);

        assert(subId != 0);
    }

    function testFundSubscriptionIncreasesBalance() public {
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();

        CreateSubscription createSub = new CreateSubscription();
        (uint256 subId,) = createSub.createSubscription(config.vrfCoordinator, config.account);

        FundSubscription fundSub = new FundSubscription();
        fundSub.fundSubscription(config.vrfCoordinator, subId, config.link, config.account);

        (uint96 balance,,,,) = VRFCoordinatorV2_5Mock(config.vrfCoordinator).getSubscription(subId);
        assert(balance > 0);
    }

    function testAddConsumerAddsConsumerToSubscription() public {
        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();

        CreateSubscription createSub = new CreateSubscription();
        (uint256 subId,) = createSub.createSubscription(config.vrfCoordinator, config.account);

        address newConsumer = makeAddr("newConsumer");
        AddConsumer addConsumer = new AddConsumer();
        addConsumer.addConsumer(newConsumer, config.vrfCoordinator, subId, config.account);

        assert(VRFCoordinatorV2_5Mock(config.vrfCoordinator).consumerIsAdded(subId, newConsumer));
    }
}
