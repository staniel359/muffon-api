module AmazonMusic
  module Search
    class Base < AmazonMusic::Base
      def call
        check_args

        data
      rescue Faraday::UnauthorizedError
        retry_with_new_cookies
      rescue Faraday::BadRequestError => e
        raise e unless request_query_hash_error?(e)

        retry_with_new_request_query_hashes
      end

      private

      def required_args
        %i[
          query
        ]
      end

      def data
        { search: search_data }
      end

      def raw_collection
        response_data.dig(
          'data',
          'specificationSearch',
          'result',
          0,
          'edges'
        )
      end

      def next_page
        response_data.dig(
          'data',
          'specificationSearch',
          'result',
          0,
          'pageInfo',
          'token'
        )
      end

      def request_query_name
        REQUEST_QUERIES_NAMES_DATA[:search]
      end
    end
  end
end
