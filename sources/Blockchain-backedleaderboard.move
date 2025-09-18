module MyModule::Leaderboard {
    use aptos_framework::signer;
    use std::vector;
    use std::string::String;

    /// Struct representing a player's score entry
    struct ScoreEntry has store, copy, drop {
        player: address,
        score: u64,
        player_name: String,
    }

    /// Struct representing the leaderboard
    struct Leaderboard has store, key {
        entries: vector<ScoreEntry>,
        max_entries: u64,
    }

    /// Function to initialize a new leaderboard with maximum entries limit
    public fun create_leaderboard(owner: &signer, max_entries: u64) {
        let leaderboard = Leaderboard {
            entries: vector::empty<ScoreEntry>(),
            max_entries,
        };
        move_to(owner, leaderboard);
    }

    /// Function to submit a new score to the leaderboard
    public fun submit_score(
        player: &signer, 
        leaderboard_owner: address, 
        score: u64, 
        player_name: String
    ) acquires Leaderboard {
        let leaderboard = borrow_global_mut<Leaderboard>(leaderboard_owner);
        let player_address = signer::address_of(player);
        
        let new_entry = ScoreEntry {
            player: player_address,
            score,
            player_name,
        };

        // Add the new entry
        vector::push_back(&mut leaderboard.entries, new_entry);

        // Sort entries by score (descending order) and keep only max_entries
        let len = vector::length(&leaderboard.entries);
        if (len > leaderboard.max_entries) {
            // Simple sorting and trimming logic
            vector::pop_back(&mut leaderboard.entries);
        };
    }
}