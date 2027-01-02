RSpec.describe SoundCloud::Track::Info do
  subject { described_class }

  describe 'successful processing' do
    context 'when track_id present' do
      let(:output) do
        VCR.use_cassette(
          'services/soundcloud/track/info/success'
        ) do
          subject.call(
            track_id: '12472418',
            with_audio: true,
            profile_id: '1'
          )
        end
      end

      it { expect(output).to match_hash(soundcloud_track_info_data) }
    end

    context 'when track_id present and audio is encrypted' do
      let(:output) do
        VCR.use_cassette(
          'services/soundcloud/track/info/success_audio_encrypted'
        ) do
          subject.call(
            track_id: '275264872',
            with_audio: true,
            profile_id: '1'
          )
        end
      end

      it { expect(output).to match_hash(soundcloud_track_info_audio_encrypted_data) }
    end
  end

  describe 'no processing' do
    context 'when no track_id given' do
      let(:output) { subject.call }

      it { expect { output }.to raise_error(bad_request_error) }
    end

    context 'when wrong track_id' do
      let(:output) do
        VCR.use_cassette(
          'services/soundcloud/track/info/wrong_id'
        ) do
          subject.call(
            track_id: random_string
          )
        end
      end

      it { expect { output }.to raise_error(not_found_error) }
    end
  end
end
