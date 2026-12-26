module AmazonMusic
  module Search
    class Albums < AmazonMusic::Search::Base
      private

      def search_data
        paginated_data(
          collection_name: 'albums',
          raw_collection:,
          page:,
          limit:,
          is_infinite: true,
          next_page:
        )
      end

      def request_payload
        {
          'operationName' => request_query_name,
          'variables' => {
            'searchText' => @args[:query],
            'specType' => 'album',
            'firstLimit' => limit,
            'afterCursor' => @args[:page],
            'isAuthenticated' => true,
            'audiobooksEnabled' => true,
            'merchEnabled' => false,
            'categoryInEntityUnionEnabled' => false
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

      def collection_item_data_formatted(
        raw_album_data
      )
        AmazonMusic::Search::Albums::Album.call(
          raw_album_data:,
          **self_args
        )
      end
    end
  end
end
