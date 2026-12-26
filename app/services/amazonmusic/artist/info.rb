module AmazonMusic
  module Artist
    class Info < AmazonMusic::Artist::Base
      include AmazonMusic::Mixins::Artist

      private

      def request_payload
        {
          'operationName' => request_query_name,
          'variables' => {
            'id' => @args[:artist_id],
            'allAccessSongsId' =>
              "uri:///artist/#{@args[:artist_id]}/all-access-songs",
            'relatedStationsId' =>
              "uri:///artist/#{@args[:artist_id]}/related-stations",
            'relatedArtistsId' =>
              "uri:///artist/#{@args[:artist_id]}/related-artists",
            'topAlbumsId' =>
              "uri:///artist/#{@args[:artist_id]}/top-albums",
            'relatedPodcastsId' =>
              "uri:///artist/#{@args[:artist_id]}/related-podcasts",
            'relatedPlaylistsId' =>
              "uri:///artist/#{@args[:artist_id]}/related-playlists",
            'highlightsId' =>
              "uri:///artist/#{@args[:artist_id]}/highlights",
            'appearsOnId' =>
              "uri:///artist/#{@args[:artist_id]}/collaborated-songs",
            'latestSongsId' =>
              "uri:///artist/#{@args[:artist_id]}/latest-songs",
            'categoryInEntityUnionEnabled' => false,
            'merchEnabled' => false,
            'audiobooksEnabled' => false,
            'includeVideos' => false,
            'includeMerch' => false,
            'isAuthenticated' => true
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
        REQUEST_QUERIES_NAMES_DATA[:artist_info]
      end
    end
  end
end
