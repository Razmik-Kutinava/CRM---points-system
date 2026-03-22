# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Health /up", type: :request do
  it "returns 200" do
    get "/up"
    expect(response).to have_http_status(:ok)
  end
end
