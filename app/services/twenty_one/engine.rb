# frozen_string_literal: true

module TwentyOne
  class Engine
    ACTIONS = %w[hit stand double].freeze

    # --- Deck helpers -------------------------------------------------------

    SUITS = %w[C D H S].freeze
    RANKS = %w[A 2 3 4 5 6 7 8 9 T J Q K].freeze

    def self.new_shoe(decks: 6)
      shoe = []
      decks.times do
        SUITS.each do |s|
          RANKS.each do |r|
            shoe << "#{r}#{s}"
          end
        end
      end
      shoe.shuffle
    end

    def self.card_value(rank_char)
      case rank_char
      when "A" then 11
      when "T", "J", "Q", "K" then 10
      else rank_char.to_i
      end
    end

    def self.hand_total(cards)
      total = 0
      aces = 0

      cards.each do |code|
        rank = code[0]
        total += card_value(rank)
        aces += 1 if rank == "A"
      end

      while total > 21 && aces > 0
        total -= 10
        aces -= 1
      end

      total
    end

    # --- Game state ---------------------------------------------------------
    #
    # state structure (JSON):
    # {
    #   "shoe": ["AS","9D",...],             # remaining cards
    #   "dealer": ["??","??",...],          # dealer cards
    #   "players": { "1": ["7H","KC"], ...} # by seat position (string keys)
    #   "bets": { "1": 10, ... },
    #   "doubled": { "1": true, ... },
    #   "finished_players": { "1": true, ... }
    # }
    #

    def self.build_new_state(seat_positions:, decks: 6)
      players = seat_positions.to_h { |pos| [pos.to_s, []] }

      {
        "shoe" => new_shoe(decks: decks),
        "dealer" => [],
        "players" => players,
        "bets" => {},
        "doubled" => {},
        "finished_players" => {}
      }
    end

    def self.deal_initial!(state, seat_positions:)
      2.times do
        seat_positions.each { |pos| deal_to_player!(state, pos) }
        deal_to_dealer!(state)
      end
    end

    def self.deal_to_player!(state, pos)
      state["players"][pos.to_s] << draw!(state)
    end

    def self.deal_to_dealer!(state)
      state["dealer"] << draw!(state)
    end

    def self.draw!(state)
      raise "Shoe is empty" if state["shoe"].empty?
      state["shoe"].pop
    end

    def self.player_done?(state, pos)
      state["finished_players"][pos.to_s] == true
    end

    def self.finish_player!(state, pos)
      state["finished_players"][pos.to_s] = true
    end

    def self.player_total(state, pos)
      hand_total(state["players"][pos.to_s])
    end

    def self.dealer_total(state)
      hand_total(state["dealer"])
    end

    def self.apply_action!(state, pos:, action:)
      raise ArgumentError, "invalid action" unless ACTIONS.include?(action)

      return if player_done?(state, pos)

      case action
      when "hit"
        deal_to_player!(state, pos)
        finish_player!(state, pos) if player_total(state, pos) >= 21
      when "stand"
        finish_player!(state, pos)
      when "double"
        # double: one card then stand
        state["doubled"][pos.to_s] = true
        deal_to_player!(state, pos)
        finish_player!(state, pos)
      end
    end

    def self.all_players_done?(state)
      state["players"].keys.all? { |pos| player_done?(state, pos.to_i) }
    end

    def self.play_dealer!(state)
      # Dealer stands on 17+
      while dealer_total(state) < 17
        deal_to_dealer!(state)
      end

      # If bust, treat as 0 for comparisons (simple)
      state["dealer_bust"] = dealer_total(state) > 21
    end
  end
end