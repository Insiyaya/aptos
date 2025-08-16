module SendMessage::DAO {

    use std::vector;

    struct Proposal has key, store {
        description: vector<u8>,
        votes_for: u64,
        votes_against: u64,
        total_members: u64,
        threshold: u64,
        executed: bool,
    }

    public fun create_proposal(creator: &signer, description: vector<u8>, total_members: u64, threshold: u64) {
        let proposal = Proposal {
            description,
            votes_for: 0,
            votes_against: 0,
            total_members,
            threshold,
            executed: false,
        };
        move_to(creator, proposal);
    }

    public fun vote_on_proposal(voter: &signer, creator: address, support: bool) acquires Proposal {
        let proposal = borrow_global_mut<Proposal>(creator);
        if (proposal.executed) return;

        if (support) {
            proposal.votes_for = proposal.votes_for + 1;
        } else {
            proposal.votes_against = proposal.votes_against + 1;
        };

        let majority = (proposal.total_members * proposal.threshold) / 100;
        if (proposal.votes_for >= majority) {
            proposal.executed = true;
        };
    }
}
