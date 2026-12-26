module AmazonMusic
  class Base < Muffon::Base
    SOURCE_NAME = 'amazonmusic'.freeze
    REQUEST_URL = 'https://gql.music.amazon.co.uk'.freeze
    MAXIMUM_RETRIES_COUNT = 2
    REQUEST_QUERIES_NAMES_DATA = {
      album_info: 'AlbumDetailPage',
      artist_info: 'ArtistSummary',
      artist_albums: 'ChronologicalAlbumsPage',
      search: 'SpecSearchSeeMorePage',
      track_info: 'TrackDetailPage'
    }.freeze
    TEST_REQUEST_QUERY_HASHES = {
      'AlbumDetailPage' =>
        'b199df0b29a6679f8400a7d7663de253d4241603b7ba86368bf862e5ddf9ec4e',
      'ArtistSummary' =>
        '15ac3f03bd4f65df9a36a6d91667362cd6459fdfd55a8b9734f36a0df57d9c04',
      'ChronologicalAlbumsPage' =>
        'e9cf1f3f0b3d57e40a8591e3787f0d820d58ce6968a5cf800aa3dc3f9bdb2bb4',
      'SpecSearchSeeMorePage' =>
        'a56e537d67f08be3baf17a4e1dd52b1fcfce1231b1ead35bc06f5f11635cb3c8',
      'TrackDetailPage' =>
        '8472e4564effd84e1d4558b7ade98ff6612e1ea3ba5c2b6f18c1848f8cff9c28'
    }.freeze

    include Muffon::Mixins::GlobalStorage
    include AmazonMusic::Mixins::Base

    private

    def response_data
      @response_data ||=
        Muffon::Request.call(
          url: request_url,
          method: 'POST',
          payload: request_payload,
          headers: request_headers,
          cookies: request_cookies,
          proxy: request_proxy
        )
    end

    def request_url
      self.class::REQUEST_URL
    end

    def request_headers
      {
        'csrf-token' => csrf_token,
        'csrf-rnd' => csrf_rnd,
        'csrf-ts' => csrf_ts,
        'x-amzn-device-id' => device_id,
        'x-amzn-device-type' => device_type_id,
        'x-api-key' => web_api_key
      }
    end

    def csrf_token
      credentials.dig(
        :amazon_music,
        :csrf_token
      )
    end

    def csrf_rnd
      credentials.dig(
        :amazon_music,
        :csrf_rnd
      )
    end

    def csrf_ts
      credentials.dig(
        :amazon_music,
        :csrf_ts
      )
    end

    def device_id
      credentials.dig(
        :amazon_music,
        :device_id
      )
    end

    def device_type_id
      credentials.dig(
        :amazon_music,
        :device_type_id
      )
    end

    def web_api_key
      credentials.dig(
        :amazon_music,
        :web_api_key
      )
    end

    def request_cookies
      return test_request_cookies if test?

      JSON.parse(
        get_global_value(
          'amazonmusic:cookies',
          refresh_class_name: 'AmazonMusic::Utils::Cookies',
          is_refresh: refresh_cookies?,
          type: 'hash'
        )
      )
    end

    def test_request_cookies
      credentials.dig(
        :amazon_music,
        :cookies
      )
    end

    def refresh_cookies?
      !!@args[:is_refresh_cookies]
    end

    def retry_with_new_cookies
      return if retries_count >= MAXIMUM_RETRIES_COUNT

      self.class.call(
        **@args,
        is_refresh_cookies: true,
        retries_count: retries_count + 1
      )
    end

    def retries_count
      @args[:retries_count].to_i
    end

    def request_proxy
      @request_proxy ||= proxy_data.dig(:uk, :ipv4)[0]
    end

    def request_query_hash
      request_query_hashes[request_query_name]
    end

    def request_query_hashes
      return TEST_REQUEST_QUERY_HASHES if test?

      JSON.parse(
        get_global_value(
          'amazonmusic:request_query_hashes',
          refresh_class_name: 'AmazonMusic::Utils::RequestQueryHashes',
          is_refresh: refresh_request_query_hashes?,
          type: 'hash'
        )
      )
    end

    def request_query_hash_error?(
      error
    )
      JSON.parse(error.response[:body])['errors'].any? do |error_data|
        error_data.dig('extensions', 'code') ==
          'OPERATION_RESOLUTION_FAILURE'
      end
    end

    def refresh_request_query_hashes?
      @args[:is_refresh_request_query_hashes]
    end

    def retry_with_new_request_query_hashes
      return if retries_count >= MAXIMUM_RETRIES_COUNT

      self.class.call(
        **@args,
        is_refresh_request_query_hashes: true,
        retries_count: retries_count + 1
      )
    end
  end
end
