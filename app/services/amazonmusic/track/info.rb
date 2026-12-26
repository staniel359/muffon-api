module AmazonMusic
  module Track
    class Info < AmazonMusic::Track::Base
      include AmazonMusic::Mixins::Track

      private

      def track_data
        Muffon::Formatter::Source::Track::Info.call(
          source_original_link:,
          source_name:,
          source_track_id: amazonmusic_id,
          title:,
          artists:,
          image_data:,
          album_title:,
          source_album_id: album_amazonmusic_id,
          duration:,
          release_date: nil,
          description: nil,
          tags: nil,
          tags_size: nil,
          is_audio_present: audio_present?,
          audio_link:,
          **self_args
        )
      end

      def request_payload
        {
          'operationName' => request_query_name,
          'variables' => {
            'id' => @args[:track_id],
            'isAuthenticated' => true,
            'includePurchaseOptions' => false
          },
          'extensions' => {
            'clientLibrary' => {
              'name' => '@apollo/client',
              'version' => '4.1.6'
            },
            'persistedQuery' => {
              'version' => 1,
              'sha256Hash' => request_query_hash
            }
          }
        }.to_json
      end

      def request_query_name
        REQUEST_QUERIES_NAMES_DATA[:track_info]
      end
    end
  end
end
