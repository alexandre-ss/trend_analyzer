class CommitCounterChannel < ApplicationCable::Channel
  def subscribed
    stream_from "commit_counter"
    Rails.logger.info "[CommitCounterChannel] Client subscribed."
  end

  def unsubscribed
    Rails.logger.info "[CommitCounterChannel] Client unsubscribed."
  end
end
