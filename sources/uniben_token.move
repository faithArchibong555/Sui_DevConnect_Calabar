module token::faith_token {
    use std::option;
    use sui::coin::{Self, Coin, TreasuryCap};
    use sui::url;
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};

    public struct FAITH_TOKEN has drop {}

    fun init(witness: FAITH_TOKEN, ctx: &mut TxContext) {
        let (mut treasury, metadata) = coin::create_currency(
            witness,
            9,
            b"UNIBEN",
            b"UNIBEN Token",
            b"Official token for University of Benin - Mintable supply",
            option::some(url::new_unsafe_from_bytes(b"https://www.validate-network.org/sites/default/files/styles/mt_image_small/public/validate/images/media/university_of_benin.png?itok=IwvcUadP")),
            ctx
        );

        // Mint initial supply of 10,000 tokens
        let initial_supply = 10_000_000_000_000;
        let minted_coins = coin::mint(&mut treasury, initial_supply, ctx);

        // Transfer initial supply to the deployer
        transfer::public_transfer(minted_coins, tx_context::sender(ctx));

        // Transfer treasury cap to the deployer (allows them to mint more tokens)
        transfer::public_transfer(treasury, tx_context::sender(ctx));

        // Freeze metadata (token info cannot be changed)
        transfer::public_freeze_object(metadata);
    }

    public entry fun transfer_token(
        coin: Coin<FAITH_TOKEN>,
        recipient: address
    ) {
        transfer::public_transfer(coin, recipient);
    }

    public entry fun split_and_transfer(
        coin: &mut Coin<FAITH_TOKEN>,
        amount: u64,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let split_coin = coin::split(coin, amount, ctx);
        transfer::public_transfer(split_coin, recipient);
    }

    public fun merge_coins(
        coin1: &mut Coin<FAITH_TOKEN>,
        coin2: Coin<FAITH_TOKEN>
    ) {
        coin::join(coin1, coin2);
    }

    public fun get_balance(coin: &Coin<FAITH_TOKEN>): u64 {
        coin::value(coin)
    }

    public entry fun mint_tokens(
        treasury: &mut TreasuryCap<FAITH_TOKEN>,
        amount: u64,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let minted_coins = coin::mint(treasury, amount, ctx);
        transfer::public_transfer(minted_coins, recipient);
    }

    public fun get_total_supply(treasury: &TreasuryCap<FAITH_TOKEN>): u64 {
        coin::total_supply(treasury)
    }

    public entry fun burn_tokens(treasury: &mut TreasuryCap<FAITH_TOKEN>, coin: Coin<FAITH_TOKEN>) {
        coin::burn(treasury, coin);
    }
}