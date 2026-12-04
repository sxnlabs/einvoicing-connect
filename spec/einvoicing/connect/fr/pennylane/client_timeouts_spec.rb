# frozen_string_literal: true

require "spec_helper"
require "webmock/rspec"

RSpec.describe Einvoicing::Connect::FR::Pennylane::Client do
  describe "network timeouts" do
    let(:api_key_creds) { Einvoicing::Connect::FR::Pennylane::Credentials.api_key("test_api_key") }
    let(:base)          { "https://app.pennylane.com/api/external/v2" }
    let(:imports_url)   { "#{base}/customer_invoices/e_invoices/imports" }
    let(:oauth_creds) do
      Einvoicing::Connect::FR::Pennylane::Credentials.oauth(
        access_token: "old", refresh_token: "refresh", client_id: "id", client_secret: "secret",
        expires_at: Time.now - 60
      )
    end

    # Every Net::HTTP the client opens, as it opened it.
    def capture_connections
      opened = []
      allow(Net::HTTP).to receive(:new).and_wrap_original do |original, *args|
        original.call(*args).tap { |http| opened << http }
      end
      opened
    end

    def bounds(http)
      [ http.open_timeout, http.read_timeout, http.write_timeout, http.max_retries ]
    end

    it "defaults to 5 s to connect, 30 s to read and 30 s to write" do
      expect([ described_class::OPEN_TIMEOUT, described_class::READ_TIMEOUT, described_class::WRITE_TIMEOUT ])
        .to eq([ 5, 30, 30 ])
    end

    it "bounds every phase of a request with those constants, and never retries" do
      opened = capture_connections
      stub_request(:get, "#{base}/customer_invoices/7").to_return(status: 200, body: "{}")

      described_class.new(credentials: api_key_creds).invoice_status(7)

      expect(opened.map { |http| bounds(http) }).to eq([ [ 5, 30, 30, 0 ] ])
    end

    it "applies the timeouts it is given to an upload" do
      opened = capture_connections
      stub_request(:post, imports_url).to_return(status: 201, body: { id: 7 }.to_json)

      described_class.new(credentials: api_key_creds, open_timeout: 1, read_timeout: 2, write_timeout: 3)
                     .submit_einvoice("%PDF-1.4".b)

      expect(opened.map { |http| bounds(http) }).to eq([ [ 1, 2, 3, 0 ] ])
    end

    it "bounds the OAuth token refresh too" do
      opened = capture_connections
      stub_request(:post, "https://app.pennylane.com/oauth/token")
        .to_return(status: 200, body: { access_token: "new", expires_in: 3600 }.to_json)
      stub_request(:get, "#{base}/customer_invoices/7").to_return(status: 200, body: "{}")

      described_class.new(credentials: oauth_creds, read_timeout: 4).invoice_status(7)

      expect(opened.map(&:read_timeout)).to eq([ 4, 4 ])
    end

    it "raises TimeoutError when Pennylane does not answer an upload" do
      stub_request(:post, imports_url).to_timeout

      expect { described_class.new(credentials: api_key_creds).submit_einvoice("%PDF-1.4".b) }
        .to raise_error(Einvoicing::Connect::FR::Pennylane::TimeoutError)
    end

    it "raises TimeoutError when a read times out" do
      stub_request(:get, "#{base}/customer_invoices/7").to_raise(Net::ReadTimeout)

      expect { described_class.new(credentials: api_key_creds).invoice_status(7) }
        .to raise_error(Einvoicing::Connect::FR::Pennylane::TimeoutError)
    end

    it "keeps TimeoutError under the gem's Pennylane::Error" do
      expect(Einvoicing::Connect::FR::Pennylane::TimeoutError.ancestors)
        .to include(Einvoicing::Connect::FR::Pennylane::Error)
    end
  end
end
