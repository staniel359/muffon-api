RSpec.describe AmazonMusic::Utils::RequestQueryHashes do
  subject { described_class }

  describe 'successful processing' do
    let(:output) do
      VCR.use_cassette(
        'services/amazonmusic/utils/request_query_hashes/success'
      ) do
        subject.call
      end
    end

    it { expect(output).to match_hash(amazonmusic_utils_request_query_hashes) }
  end
end
