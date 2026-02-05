class TableGame < ApplicationRecord
  belongs_to :table

  validates :phase, presence: true

  enum :phase, {
    lobby: "lobby",
    in_progress: "in_progress",
    finished: "finished"
  }, default: "lobby"
end